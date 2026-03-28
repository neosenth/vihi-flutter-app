import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import 'feed_content_identity.dart';

/// Page size for paginated gig done feed.
const int kGigDoneFeedPageSize = 10;

/// State for paginated gig done videos (Gigs Done tab).
class UserGigDoneVideosListState {
  final List<feedv1.FeedItem> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const UserGigDoneVideosListState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  UserGigDoneVideosListState copyWith({
    List<feedv1.FeedItem>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return UserGigDoneVideosListState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

/// Notifier for paginated gig done feed. [userId] = whose completed gigs to show.
class UserGigDoneVideosListNotifier
    extends Notifier<UserGigDoneVideosListState> {
  UserGigDoneVideosListNotifier(this.userId);
  final String userId;
  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;
  StreamSubscription<void>? _connectivityRestoredSub;

  bool get _canUseRef => !_disposed && ref.mounted;

  @override
  UserGigDoneVideosListState build() {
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
    if (userId.isEmpty) return const UserGigDoneVideosListState();
    if (!_bootstrapped) {
      _bootstrapped = true;
      _bootstrap();
    }
    return const UserGigDoneVideosListState(isLoading: true);
  }

  Future<void> _bootstrap() async {
    await _loadInitialInternal();
  }

  Future<void> _loadInitialInternal() async {
    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getGigDoneFeed(
      userId: userId,
      page: 1,
      pageSize: kGigDoneFeedPageSize,
    );
    if (!_canUseRef) return;

    if (result.isSuccess && result.data != null) {
      final list = result.data!.items;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      state = UserGigDoneVideosListState(
        videos: list,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
      );
    } else {
      state = UserGigDoneVideosListState(
        isLoading: false,
        error: result.error ?? 'Failed to load gigs done',
      );
    }
  }

  Future<void> loadInitial() async {
    if (userId.isEmpty) {
      if (_canUseRef) state = const UserGigDoneVideosListState();
      return;
    }
    if (!_canUseRef) return;
    state = state.copyWith(isLoading: state.videos.isEmpty, error: null);
    await _loadInitialInternal();
  }

  Future<void> loadMore() async {
    if (!_canUseRef) return;
    if (userId.isEmpty) return;
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, error: null);

    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getGigDoneFeed(
      userId: userId,
      page: state.page,
      pageSize: kGigDoneFeedPageSize,
    );
    if (!_canUseRef) return;

    if (result.isSuccess && result.data != null) {
      final newVideos = result.data!.items;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      final merged = _appendWithDedupe(state.videos, newVideos);
      state = state.copyWith(
        videos: merged,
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

/// Family provider: pass [userId] (own or viewed user).
final userGigDoneVideosListProvider = NotifierProvider.autoDispose
    .family<UserGigDoneVideosListNotifier, UserGigDoneVideosListState, String>(
      UserGigDoneVideosListNotifier.new,
    );
