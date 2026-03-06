import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

import '../../feed/domain/feed_video.dart';
import '../../feed/domain/video_comment.dart';
import 'video_interaction_overrides.dart';
import '../data/repositories/interaction_repository.dart';
import '../data/repositories/share_link_repository.dart';

/// Shared callbacks for like, save, share, and comments used by feed and profile.
/// Call repository and update [VideoInteractionOverridesNotifier] so UI updates without refetch.
class VideoInteractionCallbacks {
  VideoInteractionCallbacks({
    required InteractionRepository repo,
    required VideoInteractionOverridesNotifier overrides,
    ShareLinkRepository? shareLinkRepo,
  }) : _repo = repo,
       _overrides = overrides,
       _shareLinkRepo = shareLinkRepo;

  final InteractionRepository _repo;
  final VideoInteractionOverridesNotifier _overrides;
  final ShareLinkRepository? _shareLinkRepo;

  /// Toggle like. Updates overrides with new isLiked and likeCount.
  Future<void> onLike(FeedVideo video) async {
    final result = await _repo.likeVideo(video.id);
    if (result.isSuccess && result.data != null) {
      _overrides.setLike(
        video.id,
        isLiked: result.data!.isLiked,
        likeCount: result.data!.likeCount,
      );
    }
  }

  /// Toggle bookmark/save. Updates overrides with new isBookmarked and saveCount.
  Future<void> onSave(FeedVideo video) async {
    final isCurrentlyBookmarked = video.isBookmarked ?? false;
    final result = isCurrentlyBookmarked
        ? await _repo.removeBookmark(video.id)
        : await _repo.bookmarkVideo(video.id);
    if (result.isSuccess && result.data != null) {
      _overrides.setBookmark(
        video.id,
        isBookmarked: result.data!.isBookmarked,
        saveCount: result.data!.bookmarkCount,
      );
    }
  }

  /// Record share, open system share sheet with link (short URL if available, else canonical).
  Future<void> onShare(FeedVideo video) async {
    final result = await _repo.shareVideo(
      video.id,
      platform: iv1.SharePlatform.SHARE_PLATFORM_COPY_LINK,
    );
    if (result.isSuccess && result.data != null) {
      if (result.data!.shareCount != null) {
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
    String videoId,
    String text, {
    String? parentId,
    int? currentCommentCount,
  }) async {
    final result = await _repo.createComment(videoId, text, parentId: parentId);
    if (result.isSuccess) {
      final reconciled = await _repo.getVideoInteractionState(videoId);
      if (reconciled.isSuccess && reconciled.data != null) {
        _overrides.setCommentCount(videoId, reconciled.data!.commentCount);
        _overrides.setCommented(
          videoId,
          isCommented: reconciled.data!.hasCommented,
        );
      } else {
        _overrides.incrementCommentCount(
          videoId,
          currentCount: currentCommentCount ?? 0,
        );
        _overrides.setCommented(videoId, isCommented: true);
      }
    } else {
      throw Exception(result.error);
    }
  }

  /// Update a comment (for edit in sheet).
  Future<void> updateComment(String commentId, String text) async {
    final result = await _repo.updateComment(commentId, text);
    if (!result.isSuccess) throw Exception(result.error);
  }

  /// Delete a comment and decrement local comment count. Caller should pass videoId and amount for count update.
  Future<void> deleteComment(
    String commentId, {
    String? videoId,
    int? amount,
  }) async {
    final result = await _repo.deleteComment(commentId);
    if (result.isSuccess && videoId != null) {
      if (result.data != null) {
        _overrides.setCommentCount(videoId, result.data!.commentCount);
        // Safe shortcut: zero visible comments guarantees current user no longer
        // has comments on this video; avoid an extra network round-trip.
        if (result.data!.commentCount == 0) {
          _overrides.setCommented(videoId, isCommented: false);
        }
      } else {
        _overrides.decrementCommentCount(videoId, amount: amount ?? 1);
      }
    } else if (!result.isSuccess) {
      throw Exception(result.error);
    }
  }

  /// Report a video.
  Future<bool> onReportVideo(
    String videoId, {
    iv1.ReportReason reason = iv1.ReportReason.REPORT_REASON_OTHER,
    String? details,
  }) async {
    final result = await _repo.reportVideo(
      videoId,
      reason: reason,
      details: details,
    );
    return result.isSuccess && result.data == true;
  }

  /// Report a comment.
  Future<bool> onReportComment(
    String commentId, {
    iv1.ReportReason reason = iv1.ReportReason.REPORT_REASON_OTHER,
    String? details,
  }) async {
    final result = await _repo.reportComment(
      commentId,
      reason: reason,
      details: details,
    );
    return result.isSuccess && result.data == true;
  }

  /// Like/unlike a comment. Returns updated comment state (isLiked, likeCount).
  Future<LikeResult?> onLikeComment(VideoComment comment) async {
    final result = comment.isLiked
        ? await _repo.unlikeComment(comment.id)
        : await _repo.likeComment(comment.id);

    if (result.isSuccess && result.data != null) {
      return result.data;
    }
    return null;
  }
}

final videoInteractionCallbacksProvider = Provider<VideoInteractionCallbacks>((
  ref,
) {
  final repo = ref.watch(interactionRepositoryProvider);
  final overrides = ref.read(videoInteractionOverridesProvider.notifier);
  final shareLinkRepo = ref.watch(shareLinkRepositoryProvider);
  return VideoInteractionCallbacks(
    repo: repo,
    overrides: overrides,
    shareLinkRepo: shareLinkRepo,
  );
});
