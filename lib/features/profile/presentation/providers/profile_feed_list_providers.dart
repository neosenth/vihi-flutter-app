import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../data/repositories/profile_repository.dart';
import 'feed_content_identity.dart';

/// Page size for profile tab feeds (Gigs Posted, Gigs Done, Saved).
const int kProfileFeedPageSize = 10;

/// Result of loading one page of a profile feed.
class ProfileFeedPageResult {
  const ProfileFeedPageResult({required this.videos, required this.hasNext});
  final List<feedv1.FeedItem> videos;
  final bool hasNext;
}

/// State for a profile feed list (gig posted, gig done, or bookmark). Uses [feedv1.FeedItem].
class ProfileFeedListState {
  final List<feedv1.FeedItem> videos;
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
    List<feedv1.FeedItem>? videos,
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
  Future<ProfileFeedPageResult> loadPage(String userId, int page, int pageSize);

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

  static List<feedv1.FeedItem> _appendWithDedupe(
    List<feedv1.FeedItem> existing,
    List<feedv1.FeedItem> incoming,
  ) {
    if (existing.isEmpty) return incoming;
    final seen = <String>{};
    final out = <feedv1.FeedItem>[];
    for (final v in existing) {
      final identity = feedVideoIdentity(v);
      if (identity.isEmpty || !seen.add(identity)) continue;
      out.add(v);
    }
    for (final v in incoming) {
      final identity = feedVideoIdentity(v);
      if (identity.isEmpty || !seen.add(identity)) continue;
      out.add(v);
    }
    return out;
  }
}

/// Gigs Posted feed (profile tab). [userId] = current user for own profile, or viewed user for viewer.
class GigPostedFeedListNotifier extends ProfileFeedListNotifier {
  GigPostedFeedListNotifier(super.userId);

  @override
  Future<ProfileFeedPageResult> loadPage(
    String userId,
    int page,
    int pageSize,
  ) async {
    final result = await _repo.getGigPostedFeed(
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
    final list = (res.items as Iterable)
        .map((e) => e as feedv1.FeedItem)
        .toList();
    return ProfileFeedPageResult(videos: list, hasNext: res.pagination.hasNext);
  }
}

/// Gigs Done feed (profile tab). [userId] = current user for own profile, or viewed user for viewer.
class GigDoneFeedListNotifier extends ProfileFeedListNotifier {
  GigDoneFeedListNotifier(super.userId);

  @override
  Future<ProfileFeedPageResult> loadPage(
    String userId,
    int page,
    int pageSize,
  ) async {
    final result = await _repo.getGigDoneFeed(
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
    final list = (res.items as Iterable)
        .map((e) => e as feedv1.FeedItem)
        .toList();
    return ProfileFeedPageResult(videos: list, hasNext: res.pagination.hasNext);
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
    final list = (res.items as Iterable)
        .map((e) => e as feedv1.FeedItem)
        .toList();
    return ProfileFeedPageResult(videos: list, hasNext: res.pagination.hasNext);
  }
}

final gigPostedFeedListProvider = NotifierProvider.autoDispose
    .family<GigPostedFeedListNotifier, ProfileFeedListState, String>(
      GigPostedFeedListNotifier.new,
    );

final gigDoneFeedListProvider = NotifierProvider.autoDispose
    .family<GigDoneFeedListNotifier, ProfileFeedListState, String>(
      GigDoneFeedListNotifier.new,
    );

final bookmarkFeedListProvider = NotifierProvider.autoDispose
    .family<BookmarkFeedListNotifier, ProfileFeedListState, String>(
      BookmarkFeedListNotifier.new,
    );
