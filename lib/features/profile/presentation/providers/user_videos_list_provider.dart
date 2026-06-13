import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import '../../../video_player/core/platform_video_snapshot_cache.dart';
import 'feed_content_identity.dart';

/// Page size for paginated user videos (grid + player load-more).
const int kUserVideosPageSize = 10;

/// State for paginated user videos list (profile Videos tab + full-screen player).
/// Uses [feedv1.FeedItem] from GetCreatorFeed (engagement + owner visibility/status when viewer == creator).
class UserVideosListState {
  final List<feedv1.FeedItem> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final int? totalItems;
  final String? error;

  const UserVideosListState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.totalItems,
    this.error,
  });

  int get bestKnownTotalItems => totalItems ?? videos.length;

  UserVideosListState copyWith({
    List<feedv1.FeedItem>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    int? totalItems,
    String? error,
  }) {
    return UserVideosListState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      totalItems: totalItems ?? this.totalItems,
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
  int _generation = 0;
  String _sessionSignature = '';
  StreamSubscription<void>? _connectivityRestoredSub;

  /// Last state we emitted. [build] returns this (instead of a fresh loading
  /// state) so a benign rebuild — e.g. [authStateProvider] re-emitting while
  /// viewing your OWN profile — does not wipe already-loaded videos back to the
  /// skeleton. It is only reset to loading when the session signature actually
  /// changes (which also re-schedules [_bootstrap]).
  UserVideosListState _retained = const UserVideosListState(isLoading: true);

  bool get _canUseRef => !_disposed && ref.mounted;

  /// Updates both the retained snapshot and the live Riverpod state.
  void _emit(UserVideosListState next) {
    _retained = next;
    if (_canUseRef) {
      state = next;
    }
  }

  String get _viewerId {
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  @override
  UserVideosListState build() {
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() {
        _disposed = true;
        _connectivityRestoredSub?.cancel();
      });
    }
    final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
    final isSessionTeardownInProgress = ref.watch(
      sessionTeardownInProgressProvider,
    );
    final authState = ref.watch(authStateProvider).value;
    final currentViewerId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    final sessionSignature =
        '$sessionEpoch|$currentViewerId|$userId|${isSessionTeardownInProgress ? 1 : 0}';
    if (_sessionSignature != sessionSignature) {
      _sessionSignature = sessionSignature;
      _generation++;
      _bootstrapped = false;
      _connectivityRestoredSub?.cancel();
      _connectivityRestoredSub = null;
      // New session/viewer/profile: re-show the skeleton and re-bootstrap (SWR).
      _retained = const UserVideosListState(isLoading: true);
    }
    if (userId.isEmpty ||
        isSessionTeardownInProgress ||
        currentViewerId.isEmpty) {
      _retained = const UserVideosListState();
      return _retained;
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
    if (!_bootstrapped) {
      _bootstrapped = true;
      unawaited(_bootstrap(generation: _generation, viewerId: currentViewerId));
    }
    // Return the retained snapshot so rebuilds triggered by watched providers
    // (e.g. authStateProvider re-emitting) don't reset loaded videos to loading.
    return _retained;
  }

  bool _isSessionCurrent({required int generation, required String viewerId}) {
    if (!_canUseRef) return false;
    if (generation != _generation) return false;
    if (viewerId.isEmpty) return false;
    if (ref.read(sessionTeardownInProgressProvider)) return false;
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) return false;
    return (authState?.user?.id.trim() ?? '') == viewerId;
  }

  Future<void> _bootstrap({
    required int generation,
    required String viewerId,
  }) async {
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final snapshotCache = ref.read(platformVideoSnapshotCacheProvider);
    final cached = await snapshotCache.getProfileVideos(
      viewerId: viewerId,
      userId: userId,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final hydrated = cached.isNotEmpty;
    if (hydrated) {
      _emit(
        _retained.copyWith(
          videos: cached,
          page: 2,
          hasMore: true,
          isLoading: false,
          error: null,
        ),
      );
    }
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    await _loadInitialInternal(
      userId,
      generation: generation,
      viewerId: viewerId,
    );
  }

  Future<void> _loadInitialInternal(
    String creatorId, {
    required int generation,
    required String viewerId,
  }) async {
    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getCreatorFeed(
      creatorId: creatorId,
      page: 1,
      pageSize: kUserVideosPageSize,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    if (result.isSuccess && result.data != null) {
      final list = result.data!.items;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      _emit(
        UserVideosListState(
          videos: list,
          page: 2,
          hasMore: hasNext,
          isLoading: false,
          totalItems: pagination.totalItems.toInt(),
        ),
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      final snapshotCache = ref.read(platformVideoSnapshotCacheProvider);
      await snapshotCache.putProfileVideos(
        viewerId: viewerId,
        userId: userId,
        videos: list,
      );
    } else {
      // SWR: only surface the error when we have nothing cached to show.
      _emit(
        _retained.videos.isEmpty
            ? UserVideosListState(
                isLoading: false,
                error: result.error ?? 'Failed to load videos',
              )
            : _retained.copyWith(isLoading: false),
      );
    }
  }

  /// Loads the first page. Called automatically in [build] when [userId] is set.
  Future<void> loadInitial() async {
    if (userId.isEmpty) {
      _emit(const UserVideosListState());
      return;
    }
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    _emit(_retained.copyWith(isLoading: _retained.videos.isEmpty, error: null));
    await _loadInitialInternal(
      userId,
      generation: generation,
      viewerId: viewerId,
    );
  }

  /// Appends the next page. Call when user scrolls near end (e.g. index >= length - 4).
  Future<void> loadMore() async {
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (userId.isEmpty || _retained.isLoadingMore || !_retained.hasMore) {
      return;
    }

    _emit(_retained.copyWith(isLoadingMore: true, error: null));

    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getCreatorFeed(
      creatorId: userId,
      page: _retained.page,
      pageSize: kUserVideosPageSize,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    if (result.isSuccess && result.data != null) {
      final newVideos = result.data!.items;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      final merged = _appendWithDedupe(_retained.videos, newVideos);
      _emit(
        _retained.copyWith(
          videos: merged,
          page: _retained.page + 1,
          hasMore: hasNext,
          isLoadingMore: false,
          totalItems: pagination.totalItems.toInt(),
        ),
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      final snapshotCache = ref.read(platformVideoSnapshotCacheProvider);
      await snapshotCache.putProfileVideos(
        viewerId: viewerId,
        userId: userId,
        videos: merged,
      );
    } else {
      _emit(
        _retained.copyWith(
          isLoadingMore: false,
          error: result.error ?? 'Failed to load more',
        ),
      );
    }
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

/// Family provider: pass [userId] (current user for own profile, or viewed user id).
/// State is loaded automatically on first watch.
final userVideosListProvider = NotifierProvider.autoDispose
    .family<UserVideosListNotifier, UserVideosListState, String>(
      UserVideosListNotifier.new,
    );
