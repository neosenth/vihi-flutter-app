import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../shared/providers/auth_state_provider.dart';
import '../../../create_post/data/repositories/content_repository.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../feed/data/repositories/feed_repository.dart';

class UserVideosState {
  final List<feedv1.FeedItem> videos;
  final bool isLoading;
  final String? error;

  const UserVideosState({
    this.videos = const [],
    this.isLoading = false,
    this.error,
  });

  UserVideosState copyWith({
    List<feedv1.FeedItem>? videos,
    bool? isLoading,
    String? error,
  }) {
    return UserVideosState(
      videos: videos ?? this.videos,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// User videos notifier for own profile (Riverpod 3 AsyncNotifier).
/// Uses FeedRepository.getCreatorFeed (backend returns processing/draft when viewer == creator).
/// Polls while any video is processing; delete/reconfirm go through VideoRepository.
class UserVideosNotifier extends AsyncNotifier<UserVideosState> {
  Timer? _pollingTimer;

  String? get _userId => ref.read(authStateProvider).value?.user?.id;
  FeedRepository get _feedRepository => ref.read(feedRepositoryProvider);
  ContentRepository get _contentRepository => ref.read(contentRepositoryProvider);
  VideoRepository get _videoRepository => ref.read(videoRepositoryProvider);

  static const Set<String> _pendingStatusTokens = {
    'UPLOADING',
    'PROCESSING',
    'PENDING',
    'QUEUED',
  };

  /// True if any video is still processing or uploading.
  static bool _hasPendingVideos(List<feedv1.FeedItem> videos) {
    for (final v in videos) {
      if (!v.hasHeroMediaStatus()) continue;
      final status = v.heroMediaStatus.trim().toUpperCase();
      for (final token in _pendingStatusTokens) {
        if (status.contains(token)) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  Future<UserVideosState> build() async {
    ref.watch(authStateProvider);
    final userId = _userId;
    if (userId == null) return const UserVideosState();

    ref.onDispose(_stopPolling);

    final state = await _doFetch(userId);
    if (state != null) {
      if (_hasPendingVideos(state.videos)) _startPolling();
    }
    return state ?? const UserVideosState();
  }

  Future<UserVideosState?> _doFetch(String userId) async {
    debugPrint('DEBUG: Fetching creator feed for userId: $userId');
    final result = await _feedRepository.getCreatorFeed(
      creatorId: userId,
      page: 1,
      pageSize: 100,
    );

    if (result.isSuccess && result.data != null) {
      debugPrint(
        'DEBUG: Successfully fetched ${result.data!.items.length} videos',
      );
      return UserVideosState(isLoading: false, videos: result.data!.items);
    } else {
      debugPrint('DEBUG: Failed to fetch videos: ${result.error}');
      return UserVideosState(
        isLoading: false,
        error: result.error ?? 'Failed to fetch videos',
      );
    }
  }

  void _startPolling() {
    if (_pollingTimer != null) return;
    debugPrint('DEBUG: Starting polling for pending videos...');
    _pollingTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      fetchVideos();
    });
  }

  void _stopPolling() {
    if (_pollingTimer != null) {
      debugPrint('DEBUG: Stopping polling.');
      _pollingTimer?.cancel();
      _pollingTimer = null;
    }
  }

  Future<void> fetchVideos() async {
    final userId = _userId;
    if (userId == null) return;
    final currentState = state.value ?? const UserVideosState();

    state = AsyncValue.data(
      currentState.copyWith(isLoading: true, error: null),
    );
    final newState = await _doFetch(userId);
    if (newState != null) {
      state = AsyncValue.data(newState);
      if (_hasPendingVideos(newState.videos)) {
        _startPolling();
      } else {
        _stopPolling();
      }
    }
  }

  Future<void> deleteVideo(String contentId) async {
    debugPrint('DEBUG: Deleting content: $contentId');
    final current = state.value ?? const UserVideosState();
    final currentVideos = List<feedv1.FeedItem>.from(current.videos);
    state = AsyncValue.data(
      current.copyWith(
        videos: current.videos
            .where((v) => v.contentId != contentId)
            .toList(),
      ),
    );

    final result = await _contentRepository.archiveContent(contentId);

    if (result.isSuccess) {
      debugPrint('DEBUG: Successfully deleted content: $contentId');
      await fetchVideos();
    } else {
      final isNotFound =
          result.error?.toLowerCase().contains('not found') ?? false;
      if (isNotFound) {
        state = AsyncValue.data(state.value!.copyWith(error: null));
      } else {
        state = AsyncValue.data(
          current.copyWith(
            videos: currentVideos,
            error: result.error ?? 'Failed to delete video',
          ),
        );
      }
    }
  }

  Future<void> reconfirmVideo(String videoId) async {
    debugPrint('DEBUG: Reconfirming video: $videoId');
    final current = state.value ?? const UserVideosState();
    state = AsyncValue.data(current.copyWith(isLoading: true, error: null));
    final result = await _videoRepository.reConfirmVideo(videoId);
    if (result.isSuccess) {
      await fetchVideos();
    } else {
      state = AsyncValue.data(
        (state.value ?? current).copyWith(
          isLoading: false,
          error: result.error ?? 'Failed to reconfirm video',
        ),
      );
    }
  }

  Future<void> deleteAllVideos() async {
    final current = state.value!;
    if (current.videos.isEmpty) return;
    state = AsyncValue.data(current.copyWith(isLoading: true));
    for (var video in current.videos) {
      await _contentRepository.archiveContent(video.contentId);
    }
    await fetchVideos();
  }

  Future<void> deleteAllEmptyDescriptionVideos() async {
    // FeedContent from GetCreatorFeed has no description field; no-op.
    final current = state.value!;
    if (current.videos.isEmpty) return;
    await fetchVideos();
  }
}

final userVideosProvider =
    AsyncNotifierProvider<UserVideosNotifier, UserVideosState>(
      UserVideosNotifier.new,
    );
