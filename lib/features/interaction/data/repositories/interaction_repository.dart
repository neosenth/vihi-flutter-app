import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;
import 'package:vihi_api/interaction/v1/interaction.connect.client.dart';

import '../../../../core/network/api_client.dart';
import '../../../feed/domain/content_comment.dart';

/// Result wrapper for interaction operations.
class InteractionResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  InteractionResult.success(this.data) : error = null, isSuccess = true;
  InteractionResult.failure(this.error) : data = null, isSuccess = false;
}

/// Like result: (isLiked, likeCount).
class LikeResult {
  const LikeResult({required this.isLiked, required this.likeCount});
  final bool isLiked;
  final int likeCount;
}

/// Bookmark result: (isBookmarked, bookmarkCount).
class BookmarkResult {
  const BookmarkResult({
    required this.isBookmarked,
    required this.bookmarkCount,
  });
  final bool isBookmarked;
  final int bookmarkCount;
}

/// Share result: success, share count, and canonical share URL for the content item.
class ShareResult {
  const ShareResult({required this.success, this.shareCount, this.shareUrl});
  final bool success;
  final int? shareCount;

  /// Canonical share link (e.g. https://vihi.neosenth.com/v/{contentId}).
  final String? shareUrl;
}

/// View-tracking result returned when a playback session starts.
class TrackContentViewResult {
  const TrackContentViewResult({required this.viewId, required this.isNewView});

  final String viewId;
  final bool isNewView;
}

/// Buffered behavioral event emitted from playback or content chrome.
class BufferedContentEvent {
  const BufferedContentEvent({
    required this.contentId,
    required this.sessionId,
    required this.eventType,
    required this.timestampMs,
    this.playbackPositionMs,
    this.metadata = const {},
    this.viewId,
  });

  final String contentId;
  final String sessionId;
  final iv1.ContentEventType eventType;
  final int timestampMs;
  final int? playbackPositionMs;
  final Map<String, String> metadata;
  final String? viewId;

  iv1.ContentEvent toProto() {
    final event = iv1.ContentEvent(
      contentId: contentId,
      eventType: eventType,
      timestamp: fixnum.Int64(timestampMs),
      metadata: Map<String, String>.from(metadata),
    );
    if (playbackPositionMs != null) {
      event.playbackPositionMs = playbackPositionMs!;
    }
    final trimmedViewId = viewId?.trim();
    if (trimmedViewId != null && trimmedViewId.isNotEmpty) {
      event.viewId = trimmedViewId;
    }
    return event;
  }

  Map<String, dynamic> toJson() {
    return {
      'contentId': contentId,
      'sessionId': sessionId,
      'eventType': eventType.value,
      'timestampMs': timestampMs,
      'playbackPositionMs': playbackPositionMs,
      'metadata': metadata,
      'viewId': viewId,
    };
  }

  factory BufferedContentEvent.fromJson(Map<String, dynamic> json) {
    final rawMetadata = json['metadata'];
    final metadata = <String, String>{};
    if (rawMetadata is Map) {
      rawMetadata.forEach((key, value) {
        metadata['$key'] = '$value';
      });
    }
    return BufferedContentEvent(
      contentId: json['contentId'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
      eventType:
          iv1.ContentEventType.valueOf((json['eventType'] as num?)?.toInt() ?? 0) ??
          iv1.ContentEventType.CONTENT_EVENT_TYPE_UNSPECIFIED,
      timestampMs: (json['timestampMs'] as num?)?.toInt() ?? 0,
      playbackPositionMs: (json['playbackPositionMs'] as num?)?.toInt(),
      metadata: metadata,
      viewId: (json['viewId'] as String?)?.trim().isEmpty ?? true
          ? null
          : (json['viewId'] as String).trim(),
    );
  }
}

class BatchTrackEventsResult {
  const BatchTrackEventsResult({
    required this.acceptedCount,
    required this.rejectedCount,
  });

  final int acceptedCount;
  final int rejectedCount;
}

/// Snapshot of aggregate counters/state for a content item.
class ContentInteractionStateResult {
  const ContentInteractionStateResult({
    required this.commentCount,
    required this.hasCommented,
  });

  final int commentCount;
  final bool hasCommented;
}

/// Result of deleting a comment.
class DeleteCommentResult {
  const DeleteCommentResult({
    required this.commentCount,
    required this.countDelta,
  });

  final int commentCount;
  final int countDelta;
}

/// Repository for InteractionService (like, bookmark, share, comments).
class InteractionRepository {
  InteractionRepository(this._transport);

  final Transport _transport;

  InteractionServiceClient get _client => InteractionServiceClient(_transport);

  /// Start tracking a content view session.
  Future<InteractionResult<TrackContentViewResult>> trackContentView(
    String contentId, {
    required String sessionId,
    String source = '',
    String? referrerContentId,
  }) async {
    try {
      final response = await _client.trackContentView(
        iv1.TrackContentViewRequest(
          contentId: contentId,
          sessionId: sessionId,
          source: source,
          referrerContentId: referrerContentId ?? '',
        ),
      );
      return InteractionResult.success(
        TrackContentViewResult(
          viewId: response.viewId,
          isNewView: response.isNewView,
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Push in-progress playback metrics for an existing view session.
  Future<InteractionResult<bool>> updateViewProgress(
    String viewId, {
    required int watchTimeMs,
    required int mediaDurationMs,
    required double watchPercentage,
    bool isSoundOn = true,
    bool isFullscreen = true,
  }) async {
    try {
      final response = await _client.updateViewProgress(
        iv1.UpdateViewProgressRequest(
          viewId: viewId,
          watchTimeMs: watchTimeMs,
          mediaDurationMs: mediaDurationMs,
          watchPercentage: watchPercentage,
          isSoundOn: isSoundOn,
          isFullscreen: isFullscreen,
        ),
      );
      return InteractionResult.success(response.success);
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Complete an existing view session with the final playback summary.
  Future<InteractionResult<bool>> completeViewSession(
    String viewId, {
    required int finalWatchTimeMs,
    required double finalWatchPercentage,
    required iv1.ContentExitReason exitReason,
    int replayCount = 0,
    int loopCount = 0,
  }) async {
    try {
      final response = await _client.completeViewSession(
        iv1.CompleteViewSessionRequest(
          viewId: viewId,
          finalWatchTimeMs: finalWatchTimeMs,
          finalWatchPercentage: finalWatchPercentage,
          replayCount: replayCount,
          loopCount: loopCount,
          exitReason: exitReason,
        ),
      );
      return InteractionResult.success(response.success);
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  Future<InteractionResult<bool>> trackContentEvent(
    BufferedContentEvent event,
  ) async {
    try {
      final response = await _client.trackContentEvent(
        iv1.TrackContentEventRequest(
          event: event.toProto(),
          sessionId: event.sessionId,
        ),
      );
      return InteractionResult.success(response.success);
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  Future<InteractionResult<BatchTrackEventsResult>> batchTrackEvents({
    required String sessionId,
    required List<BufferedContentEvent> events,
  }) async {
    if (events.isEmpty) {
      return InteractionResult.success(
        const BatchTrackEventsResult(acceptedCount: 0, rejectedCount: 0),
      );
    }
    try {
      final response = await _client.batchTrackEvents(
        iv1.BatchTrackEventsRequest(
          sessionId: sessionId,
          events: events.map((event) => event.toProto()),
        ),
      );
      return InteractionResult.success(
        BatchTrackEventsResult(
          acceptedCount: response.acceptedCount.toInt(),
          rejectedCount: response.rejectedCount.toInt(),
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Like a content item (idempotent toggle). Returns current isLiked and likeCount.
  Future<InteractionResult<LikeResult>> likeContent(String contentId) async {
    try {
      final response = await _client.likeContent(
        iv1.LikeContentRequest(contentId: contentId),
      );
      return InteractionResult.success(
        LikeResult(
          isLiked: response.isLiked,
          likeCount: response.likeCount.toInt(),
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Unlike a content item. Returns updated like state and count.
  Future<InteractionResult<LikeResult>> unlikeContent(String contentId) async {
    try {
      final response = await _client.unlikeContent(
        iv1.UnlikeContentRequest(contentId: contentId),
      );
      return InteractionResult.success(
        LikeResult(isLiked: false, likeCount: response.likeCount.toInt()),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Bookmark/save a content item. Returns current isBookmarked and bookmarkCount.
  Future<InteractionResult<BookmarkResult>> bookmarkContent(
    String contentId,
  ) async {
    try {
      final response = await _client.bookmarkContent(
        iv1.BookmarkContentRequest(contentId: contentId),
      );
      return InteractionResult.success(
        BookmarkResult(
          isBookmarked: response.isBookmarked,
          bookmarkCount: response.bookmarkCount.toInt(),
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Remove bookmark. Returns updated bookmarkCount.
  Future<InteractionResult<BookmarkResult>> removeBookmark(
    String contentId,
  ) async {
    try {
      final response = await _client.removeBookmark(
        iv1.RemoveBookmarkRequest(contentId: contentId),
      );
      return InteractionResult.success(
        BookmarkResult(
          isBookmarked: false,
          bookmarkCount: response.bookmarkCount.toInt(),
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Record a content share. Optionally pass platform (e.g. SHARE_PLATFORM_COPY_LINK).
  Future<InteractionResult<ShareResult>> shareContent(
    String contentId, {
    iv1.SharePlatform platform = iv1.SharePlatform.SHARE_PLATFORM_UNSPECIFIED,
  }) async {
    try {
      final response = await _client.shareContent(
        iv1.ShareContentRequest(contentId: contentId, platform: platform),
      );
      final shareUrl = response.shareUrl.isNotEmpty ? response.shareUrl : null;
      return InteractionResult.success(
        ShareResult(
          success: response.success,
          shareCount: response.shareCount > 0
              ? response.shareCount.toInt()
              : null,
          shareUrl: shareUrl,
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Get comments for a content item. sortBy: "newest", "oldest", "popular".
  Future<InteractionResult<List<ContentComment>>> getContentComments(
    String contentId, {
    int page = 1,
    int pageSize = 20,
    String sortBy = 'newest',
  }) async {
    try {
      final response = await _client.getContentComments(
        iv1.GetContentCommentsRequest(
          contentId: contentId,
          sortBy: sortBy,
          pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        ),
      );
      final list = response.comments.map(_commentProtoToDomain).toList();
      return InteractionResult.success(list);
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Get replies for a comment.
  Future<InteractionResult<List<ContentComment>>> getCommentReplies(
    String commentId, {
    int page = 1,
    int pageSize = 100,
  }) async {
    try {
      final response = await _client.getCommentReplies(
        iv1.GetCommentRepliesRequest(
          commentId: commentId,
          pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        ),
      );
      final list = response.replies.map(_commentProtoToDomain).toList();
      return InteractionResult.success(list);
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Create a comment. parentId optional for replies.
  Future<InteractionResult<ContentComment>> createComment(
    String contentId,
    String content, {
    String? parentId,
  }) async {
    try {
      final response = await _client.createComment(
        iv1.CreateCommentRequest(
          contentId: contentId,
          content: content,
          parentId: parentId ?? '',
        ),
      );
      if (!response.hasComment()) {
        return InteractionResult.failure('No comment in response');
      }
      return InteractionResult.success(_commentProtoToDomain(response.comment));
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Like a comment.
  Future<InteractionResult<LikeResult>> likeComment(String commentId) async {
    try {
      final response = await _client.likeComment(
        iv1.LikeCommentRequest(commentId: commentId),
      );
      return InteractionResult.success(
        LikeResult(
          isLiked: response.isLiked,
          likeCount: response.likeCount.toInt(),
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Unlike a comment.
  Future<InteractionResult<LikeResult>> unlikeComment(String commentId) async {
    try {
      final response = await _client.unlikeComment(
        iv1.UnlikeCommentRequest(commentId: commentId),
      );
      return InteractionResult.success(
        LikeResult(isLiked: false, likeCount: response.likeCount.toInt()),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Update a comment.
  Future<InteractionResult<ContentComment>> updateComment(
    String commentId,
    String content,
  ) async {
    try {
      final response = await _client.updateComment(
        iv1.UpdateCommentRequest(commentId: commentId, content: content),
      );
      if (!response.hasComment()) {
        return InteractionResult.failure('No comment in response');
      }
      return InteractionResult.success(_commentProtoToDomain(response.comment));
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Delete a comment.
  Future<InteractionResult<DeleteCommentResult>> deleteComment(
    String commentId,
  ) async {
    try {
      final response = await _client.deleteComment(
        iv1.DeleteCommentRequest(commentId: commentId),
      );
      return InteractionResult.success(
        DeleteCommentResult(
          commentCount: response.commentCount.toInt(),
          countDelta: response.countDelta.toInt(),
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Fetch aggregate interaction state for one content item.
  Future<InteractionResult<ContentInteractionStateResult>>
  getContentInteractionState(String contentId) async {
    try {
      final response = await _client.getContentInteractionState(
        iv1.GetContentInteractionStateRequest(contentId: contentId),
      );
      return InteractionResult.success(
        ContentInteractionStateResult(
          commentCount: response.commentCount.toInt(),
          hasCommented: response.hasCommented,
        ),
      );
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Report a content item for policy violation.
  Future<InteractionResult<bool>> reportContent(
    String contentId, {
    iv1.ContentReportReason reason =
        iv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
    String? details,
  }) async {
    try {
      final response = await _client.reportContent(
        iv1.ReportContentRequest(
          contentId: contentId,
          reason: reason,
          details: details ?? '',
        ),
      );
      return InteractionResult.success(response.success);
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  /// Report a comment for policy violation.
  Future<InteractionResult<bool>> reportComment(
    String commentId, {
    iv1.ContentReportReason reason =
        iv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
    String? details,
  }) async {
    try {
      final response = await _client.reportComment(
        iv1.ReportCommentRequest(
          commentId: commentId,
          reason: reason,
          details: details ?? '',
        ),
      );
      return InteractionResult.success(response.success);
    } on ConnectException catch (e) {
      return InteractionResult.failure(e.message);
    } catch (e) {
      return InteractionResult.failure(e.toString());
    }
  }

  static ContentComment _commentProtoToDomain(iv1.Comment c) {
    final username = c.hasUser() && c.user.username.isNotEmpty
        ? c.user.username
        : (c.userId.isNotEmpty ? 'user' : '');
    final avatarUrl = c.hasUser() && c.user.avatarUrl.isNotEmpty
        ? c.user.avatarUrl
        : null;
    return ContentComment(
      id: c.id,
      authorId: c.userId,
      authorUsername: username,
      authorAvatarUrl: avatarUrl,
      text: c.content,
      createdAt: c.createdAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(
              c.createdAt.toInt() * 1000,
              isUtc: true,
            )
          : null,
      parentId: c.parentId.isNotEmpty ? c.parentId : null,
      likeCount: c.likeCount.toInt(),
      replyCount: c.replyCount.toInt(),
      isLiked: c.isLiked,
    );
  }
}

final interactionRepositoryProvider = Provider<InteractionRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return InteractionRepository(transport);
});
