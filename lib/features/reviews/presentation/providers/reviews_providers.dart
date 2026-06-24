import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/reviews_repository.dart';
import '../../domain/entities/review_models.dart';
import '../../../profile/presentation/providers/viewer_profile_provider.dart';

class ReviewListQuery {
  const ReviewListQuery({required this.userId});

  final String userId;

  @override
  bool operator ==(Object other) {
    return other is ReviewListQuery && other.userId == userId;
  }

  @override
  int get hashCode => userId.hashCode;
}

class ReviewListState {
  const ReviewListState({
    this.reviews = const [],
    this.sortOrder = ReviewSortOrder.newest,
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  final List<Review> reviews;
  final ReviewSortOrder sortOrder;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  ReviewListState copyWith({
    List<Review>? reviews,
    ReviewSortOrder? sortOrder,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return ReviewListState(
      reviews: reviews ?? this.reviews,
      sortOrder: sortOrder ?? this.sortOrder,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ReviewListController extends Notifier<ReviewListState> {
  ReviewListController(this.query);

  final ReviewListQuery query;

  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;
  int _requestGeneration = 0;

  bool get _canUseRef => !_disposed && ref.mounted;
  ReviewsRepository get _repo => ref.read(reviewsRepositoryProvider);

  @override
  ReviewListState build() {
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() => _disposed = true);
    }
    if (query.userId.isEmpty) {
      return const ReviewListState();
    }
    if (!_bootstrapped) {
      _bootstrapped = true;
      Future<void>.microtask(_loadInitial);
    }
    return const ReviewListState(isLoading: true);
  }

  Future<void> _loadInitial() async {
    if (!_canUseRef) return;
    final sortOrder = state.sortOrder;
    final requestGeneration = ++_requestGeneration;
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repo.getReviews(
      userId: query.userId,
      page: 1,
      pageSize: 10,
      sortOrder: sortOrder,
    );
    if (!_canUseRef || requestGeneration != _requestGeneration) return;
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        isLoading: false,
        hasMore: false,
        error: result.error ?? 'Failed to load reviews',
      );
      return;
    }
    state = ReviewListState(
      reviews: result.data!.reviews,
      sortOrder: sortOrder,
      page: 2,
      hasMore: result.data!.hasNext,
      isLoading: false,
    );
  }

  Future<void> refresh() async {
    await _loadInitial();
  }

  Future<void> setSortOrder(ReviewSortOrder sortOrder) async {
    if (state.sortOrder == sortOrder && state.reviews.isNotEmpty) {
      return;
    }
    state = state.copyWith(
      sortOrder: sortOrder,
      reviews: const [],
      page: 1,
      hasMore: false,
      isLoading: true,
      isLoadingMore: false,
      clearError: true,
    );
    await _loadInitial();
  }

  Future<void> loadMore() async {
    if (!_canUseRef || query.userId.isEmpty) return;
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    final currentPage = state.page;
    final currentSortOrder = state.sortOrder;
    final requestGeneration = ++_requestGeneration;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    final result = await _repo.getReviews(
      userId: query.userId,
      page: currentPage,
      pageSize: 10,
      sortOrder: currentSortOrder,
    );
    if (!_canUseRef || requestGeneration != _requestGeneration) return;
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        isLoadingMore: false,
        error: result.error ?? 'Failed to load more reviews',
      );
      return;
    }

    final mergedById = LinkedHashMap<String, Review>.fromEntries(
      state.reviews.map((review) => MapEntry(review.id, review)),
    );
    for (final review in result.data!.reviews) {
      mergedById[review.id] = review;
    }
    state = state.copyWith(
      reviews: mergedById.values.toList(growable: false),
      page: currentPage + 1,
      hasMore: result.data!.hasNext,
      isLoadingMore: false,
    );
  }

  void upsertReview(Review review) {
    final items = [...state.reviews];
    final index = items.indexWhere((item) => item.id == review.id);
    if (index == -1) {
      items.insert(0, review);
    } else {
      items[index] = review;
    }
    state = state.copyWith(reviews: items);
  }

  void removeReview(String reviewId) {
    state = state.copyWith(
      reviews: state.reviews
          .where((review) => review.id != reviewId)
          .toList(growable: false),
    );
  }
}

final reviewSummaryProvider = FutureProvider.autoDispose
    .family<ReviewSummary, String>((ref, userId) async {
      if (userId.isEmpty) {
        return const ReviewSummary(
          userId: '',
          averageRating: 0,
          totalRatings: 0,
          totalReviews: 0,
          completedBookingsAsPro: 0,
          completedBookingsAsClient: 0,
          cancellationCount: 0,
          fiveStarCount: 0,
          fourStarCount: 0,
          threeStarCount: 0,
          twoStarCount: 0,
          oneStarCount: 0,
        );
      }
      final repo = ref.read(reviewsRepositoryProvider);
      final result = await repo.getReviewSummary(userId);
      if (!result.isSuccess || result.data == null) {
        throw StateError(result.error ?? 'Failed to load review summary');
      }
      return result.data!;
    });

final reviewStripProvider = FutureProvider.autoDispose
    .family<List<Review>, String>((ref, userId) async {
      if (userId.isEmpty) {
        return const [];
      }
      final repo = ref.read(reviewsRepositoryProvider);
      final result = await repo.getReviews(
        userId: userId,
        page: 1,
        pageSize: 5,
        sortOrder: ReviewSortOrder.newest,
      );
      if (!result.isSuccess || result.data == null) {
        throw StateError(result.error ?? 'Failed to load reviews');
      }
      return result.data!.reviews;
    });

final myBookingReviewProvider = FutureProvider.autoDispose.family<Review?, String>((
  ref,
  bookingId,
) async {
  if (bookingId.isEmpty) {
    return null;
  }
  final repo = ref.read(reviewsRepositoryProvider);
  final result = await repo.getMyReviewForBooking(bookingId);
  if (!result.isSuccess) {
    throw StateError(result.error ?? 'Failed to load my review');
  }
  return result.data;
});

final reviewListControllerProvider = NotifierProvider.autoDispose
    .family<ReviewListController, ReviewListState, ReviewListQuery>(
      ReviewListController.new,
    );

Future<void> invalidateReviewData(
  WidgetRef ref, {
  required String ratedUserId,
  String? bookingId,
  bool invalidateList = true,
  bool invalidateViewerProfile = true,
}) async {
  final trimmedUserId = ratedUserId.trim();
  if (trimmedUserId.isEmpty) {
    return;
  }
  if (invalidateViewerProfile) {
    final currentUserId =
        ref.read(authStateProvider).value?.user?.id.trim() ?? '';
    if (currentUserId.isNotEmpty) {
      final cache = ref.read(sqliteApiCacheServiceProvider);
      await cache.invalidate(
        namespace: ApiCachePolicies.viewerProfile.namespace,
        userScope: '$currentUserId::$trimmedUserId',
      );
    }
  }
  ref.invalidate(reviewSummaryProvider(trimmedUserId));
  ref.invalidate(reviewStripProvider(trimmedUserId));
  if (invalidateList) {
    ref.invalidate(
      reviewListControllerProvider(ReviewListQuery(userId: trimmedUserId)),
    );
  }
  if (invalidateViewerProfile) {
    ref.invalidate(viewerProfileProvider(trimmedUserId));
  }
  if (bookingId != null && bookingId.trim().isNotEmpty) {
    ref.invalidate(myBookingReviewProvider(bookingId.trim()));
  }
}
