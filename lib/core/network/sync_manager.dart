import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../db/app_database.dart';
import '../db/daos/offline_actions_dao.dart';
import '../../features/interaction/data/repositories/interaction_repository.dart';
import '../../features/gig/data/repositories/gig_repository.dart';
import '../../features/profile/data/repositories/profile_repository.dart';
import '../../features/feed/data/repositories/feed_repository.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

class SyncManager {
  SyncManager({
    required OfflineActionsDao offlineActionsDao,
    required InteractionRepository interactionRepo,
    required GigRepository gigRepo,
    required ProfileRepository profileRepo,
    required FeedRepository feedRepo,
    Connectivity? connectivity,
  }) : _offlineActionsDao = offlineActionsDao,
       _interactionRepo = interactionRepo,
       _gigRepo = gigRepo,
       _profileRepo = profileRepo,
       _feedRepo = feedRepo,
       _connectivity = connectivity ?? Connectivity() {
    _init();
  }

  final OfflineActionsDao _offlineActionsDao;
  final InteractionRepository _interactionRepo;
  final GigRepository _gigRepo;
  final ProfileRepository _profileRepo;
  final FeedRepository _feedRepo;
  final Connectivity _connectivity;
  StreamSubscription? _subscription;
  bool _isSyncing = false;

  void _init() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final isOnline = results.any(
        (result) => result != ConnectivityResult.none,
      );
      if (isOnline) {
        sync();
      }
    });
  }

  Future<void> sync() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final actions = await _offlineActionsDao.getAllActions();
      if (actions.isEmpty) {
        _isSyncing = false;
        return;
      }

      if (kDebugMode) {
        print('[SyncManager] Syncing ${actions.length} actions...');
      }

      for (final action in actions) {
        final success = await _processAction(action);
        if (success) {
          await _offlineActionsDao.deleteAction(action.id);
        } else {
          // If a process fails, we might want to stop or continue.
          // For now, let's continue to next action if it's a permanent failure,
          // but here we just stop to retry later on connectivity change.
          break;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SyncManager] Error during sync: $e');
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<bool> _processAction(OfflineAction action) async {
    try {
      switch (action.actionType) {
        case 'like':
          final res = await _interactionRepo.likeContent(action.subjectId);
          return res.isSuccess;
        case 'unlike':
          final res = await _interactionRepo.unlikeContent(action.subjectId);
          return res.isSuccess;
        case 'comment':
          final payload = jsonDecode(action.payload ?? '{}');
          final text = payload['text'] as String? ?? '';
          final parentId = payload['parentId'] as String?;
          final res = await _interactionRepo.createComment(
            action.subjectId,
            text,
            parentId: parentId,
          );
          return res.isSuccess;
        case 'save':
          final res = await _interactionRepo.bookmarkContent(action.subjectId);
          return res.isSuccess;
        case 'unsave':
          final res = await _interactionRepo.removeBookmark(action.subjectId);
          return res.isSuccess;
        case 'update_comment':
          final payload = jsonDecode(action.payload ?? '{}');
          final commentId = payload['commentId'] as String? ?? '';
          final text = payload['text'] as String? ?? '';
          final res = await _interactionRepo.updateComment(commentId, text);
          return res.isSuccess;
        case 'delete_comment':
          final payload = jsonDecode(action.payload ?? '{}');
          final commentId = payload['commentId'] as String? ?? '';
          final res = await _interactionRepo.deleteComment(commentId);
          return res.isSuccess;
        case 'place_quote':
          final payload = jsonDecode(action.payload ?? '{}');
          final gigId = payload['gigId'] as String? ?? '';
          final amount = payload['amount'] as int? ?? 0;
          final pitch = payload['pitch'] as String?;
          final res = await _gigRepo.placeQuote(
            gigId: gigId,
            amount: amount,
            pitch: pitch,
          );
          return res.isSuccess;
        case 'report_content':
          final payload = jsonDecode(action.payload ?? '{}');
          final reasonIdx = payload['reason'] as int? ?? 0;
          final details = payload['details'] as String?;
          final res = await _interactionRepo.reportContent(
            action.subjectId,
            reason:
                iv1.ContentReportReason.valueOf(reasonIdx) ??
                iv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
            details: details,
          );
          return res.isSuccess;
        case 'report_comment':
          final payload = jsonDecode(action.payload ?? '{}');
          final commentId = payload['commentId'] as String? ?? '';
          final reasonIdx = payload['reason'] as int? ?? 0;
          final details = payload['details'] as String?;
          final res = await _interactionRepo.reportComment(
            commentId,
            reason:
                iv1.ContentReportReason.valueOf(reasonIdx) ??
                iv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
            details: details,
          );
          return res.isSuccess;
        case 'follow':
          final res = await _profileRepo.followUser(action.subjectId);
          return res.isSuccess;
        case 'unfollow':
          final res = await _profileRepo.unfollowUser(action.subjectId);
          return res.isSuccess;
        case 'like_comment':
          final payload = jsonDecode(action.payload ?? '{}');
          final commentId = payload['commentId'] as String? ?? '';
          final res = await _interactionRepo.likeComment(commentId);
          return res.isSuccess;
        case 'unlike_comment':
          final payload = jsonDecode(action.payload ?? '{}');
          final commentId = payload['commentId'] as String? ?? '';
          final res = await _interactionRepo.unlikeComment(commentId);
          return res.isSuccess;
        case 'not_interested':
          final payload = jsonDecode(action.payload ?? '{}');
          final contentTypeIdx = payload['contentType'] as int? ?? 0;
          final contentId = payload['contentId'] as String? ?? '';
          if (contentId.isEmpty) return true;
          final reason = payload['reason'] as String?;
          final res = await _feedRepo.notInterested(
            contentType:
                feedv1.ContentType.valueOf(contentTypeIdx) ??
                feedv1.ContentType.CONTENT_TYPE_VIDEO,
            contentId: contentId,
            reason: reason,
          );
          return res.isSuccess;
        case 'batch_track_events':
          final payload = jsonDecode(action.payload ?? '{}');
          final sessionId = payload['sessionId'] as String? ?? '';
          final rawEvents = payload['events'] as List<dynamic>? ?? const [];
          if (sessionId.trim().isEmpty || rawEvents.isEmpty) {
            return true;
          }
          final events = rawEvents
              .whereType<Map>()
              .map(
                (event) => BufferedContentEvent.fromJson(
                  Map<String, dynamic>.from(event.cast<dynamic, dynamic>()),
                ),
              )
              .where(
                (event) =>
                    event.contentId.trim().isNotEmpty &&
                    event.sessionId.trim().isNotEmpty &&
                    event.eventType.value != 0,
              )
              .toList(growable: false);
          if (events.isEmpty) {
            return true;
          }
          final res = await _interactionRepo.batchTrackEvents(
            sessionId: sessionId,
            events: events,
          );
          return res.isSuccess && (res.data?.rejectedCount ?? 0) == 0;
        default:
          return true; // Ignore unknown actions
      }
    } catch (e) {
      return false;
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}

final syncManagerProvider = Provider<SyncManager>((ref) {
  final dao = ref.watch(appDatabaseProvider).offlineActionsDao;
  final interactionRepo = ref.watch(interactionRepositoryProvider);
  final gigRepo = ref.watch(gigRepositoryProvider);
  final profileRepo = ref.watch(profileRepositoryProvider);
  final feedRepo = ref.watch(feedRepositoryProvider);
  final manager = SyncManager(
    offlineActionsDao: dao,
    interactionRepo: interactionRepo,
    gigRepo: gigRepo,
    profileRepo: profileRepo,
    feedRepo: feedRepo,
  );
  ref.onDispose(() => manager.dispose());
  return manager;
});
