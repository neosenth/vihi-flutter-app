import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../feed/data/repositories/feed_repository.dart';

/// Page size for paginated user videos (grid + player load-more).
const int kUserVideosPageSize = 10;

/// State for paginated user videos list (profile Videos tab + full-screen player).
/// Uses [feedv1.FeedVideo] from GetCreatorFeed (engagement + owner visibility/status when viewer == creator).
class UserVideosListState {
  final List<feedv1.FeedVideo> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const UserVideosListState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  UserVideosListState copyWith({
    List<feedv1.FeedVideo>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return UserVideosListState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

/// Notifier for paginated user videos. [userId] is the profile user (current user
/// for own profile, or viewed user for viewer profile). Uses FeedService.GetCreatorFeed;
/// backend returns non-public (processing/draft) when viewer == creator.
class UserVideosListNotifier extends Notifier<UserVideosListState> {
  UserVideosListNotifier(this.userId);
  final String userId;

  @override
  UserVideosListState build() {
    if (userId.isEmpty) return const UserVideosListState();
    _loadInitial(userId);
    return const UserVideosListState(isLoading: true);
  }

  Future<void> _loadInitial(String creatorId) async {
    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getCreatorFeed(
      creatorId: creatorId,
      page: 1,
      pageSize: kUserVideosPageSize,
    );

    if (result.isSuccess && result.data != null) {
      final list = result.data!.videos;
      final pagination = result.data!.pagination;
      final hasNext =
          pagination?.hasNext ?? (list.length >= kUserVideosPageSize);
      state = UserVideosListState(
        videos: list,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
      );
    } else {
      state = UserVideosListState(
        isLoading: false,
        error: result.error ?? 'Failed to load videos',
      );
    }
  }

  /// Loads the first page. Called automatically in [build] when [userId] is set.
  Future<void> loadInitial() async {
    if (userId.isEmpty) {
      state = const UserVideosListState();
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    await _loadInitial(userId);
  }

  /// Appends the next page. Call when user scrolls near end (e.g. index >= length - 4).
  Future<void> loadMore() async {
    if (userId.isEmpty) return;
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, error: null);

    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getCreatorFeed(
      creatorId: userId,
      page: state.page,
      pageSize: kUserVideosPageSize,
    );

    if (result.isSuccess && result.data != null) {
      final newVideos = result.data!.videos;
      final pagination = result.data!.pagination;
      final hasNext =
          pagination?.hasNext ?? (newVideos.length >= kUserVideosPageSize);
      state = state.copyWith(
        videos: [...state.videos, ...newVideos],
        page: state.page + 1,
        hasMore: hasNext,
        isLoadingMore: false,
      );
    } else {
      state = state.copyWith(
        isLoadingMore: false,
        error: result.error ?? 'Failed to load more',
      );
    }
  }
}

/// Family provider: pass [userId] (current user for own profile, or viewed user id).
/// State is loaded automatically on first watch.
final userVideosListProvider = NotifierProvider.autoDispose
    .family<UserVideosListNotifier, UserVideosListState, String>(
      UserVideosListNotifier.new,
    );
