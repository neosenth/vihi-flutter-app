import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/profile_repository.dart';
import '../../domain/entities/profile_review.dart';

class ProfileReviewListQuery {
  const ProfileReviewListQuery({required this.userId});

  final String userId;

  @override
  bool operator ==(Object other) {
    return other is ProfileReviewListQuery && other.userId == userId;
  }

  @override
  int get hashCode => userId.hashCode;
}

class ProfileReviewListState {
  const ProfileReviewListState({
    this.reviews = const [],
    this.sortOrder = ProfileReviewSortOrder.newest,
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  final List<ProfileReview> reviews;
  final ProfileReviewSortOrder sortOrder;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  ProfileReviewListState copyWith({
    List<ProfileReview>? reviews,
    ProfileReviewSortOrder? sortOrder,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return ProfileReviewListState(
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

class ProfileReviewListController extends Notifier<ProfileReviewListState> {
  ProfileReviewListController(this.query);

  final ProfileReviewListQuery query;

  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;
  int _requestGeneration = 0;

  bool get _canUseRef => !_disposed && ref.mounted;
  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  @override
  ProfileReviewListState build() {
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() => _disposed = true);
    }
    if (query.userId.isEmpty) {
      return const ProfileReviewListState();
    }
    if (!_bootstrapped) {
      _bootstrapped = true;
      Future<void>.microtask(_loadInitial);
    }
    return const ProfileReviewListState(isLoading: true);
  }

  Future<void> _loadInitial() async {
    if (!_canUseRef) return;
    final sortOrder = state.sortOrder;
    final requestGeneration = ++_requestGeneration;
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repo.getProfileReviews(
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
    state = ProfileReviewListState(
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

  Future<void> setSortOrder(ProfileReviewSortOrder sortOrder) async {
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
    final result = await _repo.getProfileReviews(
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

    final mergedById = LinkedHashMap<String, ProfileReview>.fromEntries(
      state.reviews.map((review) => MapEntry(review.id, review)),
    );
    for (final review in result.data!.reviews) {
      mergedById.putIfAbsent(review.id, () => review);
    }
    state = state.copyWith(
      reviews: mergedById.values.toList(growable: false),
      page: currentPage + 1,
      hasMore: result.data!.hasNext,
      isLoadingMore: false,
    );
  }
}

final profileReviewSummaryProvider = FutureProvider.autoDispose
    .family<ProfileReviewSummary, String>((ref, userId) async {
      if (userId.isEmpty) {
        return const ProfileReviewSummary(
          userId: '',
          averageRating: 0,
          totalRatings: 0,
          totalReviews: 0,
          completedGigsAsPro: 0,
          completedGigsAsClient: 0,
          cancellationCount: 0,
          fiveStarCount: 0,
          fourStarCount: 0,
          threeStarCount: 0,
          twoStarCount: 0,
          oneStarCount: 0,
        );
      }
      final repo = ref.read(profileRepositoryProvider);
      final result = await repo.getProfileReviewSummary(userId);
      if (!result.isSuccess || result.data == null) {
        throw StateError(result.error ?? 'Failed to load review summary');
      }
      return result.data!;
    });

final profileReviewStripProvider = FutureProvider.autoDispose
    .family<List<ProfileReview>, String>((ref, userId) async {
      if (userId.isEmpty) {
        return const [];
      }
      final repo = ref.read(profileRepositoryProvider);
      final result = await repo.getProfileReviews(
        userId: userId,
        page: 1,
        pageSize: 5,
        sortOrder: ProfileReviewSortOrder.newest,
      );
      if (!result.isSuccess || result.data == null) {
        throw StateError(result.error ?? 'Failed to load reviews');
      }
      return result.data!.reviews;
    });

final profileReviewListControllerProvider = NotifierProvider.autoDispose
    .family<
      ProfileReviewListController,
      ProfileReviewListState,
      ProfileReviewListQuery
    >(ProfileReviewListController.new);
