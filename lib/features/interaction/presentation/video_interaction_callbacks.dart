import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

import '../../feed/domain/feed_video.dart';
import '../../feed/domain/video_comment.dart';
import 'video_interaction_overrides.dart';
import '../data/repositories/interaction_repository.dart';
import '../data/repositories/share_link_repository.dart';
import '../../../core/network/action_queue_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../../feed/data/repositories/feed_repository.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import '../../profile/data/repositories/profile_repository.dart';
import '../../profile/presentation/providers/user_bookmark_videos_list_provider.dart';

/// Shared callbacks for like, save, share, and comments used by feed and profile.
/// Call repository and update [VideoInteractionOverridesNotifier] so UI updates without refetch.
class VideoInteractionCallbacks {
  VideoInteractionCallbacks({
    required InteractionRepository repo,
    required VideoInteractionOverridesNotifier overrides,
    required ActionQueueService queueService,
    Connectivity? connectivity,
    ShareLinkRepository? shareLinkRepo,
    FeedRepository? feedRepo,
    ProfileRepository? profileRepo,
    void Function()? onBookmarkChanged,
  }) : _repo = repo,
       _overrides = overrides,
       _queueService = queueService,
       _connectivity = connectivity ?? Connectivity(),
       _shareLinkRepo = shareLinkRepo,
       _feedRepo = feedRepo,
       _profileRepo = profileRepo,
       _onBookmarkChanged = onBookmarkChanged;

  final InteractionRepository _repo;
  final VideoInteractionOverridesNotifier _overrides;
  final ActionQueueService _queueService;
  final Connectivity _connectivity;
  final ShareLinkRepository? _shareLinkRepo;
  final FeedRepository? _feedRepo;
  final ProfileRepository? _profileRepo;
  final void Function()? _onBookmarkChanged;

  /// Toggle like. Updates overrides with new isLiked and likeCount.
  Future<void> onLike(BuildContext context, FeedVideo video) async {
    HapticFeedback.lightImpact();
    final oldIsLiked = video.isLiked ?? false;
    final oldLikeCount = video.likeCount;

    // 1. Optimistic UI update
    final newIsLiked = !oldIsLiked;
    final newLikeCount = newIsLiked
        ? oldLikeCount + 1
        : (oldLikeCount > 0 ? oldLikeCount - 1 : 0);

    _overrides.setLike(video.id, isLiked: newIsLiked, likeCount: newLikeCount);

    // 2. Connectivity check
    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline) {
      final result = await _repo.likeVideo(video.id);
      if (!result.isSuccess) {
        // 3. Revert on failure
        _overrides.setLike(
          video.id,
          isLiked: oldIsLiked,
          likeCount: oldLikeCount,
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update like: ${result.error}')),
          );
        }
      }
    } else {
      // 4. Offline: Queue it
      await _queueService.queueAction(
        videoId: video.id,
        actionType: newIsLiked ? 'like' : 'unlike',
      );
    }
  }

  /// Toggle bookmark/save. Updates overrides with new isBookmarked and saveCount.
  Future<void> onSave(BuildContext context, FeedVideo video) async {
    HapticFeedback.lightImpact();
    final oldIsBookmarked = video.isBookmarked ?? false;
    final oldSaveCount = video.saveCount;

    // 1. Optimistic UI update
    final newIsBookmarked = !oldIsBookmarked;
    final newSaveCount = newIsBookmarked
        ? oldSaveCount + 1
        : (oldSaveCount > 0 ? oldSaveCount - 1 : 0);

    _overrides.setBookmark(
      video.id,
      isBookmarked: newIsBookmarked,
      saveCount: newSaveCount,
    );

    // 2. Connectivity check
    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline) {
      final result = newIsBookmarked
          ? await _repo.bookmarkVideo(video.id)
          : await _repo.removeBookmark(video.id);
      if (!result.isSuccess) {
        // 3. Revert on failure
        _overrides.setBookmark(
          video.id,
          isBookmarked: oldIsBookmarked,
          saveCount: oldSaveCount,
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update bookmark: ${result.error}'),
            ),
          );
        }
      } else {
        _onBookmarkChanged?.call();
      }
    } else {
      // 4. Offline: Queue it
      await _queueService.queueAction(
        videoId: video.id,
        actionType: newIsBookmarked ? 'save' : 'unsave',
      );
    }
  }

  /// Record share, open system share sheet with link (short URL if available, else canonical).
  Future<void> onShare(FeedVideo video) async {
    HapticFeedback.lightImpact();
    // 1. Optimistic share count
    _overrides.setShareCount(video.id, video.shareCount + 1);

    final result = await _repo.shareVideo(
      video.id,
      platform: iv1.SharePlatform.SHARE_PLATFORM_COPY_LINK,
    );
    if (result.isSuccess && result.data != null) {
      if (result.data!.shareCount != null) {
        // 2. Reconcile with server count
        _overrides.setShareCount(video.id, result.data!.shareCount!);
      }
      String? urlToShare = result.data!.shareUrl;
      if (_shareLinkRepo != null) {
        final short = await _shareLinkRepo.createShortLink(video.id);
        if (short != null && short.shortUrl.isNotEmpty) {
          urlToShare = short.shortUrl;
        }
      }
      if (urlToShare != null && urlToShare.isNotEmpty) {
        await SharePlus.instance.share(ShareParams(text: urlToShare));
      }
    } else {
      // Revert or keep guessed count? Revert to be safe.
      _overrides.setShareCount(video.id, video.shareCount);
    }
  }

  /// Fetch comments for the comment sheet.
  Future<List<VideoComment>> fetchComments(String videoId) async {
    final result = await _repo.getVideoComments(videoId);
    if (result.isSuccess && result.data != null) return result.data!;
    return [];
  }

  /// Fetch replies for a comment.
  Future<List<VideoComment>> fetchReplies(String commentId) async {
    final result = await _repo.getCommentReplies(commentId);
    if (result.isSuccess && result.data != null) return result.data!;
    return [];
  }

  /// Fetch authoritative visible comment count for a video.
  Future<int?> fetchAuthoritativeCommentCount(String videoId) async {
    final state = await _repo.getVideoInteractionState(videoId);
    if (state.isSuccess && state.data != null) {
      return state.data!.commentCount;
    }
    return null;
  }

  /// Post a comment and bump local comment count for the video.
  /// [currentCommentCount] should be the count before adding (e.g. from sheet's list length) so override stays correct.
  Future<void> postComment(
    BuildContext context,
    String videoId,
    String text, {
    String? parentId,
    int? currentCommentCount,
  }) async {
    // 1. Optimistic Update
    _overrides.incrementCommentCount(
      videoId,
      currentCount: currentCommentCount ?? 0,
    );
    _overrides.setCommented(videoId, isCommented: true);

    // 2. Connectivity check
    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline) {
      final result = await _repo.createComment(
        videoId,
        text,
        parentId: parentId,
      );
      if (result.isSuccess) {
        final reconciled = await _repo.getVideoInteractionState(videoId);
        if (reconciled.isSuccess && reconciled.data != null) {
          _overrides.setCommentCount(videoId, reconciled.data!.commentCount);
          _overrides.setCommented(
            videoId,
            isCommented: reconciled.data!.hasCommented,
          );
        }
      } else {
        // 3. Revert on failure
        _overrides.decrementCommentCount(
          videoId,
          currentCount: (currentCommentCount ?? 0) + 1,
        );
        _overrides.setCommented(videoId, isCommented: false);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to post comment: ${result.error}')),
          );
        }
      }
    } else {
      // 4. Offline: Queue it
      await _queueService.queueAction(
        videoId: videoId,
        actionType: 'comment',
        payload: {'text': text, 'parentId': parentId},
      );
    }
  }

  /// Update a comment (for edit in sheet).
  Future<void> updateComment(
    BuildContext context,
    String commentId,
    String videoId,
    String text,
  ) async {
    // 1. Connectivity check
    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline) {
      final result = await _repo.updateComment(commentId, text);
      if (!result.isSuccess) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update comment: ${result.error}'),
            ),
          );
        }
        throw Exception(result.error);
      }
    } else {
      // 2. Offline: Queue it
      await _queueService.queueAction(
        videoId: videoId,
        actionType: 'update_comment',
        payload: {'commentId': commentId, 'text': text},
      );
    }
  }

  /// Delete a comment and decrement local comment count. Caller should pass videoId and amount for count update.
  Future<void> deleteComment(
    BuildContext context,
    String commentId, {
    String? videoId,
    int? amount,
  }) async {
    // 1. Optimistic Update (count only; caller responsible for list removal)
    if (videoId != null) {
      _overrides.decrementCommentCount(videoId, amount: amount ?? 1);
    }

    // 2. Connectivity check
    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline) {
      final result = await _repo.deleteComment(commentId);
      if (result.isSuccess && videoId != null) {
        if (result.data != null) {
          _overrides.setCommentCount(videoId, result.data!.commentCount);
          if (result.data!.commentCount == 0) {
            _overrides.setCommented(videoId, isCommented: false);
          }
        }
      } else if (!result.isSuccess) {
        // 3. Revert on failure
        if (videoId != null) {
          _overrides.incrementCommentCount(
            videoId,
            currentCount: -1,
          ); // approximate revert
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete comment: ${result.error}'),
            ),
          );
        }
        throw Exception(result.error);
      }
    } else {
      // 4. Offline: Queue it
      await _queueService.queueAction(
        videoId: videoId ?? 'unknown',
        actionType: 'delete_comment',
        payload: {'commentId': commentId},
      );
    }
  }

  /// Report a video. Optimistically provides feedback and queues if offline.
  Future<void> onReportVideo(
    BuildContext context,
    String videoId, {
    iv1.ContentReportReason reason =
        iv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
    String? details,
  }) async {
    HapticFeedback.mediumImpact();

    // 1. Show immediate feedback
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Video reported. Thank you.'),
          duration: Duration(seconds: 2),
        ),
      );
    }

    // 2. Connectivity check
    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline) {
      // Background request
      unawaited(
        _repo.reportVideo(videoId, reason: reason, details: details).then((
          result,
        ) {
          if (!result.isSuccess && kDebugMode) {
            debugPrint(
              '[Report] Failed to report video $videoId: ${result.error}',
            );
          }
        }),
      );
    } else {
      // 3. Offline: Queue it
      await _queueService.queueAction(
        videoId: videoId,
        actionType: 'report_video',
        payload: {'reason': reason.value, 'details': details},
      );
    }
  }

  /// Report a comment.
  Future<void> onReportComment(
    BuildContext context,
    String commentId, {
    iv1.ContentReportReason reason =
        iv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
    String? details,
  }) async {
    HapticFeedback.mediumImpact();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Comment reported. Thank you.'),
          duration: Duration(seconds: 2),
        ),
      );
    }

    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline) {
      unawaited(
        _repo.reportComment(commentId, reason: reason, details: details).then((
          result,
        ) {
          if (!result.isSuccess && kDebugMode) {
            debugPrint(
              '[ReportComment] Failed to report comment $commentId: ${result.error}',
            );
          }
        }),
      );
    } else {
      await _queueService.queueAction(
        videoId: 'comment_$commentId',
        actionType: 'report_comment',
        payload: {
          'commentId': commentId,
          'reason': reason.value,
          'details': details,
        },
      );
    }
  }

  /// Mark content as "not interested". Usually results in immediate removal from feed.
  Future<void> onNotInterested(
    BuildContext context,
    String videoId, {
    feedv1.ContentType contentType = feedv1.ContentType.CONTENT_TYPE_VIDEO,
    String? contentId,
    String? reason,
    VoidCallback? onLocalRemove,
  }) async {
    HapticFeedback.mediumImpact();
    // 1. Optimistic removal (callback provided by FeedScreen/FeedNotifier)
    if (onLocalRemove != null) {
      onLocalRemove();
    }

    // 2. Connectivity check
    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline && _feedRepo != null) {
      unawaited(
        _feedRepo.notInterested(
          contentType: contentType,
          contentId: contentId ?? videoId,
          reason: reason,
        ),
      );
    } else {
      // Queue it
      await _queueService.queueAction(
        videoId: videoId,
        actionType: 'not_interested',
        payload: {
          'contentType': contentType.value,
          'contentId': contentId ?? videoId,
          'reason': reason,
        },
      );
    }
  }

  /// Follow a user optimistically.
  Future<void> onFollowUser(BuildContext context, String creatorId) async {
    HapticFeedback.lightImpact();
    _overrides.setIsFollowing(creatorId, isFollowing: true);

    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline && _profileRepo != null) {
      final result = await _profileRepo.followUser(creatorId);
      if (!result.isSuccess) {
        _overrides.setIsFollowing(creatorId, isFollowing: false);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to follow: ${result.error}')),
          );
        }
      }
    } else {
      await _queueService.queueAction(
        videoId: 'user_$creatorId',
        actionType: 'follow',
        payload: {'followingId': creatorId},
      );
    }
  }

  /// Unfollow a user optimistically.
  Future<void> onUnfollowUser(BuildContext context, String creatorId) async {
    HapticFeedback.lightImpact();
    _overrides.setIsFollowing(creatorId, isFollowing: false);

    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline && _profileRepo != null) {
      final result = await _profileRepo.unfollowUser(creatorId);
      if (!result.isSuccess) {
        _overrides.setIsFollowing(creatorId, isFollowing: true);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to unfollow: ${result.error}')),
          );
        }
      }
    } else {
      await _queueService.queueAction(
        videoId: 'user_$creatorId',
        actionType: 'unfollow',
        payload: {'followingId': creatorId},
      );
    }
  }

  /// Like/unlike a comment. Optimistically providing instant haptics and queueing if offline.
  Future<void> onLikeComment(VideoComment comment) async {
    HapticFeedback.lightImpact();

    final connectivityResult = await _connectivity.checkConnectivity();
    final isOnline = connectivityResult.any(
      (r) => r != ConnectivityResult.none,
    );

    if (isOnline) {
      final result = comment.isLiked
          ? await _repo.unlikeComment(comment.id)
          : await _repo.likeComment(comment.id);

      if (!result.isSuccess) {
        throw Exception(result.error);
      }
    } else {
      // Offline: Queue it
      await _queueService.queueAction(
        videoId: 'comment_${comment.id}',
        actionType: comment.isLiked ? 'unlike_comment' : 'like_comment',
        payload: {'commentId': comment.id},
      );
    }
  }
}

final videoInteractionCallbacksProvider = Provider<VideoInteractionCallbacks>((
  ref,
) {
  final repo = ref.watch(interactionRepositoryProvider);
  final overrides = ref.read(videoInteractionOverridesProvider.notifier);
  final queueService = ref.watch(actionQueueServiceProvider);
  final shareLinkRepo = ref.watch(shareLinkRepositoryProvider);
  final feedRepo = ref.watch(feedRepositoryProvider);
  final profileRepo = ref.watch(profileRepositoryProvider);
  return VideoInteractionCallbacks(
    repo: repo,
    overrides: overrides,
    queueService: queueService,
    shareLinkRepo: shareLinkRepo,
    feedRepo: feedRepo,
    profileRepo: profileRepo,
    onBookmarkChanged: () => ref.invalidate(userBookmarkVideosListProvider),
  );
});
