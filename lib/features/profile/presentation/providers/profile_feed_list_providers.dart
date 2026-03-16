import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../data/repositories/profile_repository.dart';

/// Page size for profile tab feeds (Jobs Posted, Jobs Done, Saved).
const int kProfileFeedPageSize = 10;

/// Result of loading one page of a profile feed.
class ProfileFeedPageResult {
  const ProfileFeedPageResult({required this.videos, required this.hasNext});
  final List<feedv1.FeedVideo> videos;
  final bool hasNext;
}

/// State for a profile feed list (job posted, job done, or bookmark). Uses [feedv1.FeedVideo].
class ProfileFeedListState {
  final List<feedv1.FeedVideo> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const ProfileFeedListState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  ProfileFeedListState copyWith({
    List<feedv1.FeedVideo>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return ProfileFeedListState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

/// Base notifier for a profile feed (calls [loadPage] to fetch). [userId] = profile user (own or viewed).
abstract class ProfileFeedListNotifier extends Notifier<ProfileFeedListState> {
  ProfileFeedListNotifier(this.userId);
  final String userId;
  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;

  bool get _canUseRef => !_disposed && ref.mounted;

  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  /// Fetch one page; returns list of videos and hasNext.
  Future<ProfileFeedPageResult> loadPage(
    String userId,
    int page,
    int pageSize,
  );

  @override
  ProfileFeedListState build() {
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() => _disposed = true);
    }
    if (userId.isEmpty) return const ProfileFeedListState();
    if (!_bootstrapped) {
      _bootstrapped = true;
      _loadInitial();
    }
    return const ProfileFeedListState(isLoading: true);
  }

  Future<void> _loadInitial() async {
    if (!_canUseRef) return;
    state = state.copyWith(isLoading: state.videos.isEmpty, error: null);
    final pageResult = await loadPage(userId, 1, kProfileFeedPageSize);
    if (!_canUseRef) return;
    state = ProfileFeedListState(
      videos: pageResult.videos,
      page: 2,
      hasMore: pageResult.hasNext,
      isLoading: false,
    );
  }

  Future<void> loadInitial() async {
    if (userId.isEmpty) {
      if (_canUseRef) state = const ProfileFeedListState();
      return;
    }
    if (!_canUseRef) return;
    state = state.copyWith(isLoading: state.videos.isEmpty, error: null);
    final pageResult = await loadPage(userId, 1, kProfileFeedPageSize);
    if (!_canUseRef) return;
    state = ProfileFeedListState(
      videos: pageResult.videos,
      page: 2,
      hasMore: pageResult.hasNext,
      isLoading: false,
    );
  }

  Future<void> loadMore() async {
    if (!_canUseRef || userId.isEmpty) return;
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true, error: null);
    final pageResult = await loadPage(userId, state.page, kProfileFeedPageSize);
    if (!_canUseRef) return;
    final merged = _appendWithDedupe(state.videos, pageResult.videos);
    state = state.copyWith(
      videos: merged,
      page: state.page + 1,
      hasMore: pageResult.hasNext,
      isLoadingMore: false,
    );
  }

  static List<feedv1.FeedVideo> _appendWithDedupe(
    List<feedv1.FeedVideo> existing,
    List<feedv1.FeedVideo> incoming,
  ) {
    if (existing.isEmpty) return incoming;
    final seen = <String>{};
    final out = <feedv1.FeedVideo>[];
    for (final v in existing) {
      if (v.videoId.isEmpty || !seen.add(v.videoId)) continue;
      out.add(v);
    }
    for (final v in incoming) {
      if (v.videoId.isEmpty || !seen.add(v.videoId)) continue;
      out.add(v);
    }
    return out;
  }
}

/// Jobs Posted feed (profile tab). [userId] = current user for own profile, or viewed user for viewer.
class JobPostedFeedListNotifier extends ProfileFeedListNotifier {
  JobPostedFeedListNotifier(super.userId);

  @override
  Future<ProfileFeedPageResult> loadPage(
    String userId,
    int page,
    int pageSize,
  ) async {
    final result = await _repo.getJobPostedFeed(
      userId: userId,
      page: page,
      pageSize: pageSize,
    );
    if (!result.isSuccess || result.data == null) {
      if (_canUseRef) {
        state = state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          error: result.error ?? 'Failed to load',
        );
      }
      return const ProfileFeedPageResult(videos: [], hasNext: false);
    }
    final res = result.data!;
    final list =
        (res.videos as Iterable).map((e) => e as feedv1.FeedVideo).toList();
    return ProfileFeedPageResult(
      videos: list,
      hasNext: res.pagination.hasNext,
    );
  }
}

/// Jobs Done feed (profile tab). [userId] = current user for own profile, or viewed user for viewer.
class JobDoneFeedListNotifier extends ProfileFeedListNotifier {
  JobDoneFeedListNotifier(super.userId);

  @override
  Future<ProfileFeedPageResult> loadPage(
    String userId,
    int page,
    int pageSize,
  ) async {
    final result = await _repo.getJobDoneFeed(
      userId: userId,
      page: page,
      pageSize: pageSize,
    );
    if (!result.isSuccess || result.data == null) {
      if (_canUseRef) {
        state = state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          error: result.error ?? 'Failed to load',
        );
      }
      return const ProfileFeedPageResult(videos: [], hasNext: false);
    }
    final res = result.data!;
    final list =
        (res.videos as Iterable).map((e) => e as feedv1.FeedVideo).toList();
    return ProfileFeedPageResult(
      videos: list,
      hasNext: res.pagination.hasNext,
    );
  }
}

/// Bookmark/Saved feed (profile Saved tab). Only shown on own profile; [userId] for consistency.
class BookmarkFeedListNotifier extends ProfileFeedListNotifier {
  BookmarkFeedListNotifier(super.userId);

  @override
  Future<ProfileFeedPageResult> loadPage(
    String userId,
    int page,
    int pageSize,
  ) async {
    final result = await _repo.getBookmarkFeed(
      userId: userId,
      page: page,
      pageSize: pageSize,
    );
    if (!result.isSuccess || result.data == null) {
      if (_canUseRef) {
        state = state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          error: result.error ?? 'Failed to load',
        );
      }
      return const ProfileFeedPageResult(videos: [], hasNext: false);
    }
    final res = result.data!;
    final list =
        (res.videos as Iterable).map((e) => e as feedv1.FeedVideo).toList();
    return ProfileFeedPageResult(
      videos: list,
      hasNext: res.pagination.hasNext,
    );
  }
}

final jobPostedFeedListProvider = NotifierProvider.autoDispose
    .family<JobPostedFeedListNotifier, ProfileFeedListState, String>(
  JobPostedFeedListNotifier.new,
);

final jobDoneFeedListProvider = NotifierProvider.autoDispose
    .family<JobDoneFeedListNotifier, ProfileFeedListState, String>(
  JobDoneFeedListNotifier.new,
);

final bookmarkFeedListProvider = NotifierProvider.autoDispose
    .family<BookmarkFeedListNotifier, ProfileFeedListState, String>(
  BookmarkFeedListNotifier.new,
);
