import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

import '../../../../shared/providers/auth_state_provider.dart';
import '../../../create_post/data/repositories/video_repository.dart';

/// Page size for paginated user videos (grid + player load-more).
const int kUserVideosPageSize = 10;

/// State for paginated user videos list (profile Videos tab + full-screen player).
class UserVideosListState {
  final List<videov1.Video> videos;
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
    List<videov1.Video>? videos,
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
/// for own profile, or viewed user for viewer profile). Use [loadMore] when
/// user scrolls near the end in the full-screen player.
class UserVideosListNotifier extends Notifier<UserVideosListState> {
  UserVideosListNotifier(this.userId);
  final String userId;

  @override
  UserVideosListState build() {
    if (userId.isEmpty) return const UserVideosListState();
    _loadInitial(userId);
    return const UserVideosListState(isLoading: true);
  }

  Future<void> _loadInitial(String userId) async {
    final repository = ref.read(videoRepositoryProvider);
    final isOwner = ref.read(authStateProvider).value?.user?.id == userId;
    final visibility = isOwner
        ? videov1.VideoVisibility.VIDEO_VISIBILITY_UNSPECIFIED
        : videov1.VideoVisibility.VIDEO_VISIBILITY_PUBLIC;

    final result = await repository.getUserVideos(
      userId: userId,
      page: 1,
      pageSize: kUserVideosPageSize,
      visibility: visibility,
    );

    if (result.isSuccess && result.data != null) {
      final list = result.data!.videos;
      state = UserVideosListState(
        videos: list,
        page: 2,
        hasMore: list.length >= kUserVideosPageSize,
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

    final repository = ref.read(videoRepositoryProvider);
    final isOwner = ref.read(authStateProvider).value?.user?.id == userId;
    final visibility = isOwner
        ? videov1.VideoVisibility.VIDEO_VISIBILITY_UNSPECIFIED
        : videov1.VideoVisibility.VIDEO_VISIBILITY_PUBLIC;

    final result = await repository.getUserVideos(
      userId: userId,
      page: state.page,
      pageSize: kUserVideosPageSize,
      visibility: visibility,
    );

    if (result.isSuccess && result.data != null) {
      final newVideos = result.data!.videos;
      final combined = [...state.videos, ...newVideos];
      state = state.copyWith(
        videos: combined,
        page: state.page + 1,
        hasMore: newVideos.length >= kUserVideosPageSize,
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
final userVideosListProvider =
    NotifierProvider.autoDispose.family<UserVideosListNotifier,
        UserVideosListState, String>(UserVideosListNotifier.new);
