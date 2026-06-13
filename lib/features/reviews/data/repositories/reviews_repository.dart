import 'dart:async';
import 'dart:io';

import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as commonv1;
import 'package:vihi_api/gig/v1/gig.connect.client.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/interaction/v1/interaction.connect.client.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as interactionv1;

import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../domain/entities/review_models.dart';
import '../services/review_attachment_processing.dart';

class ReviewResult<T> {
  const ReviewResult.success(this.data) : error = null, isSuccess = true;

  const ReviewResult.failure(this.error) : data = null, isSuccess = false;

  final T? data;
  final String? error;
  final bool isSuccess;
}

class ReviewsRepository {
  ReviewsRepository(this._transport, this._storage);

  final Transport _transport;
  final AuthStorage _storage;

  GigServiceClient get _gigService => GigServiceClient(_transport);
  InteractionServiceClient get _interactionService =>
      InteractionServiceClient(_transport);

  Future<ReviewResult<ReviewSummary>> getReviewSummary(String userId) async {
    if (userId.trim().isEmpty) {
      return const ReviewResult.failure('User ID is required');
    }
    try {
      final response = await _gigService.getUserRatingSummary(
        gigv1.GetUserRatingSummaryRequest(userId: userId.trim()),
      );
      final summary = response.summary;
      final distribution = summary.distribution;
      return ReviewResult.success(
        ReviewSummary(
          userId: summary.userId,
          averageRating: summary.avgRating,
          totalRatings: summary.totalRatings,
          totalReviews: summary.totalReviews,
          completedGigsAsPro: summary.completedGigsAsPro,
          completedGigsAsClient: summary.completedGigsAsClient,
          cancellationCount: summary.cancellationCount,
          fiveStarCount: distribution.fiveStar,
          fourStarCount: distribution.fourStar,
          threeStarCount: distribution.threeStar,
          twoStarCount: distribution.twoStar,
          oneStarCount: distribution.oneStar,
        ),
      );
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<ReviewPage>> getReviews({
    required String userId,
    int page = 1,
    int pageSize = 10,
    bool reviewsOnly = true,
    ReviewSortOrder sortOrder = ReviewSortOrder.newest,
  }) async {
    if (userId.trim().isEmpty) {
      return const ReviewResult.failure('User ID is required');
    }
    try {
      final response = await _gigService.getUserRatings(
        gigv1.GetUserRatingsRequest(
          userId: userId.trim(),
          pagination: commonv1.PaginationRequest(
            page: page,
            pageSize: pageSize,
          ),
          reviewsOnly: reviewsOnly,
          sortOrder: sortOrder == ReviewSortOrder.oldest
              ? gigv1.RatingSortOrder.RATING_SORT_ORDER_OLDEST
              : gigv1.RatingSortOrder.RATING_SORT_ORDER_NEWEST,
        ),
      );
      return ReviewResult.success(
        ReviewPage(
          reviews: response.ratings.map(_mapReview).toList(growable: false),
          hasNext: response.pagination.hasNext,
          totalItems: response.pagination.totalItems.toInt(),
        ),
      );
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<Review?>> getMyReviewForGig(String gigId) async {
    if (gigId.trim().isEmpty) {
      return const ReviewResult.failure('Gig ID is required');
    }
    try {
      final response = await _gigService.getMyReviewForGig(
        gigv1.GetMyReviewForGigRequest(gigId: gigId.trim()),
      );
      return ReviewResult.success(
        response.found && response.rating.id.trim().isNotEmpty
            ? _mapReview(response.rating)
            : null,
      );
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<Review>> submitReview({
    required String gigId,
    required int score,
    String reviewText = '',
    List<ReviewDraftAttachment> attachments = const [],
  }) async {
    try {
      final uploaded = await _uploadAttachments(attachments);
      if (!uploaded.isSuccess || uploaded.data == null) {
        return ReviewResult.failure(
          uploaded.error ?? 'Failed to upload review media',
        );
      }
      final response = await _gigService.submitRating(
        gigv1.SubmitRatingRequest(
          gigId: gigId.trim(),
          score: score,
          reviewText: reviewText.trim(),
          confirmedUploadIds: uploaded.data!,
        ),
      );
      return ReviewResult.success(_mapReview(response.rating));
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<Review>> updateReview({
    required String ratingId,
    required int score,
    String reviewText = '',
    List<ReviewDraftAttachment>? attachments,
  }) async {
    try {
      List<String>? confirmedUploadIds;
      if (attachments != null) {
        final uploaded = await _uploadAttachments(attachments);
        if (!uploaded.isSuccess || uploaded.data == null) {
          return ReviewResult.failure(
            uploaded.error ?? 'Failed to upload review media',
          );
        }
        confirmedUploadIds = uploaded.data!;
      }

      final request = gigv1.UpdateRatingRequest(
        ratingId: ratingId,
        score: score,
        reviewText: reviewText.trim(),
        confirmedUploadIds: confirmedUploadIds,
      );
      final response = await _gigService.updateRating(request);
      return ReviewResult.success(_mapReview(response.rating));
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<void>> deleteReview(String ratingId) async {
    try {
      await _gigService.deleteRating(
        gigv1.DeleteRatingRequest(ratingId: ratingId),
      );
      return const ReviewResult.success(null);
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<ReviewFeedback>> setHelpfulVote({
    required String ratingId,
    required ReviewFeedbackVote vote,
  }) async {
    try {
      final response = await _gigService.setRatingFeedback(
        gigv1.SetRatingFeedbackRequest(
          ratingId: ratingId,
          vote: _toProtoFeedbackVote(vote),
        ),
      );
      return ReviewResult.success(
        ReviewFeedback(
          helpfulCount: response.feedback.helpfulCount,
          notHelpfulCount: response.feedback.notHelpfulCount,
          viewerVote: _fromProtoFeedbackVote(response.feedback.viewerVote),
        ),
      );
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<void>> reportReview({
    required String ratingId,
    required interactionv1.ContentReportReason reason,
    String? details,
  }) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null || userId.isEmpty) {
        return const ReviewResult.failure('User not logged in');
      }
      await _interactionService.reportRating(
        interactionv1.ReportRatingRequest(
          ratingId: ratingId,
          reason: reason,
          details: details ?? '',
        ),
      );
      return const ReviewResult.success(null);
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<UploadedReviewAttachment>> uploadAttachment(
    ReviewDraftAttachment attachment, {
    void Function(double progress)? onProgress,
    int index = 0,
  }) async {
    try {
      final sourceFile = await _resolveSourceFile(attachment);
      final thumbnailFile = await _resolveThumbnailFile(attachment);
      if (!await sourceFile.exists() || !await thumbnailFile.exists()) {
        return const ReviewResult.failure('Attachment files are unavailable');
      }

      final sourceSize = await sourceFile.length();
      final thumbnailSize = await thumbnailFile.length();
      final sourceContentType =
          ReviewAttachmentProcessingService.contentTypeForSource(attachment);
      final thumbnailContentType =
          ReviewAttachmentProcessingService.contentTypeForThumbnail(attachment);

      final initResponse = await _gigService.initiateReviewMediaUpload(
        gigv1.InitiateReviewMediaUploadRequest(
          mediaKind: attachment.isVideo
              ? gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_VIDEO
              : gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_IMAGE,
          sourceSpec: gigv1.ReviewUploadAssetSpec(
            filename: ReviewAttachmentProcessingService.preferredFilename(
              attachment,
              isThumbnail: false,
              index: index,
            ),
            fileSize: Int64(sourceSize),
            contentType: sourceContentType,
          ),
          thumbnailSpec: gigv1.ReviewUploadAssetSpec(
            filename: ReviewAttachmentProcessingService.preferredFilename(
              attachment,
              isThumbnail: true,
              index: index,
            ),
            fileSize: Int64(thumbnailSize),
            contentType: thumbnailContentType,
          ),
        ),
      );

      final sourceEtag = await _uploadFileToTarget(
        filePath: sourceFile.path,
        target: initResponse.sourceUpload,
        onProgress: onProgress == null
            ? null
            : (value) => onProgress(value * 0.75),
      );
      final thumbnailEtag = await _uploadFileToTarget(
        filePath: thumbnailFile.path,
        target: initResponse.thumbnailUpload,
        onProgress: onProgress == null
            ? null
            : (value) => onProgress(0.75 + (value * 0.25)),
      );

      final confirmResponse = await _gigService.confirmReviewMediaUpload(
        gigv1.ConfirmReviewMediaUploadRequest(
          mediaKind: attachment.isVideo
              ? gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_VIDEO
              : gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_IMAGE,
          sourceUploadId: initResponse.sourceUpload.uploadId,
          sourceEtag: sourceEtag,
          thumbnailUploadId: initResponse.thumbnailUpload.uploadId,
          thumbnailEtag: thumbnailEtag,
        ),
      );

      return ReviewResult.success(
        UploadedReviewAttachment(
          confirmedUploadId: confirmResponse.confirmedUploadId,
          remoteMedia: _mapReviewMedia(confirmResponse.media),
        ),
      );
    } on ConnectException catch (e) {
      return ReviewResult.failure(e.message);
    } catch (e) {
      return ReviewResult.failure(e.toString());
    }
  }

  Future<ReviewResult<List<String>>> _uploadAttachments(
    List<ReviewDraftAttachment> attachments,
  ) async {
    final uploadIds = <String>[];
    for (var index = 0; index < attachments.length; index++) {
      final result = await uploadAttachment(attachments[index], index: index);
      if (!result.isSuccess || result.data == null) {
        return ReviewResult.failure(
          result.error ?? 'Failed to upload attachment',
        );
      }
      uploadIds.add(result.data!.confirmedUploadId);
    }
    return ReviewResult.success(uploadIds);
  }

  Future<String> _uploadFileToTarget({
    required String filePath,
    required gigv1.ReviewUploadTarget target,
    void Function(double progress)? onProgress,
  }) async {
    final file = File(filePath);
    final fileSize = await file.length();
    final task = await BackgroundMediaQueue.instance.enqueueUpload(
      filePath: filePath,
      uploadUrl: target.uploadUrl,
      headers: Map<String, String>.from(target.headers),
      fileSize: fileSize,
      tag: 'review_media_upload',
    );

    StreamSubscription<MediaTask>? progressSubscription;
    if (onProgress != null) {
      progressSubscription = BackgroundMediaQueue.instance
          .watchTask(task.id)
          .listen((update) {
            onProgress(update.progress);
          });
    }

    try {
      final completed = await BackgroundMediaQueue.instance.awaitTask(task.id);
      if (completed.status != MediaTaskStatus.completed) {
        throw StateError(completed.error ?? 'Upload failed');
      }
      final etag = (completed as UploadTask).etag?.replaceAll('"', '') ?? '';
      if (etag.isEmpty) {
        throw StateError('Upload response invalid');
      }
      return etag;
    } finally {
      await progressSubscription?.cancel();
    }
  }

  Future<File> _resolveSourceFile(ReviewDraftAttachment attachment) async {
    if (attachment.sourceFile != null) {
      return attachment.sourceFile!;
    }
    final remote = (attachment.remoteSourceUrl ?? '').trim();
    if (remote.isEmpty) {
      throw StateError('Missing review media source');
    }
    return AppMediaCacheManager.instance.getSingleFile(
      remote,
      key: mediaCacheKey(remote),
    );
  }

  Future<File> _resolveThumbnailFile(ReviewDraftAttachment attachment) async {
    if (attachment.thumbnailFile != null) {
      return attachment.thumbnailFile!;
    }
    final remote = (attachment.remoteThumbnailUrl ?? '').trim().isNotEmpty
        ? attachment.remoteThumbnailUrl!.trim()
        : (attachment.remoteSourceUrl ?? '').trim();
    if (remote.isEmpty) {
      throw StateError('Missing review media thumbnail');
    }
    return AppMediaCacheManager.instance.getSingleFile(
      remote,
      key: mediaCacheKey(remote),
    );
  }

  Review _mapReview(gigv1.Rating rating) {
    final rater = rating.rater;
    final displayName = userFullNameOrUsername(
      displayName: rater.displayName,
      username: rater.username,
      fallback: 'Anonymous',
    );
    return Review(
      id: rating.id,
      gigId: rating.gigId,
      reviewerUserId: rater.userId.trim().isNotEmpty
          ? rater.userId.trim()
          : rating.raterId.trim(),
      ratedUserId: rating.ratedUserId.trim(),
      reviewerName: displayName,
      reviewerUsername: rater.username.trim().isEmpty
          ? null
          : rater.username.trim(),
      reviewerAvatarUrl: rater.avatarUrl.trim().isEmpty
          ? null
          : rater.avatarUrl.trim(),
      score: rating.score,
      createdAt: _fromUnixSeconds(rating.createdAt.toInt()),
      updatedAt: _fromUnixSeconds(rating.updatedAt.toInt()),
      reviewText: rating.reviewText.trim(),
      media: rating.media.map(_mapReviewMedia).toList(growable: false),
      feedback: ReviewFeedback(
        helpfulCount: rating.feedback.helpfulCount,
        notHelpfulCount: rating.feedback.notHelpfulCount,
        viewerVote: _fromProtoFeedbackVote(rating.feedback.viewerVote),
      ),
      permissions: ReviewViewerPermissions(
        canEdit: rating.viewerPermissions.canEdit,
        canDelete: rating.viewerPermissions.canDelete,
        canVote: rating.viewerPermissions.canVote,
        canReport: rating.viewerPermissions.canReport,
      ),
    );
  }

  ReviewMediaAttachment _mapReviewMedia(gigv1.ReviewMedia media) {
    return ReviewMediaAttachment(
      id: media.id,
      type: media.kind == gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_VIDEO
          ? ReviewMediaType.video
          : ReviewMediaType.image,
      sourceUrl: media.sourceUrl,
      thumbnailUrl: media.thumbnailUrl,
      mimeType: media.mimeType,
      width: media.width,
      height: media.height,
      durationMs: media.durationMs.toInt(),
      sortOrder: media.sortOrder,
    );
  }

  DateTime _fromUnixSeconds(int seconds) {
    if (seconds <= 0) {
      return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal();
    }
    return DateTime.fromMillisecondsSinceEpoch(
      seconds * 1000,
      isUtc: true,
    ).toLocal();
  }

  gigv1.RatingFeedbackVote _toProtoFeedbackVote(ReviewFeedbackVote vote) {
    switch (vote) {
      case ReviewFeedbackVote.helpful:
        return gigv1.RatingFeedbackVote.RATING_FEEDBACK_VOTE_HELPFUL;
      case ReviewFeedbackVote.notHelpful:
        return gigv1.RatingFeedbackVote.RATING_FEEDBACK_VOTE_NOT_HELPFUL;
      case ReviewFeedbackVote.none:
        return gigv1.RatingFeedbackVote.RATING_FEEDBACK_VOTE_UNSPECIFIED;
    }
  }

  ReviewFeedbackVote _fromProtoFeedbackVote(gigv1.RatingFeedbackVote vote) {
    switch (vote) {
      case gigv1.RatingFeedbackVote.RATING_FEEDBACK_VOTE_HELPFUL:
        return ReviewFeedbackVote.helpful;
      case gigv1.RatingFeedbackVote.RATING_FEEDBACK_VOTE_NOT_HELPFUL:
        return ReviewFeedbackVote.notHelpful;
      case gigv1.RatingFeedbackVote.RATING_FEEDBACK_VOTE_UNSPECIFIED:
        return ReviewFeedbackVote.none;
    }
    return ReviewFeedbackVote.none;
  }
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final storage = ref.watch(authStorageProvider);
  return ReviewsRepository(transport, storage);
});
