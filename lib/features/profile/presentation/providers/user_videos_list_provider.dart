import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import '../../../video_player/core/platform_video_snapshot_cache.dart';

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
  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;
  StreamSubscription<void>? _connectivityRestoredSub;

  bool get _canUseRef => !_disposed && ref.mounted;

  @override
  UserVideosListState build() {
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() {
        _disposed = true;
        _connectivityRestoredSub?.cancel();
      });
    }
    _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = ref
        .read(networkRecoveryServiceProvider)
        .onConnectivityRestored
        .listen((_) {
      if (_canUseRef && state.error != null) {
        loadInitial();
      }
    });
    if (userId.isEmpty) return const UserVideosListState();
    if (!_bootstrapped) {
      _bootstrapped = true;
      _bootstrap();
    }
    return const UserVideosListState(isLoading: true);
  }

  Future<void> _bootstrap() async {
    final snapshotCache = ref.read(platformVideoSnapshotCacheProvider);
    final cached = await snapshotCache.getProfileVideos(userId);
    if (!_canUseRef) return;
    final hydrated = cached.isNotEmpty;
    if (hydrated) {
      state = state.copyWith(
        videos: cached,
        page: 2,
        hasMore: true,
        isLoading: false,
        error: null,
      );
    }
    if (!_canUseRef) return;
    await _loadInitialInternal(userId);
  }

  Future<void> _loadInitialInternal(String creatorId) async {
    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getCreatorFeed(
      creatorId: creatorId,
      page: 1,
      pageSize: kUserVideosPageSize,
    );
    if (!_canUseRef) return;

    if (result.isSuccess && result.data != null) {
      final list = result.data!.videos;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      state = UserVideosListState(
        videos: list,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
      );
      if (!_canUseRef) return;
      final snapshotCache = ref.read(platformVideoSnapshotCacheProvider);
      await snapshotCache.putProfileVideos(userId, list);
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
      if (_canUseRef) {
        state = const UserVideosListState();
      }
      return;
    }
    if (!_canUseRef) return;
    state = state.copyWith(isLoading: state.videos.isEmpty, error: null);
    await _loadInitialInternal(userId);
  }

  /// Appends the next page. Call when user scrolls near end (e.g. index >= length - 4).
  Future<void> loadMore() async {
    if (!_canUseRef) return;
    if (userId.isEmpty) return;
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, error: null);

    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getCreatorFeed(
      creatorId: userId,
      page: state.page,
      pageSize: kUserVideosPageSize,
    );
    if (!_canUseRef) return;

    if (result.isSuccess && result.data != null) {
      final newVideos = result.data!.videos;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      final merged = _appendWithDedupe(state.videos, newVideos);
      state = state.copyWith(
        videos: merged,
        page: state.page + 1,
        hasMore: hasNext,
        isLoadingMore: false,
      );
      if (!_canUseRef) return;
      final snapshotCache = ref.read(platformVideoSnapshotCacheProvider);
      await snapshotCache.putProfileVideos(userId, merged);
    } else {
      state = state.copyWith(
        isLoadingMore: false,
        error: result.error ?? 'Failed to load more',
      );
    }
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

/// Family provider: pass [userId] (current user for own profile, or viewed user id).
/// State is loaded automatically on first watch.
final userVideosListProvider = NotifierProvider.autoDispose
    .family<UserVideosListNotifier, UserVideosListState, String>(
      UserVideosListNotifier.new,
    );
