import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as commonv1;
import 'package:vihi_api/booking/v1/booking.connect.client.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/interaction/v1/interaction.connect.client.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as interactionv1;

import '../../../../core/util/user_display_name.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../domain/entities/review_models.dart';

class ReviewResult<T> {
  const ReviewResult.success(this.data) : error = null, isSuccess = true;

  const ReviewResult.failure(this.error) : data = null, isSuccess = false;

  final T? data;
  final String? error;
  final bool isSuccess;
}

/// Ratings/reviews now live on booking.v1 [BookingService] (tied to a completed
/// booking). The richer legacy review surface (media attachments, helpful
/// votes, edit/delete, per-booking "my review" lookup) is not part of the booking
/// rating API; those operations are disabled here and surfaced as failures.
class ReviewsRepository {
  ReviewsRepository(this._transport, this._storage);

  final Transport _transport;
  final AuthStorage _storage;

  BookingServiceClient get _bookingService => BookingServiceClient(_transport);
  InteractionServiceClient get _interactionService =>
      InteractionServiceClient(_transport);

  Future<ReviewResult<ReviewSummary>> getReviewSummary(String userId) async {
    if (userId.trim().isEmpty) {
      return const ReviewResult.failure('User ID is required');
    }
    try {
      final response = await _bookingService.getUserRatingSummary(
        bookingv1.GetUserRatingSummaryRequest(userId: userId.trim()),
      );
      final summary = response.summary;
      final distribution = summary.distribution;
      return ReviewResult.success(
        ReviewSummary(
          userId: summary.userId,
          averageRating: summary.avgRating,
          totalRatings: summary.totalRatings,
          totalReviews: summary.totalReviews,
          completedBookingsAsPro: summary.completedBookings,
          completedBookingsAsClient: 0,
          cancellationCount: 0,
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
      final response = await _bookingService.getProRatings(
        bookingv1.GetProRatingsRequest(
          providerId: userId.trim(),
          pagination: commonv1.PaginationRequest(
            page: page,
            pageSize: pageSize,
          ),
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

  /// Per-booking "my review" lookup is not part of the booking rating API.
  Future<ReviewResult<Review?>> getMyReviewForBooking(String bookingId) async {
    return const ReviewResult.success(null);
  }

  /// Submit a rating for a completed booking. [bookingId] is the booking id.
  Future<ReviewResult<Review>> submitReview({
    required String bookingId,
    required int score,
    String reviewText = '',
    List<ReviewDraftAttachment> attachments = const [],
  }) async {
    try {
      final response = await _bookingService.submitRating(
        bookingv1.SubmitRatingRequest(
          bookingId: bookingId.trim(),
          score: score,
          reviewText: reviewText.trim(),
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
    return const ReviewResult.failure('Editing reviews is no longer supported');
  }

  Future<ReviewResult<void>> deleteReview(String ratingId) async {
    return const ReviewResult.failure(
      'Deleting reviews is no longer supported',
    );
  }

  Future<ReviewResult<ReviewFeedback>> setHelpfulVote({
    required String ratingId,
    required ReviewFeedbackVote vote,
  }) async {
    return const ReviewResult.failure(
      'Review helpfulness votes are no longer supported',
    );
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

  /// Review media attachments are not part of the booking rating API.
  Future<ReviewResult<UploadedReviewAttachment>> uploadAttachment(
    ReviewDraftAttachment attachment, {
    void Function(double progress)? onProgress,
    int index = 0,
  }) async {
    return const ReviewResult.failure(
      'Review media attachments are no longer supported',
    );
  }

  Review _mapReview(bookingv1.Rating rating) {
    final rater = rating.rater;
    final displayName = userFullNameOrUsername(
      displayName: rater.displayName,
      username: rater.username,
      fallback: 'Anonymous',
    );
    final createdAt = _fromUnixSeconds(rating.createdAt.toInt());
    return Review(
      id: rating.id,
      bookingId: rating.bookingId,
      reviewerUserId: rater.id.trim().isNotEmpty
          ? rater.id.trim()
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
      createdAt: createdAt,
      updatedAt: createdAt,
      reviewText: rating.reviewText.trim(),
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
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final storage = ref.watch(authStorageProvider);
  return ReviewsRepository(transport, storage);
});
