import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import 'feed_content_identity.dart';

/// Page size for paginated gig posted feed.
const int kGigPostedFeedPageSize = 10;

/// State for paginated gig posted videos (Gigs Posted tab).
class UserGigPostedVideosListState {
  final List<feedv1.FeedItem> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const UserGigPostedVideosListState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  UserGigPostedVideosListState copyWith({
    List<feedv1.FeedItem>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return UserGigPostedVideosListState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

/// Notifier for paginated gig posted feed. [creatorId] = whose gigs to show.
class UserGigPostedVideosListNotifier
    extends Notifier<UserGigPostedVideosListState> {
  UserGigPostedVideosListNotifier(this.creatorId);
  final String creatorId;
  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;
  StreamSubscription<void>? _connectivityRestoredSub;

  bool get _canUseRef => !_disposed && ref.mounted;

  @override
  UserGigPostedVideosListState build() {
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
    if (creatorId.isEmpty) return const UserGigPostedVideosListState();
    if (!_bootstrapped) {
      _bootstrapped = true;
      _bootstrap();
    }
    return const UserGigPostedVideosListState(isLoading: true);
  }

  Future<void> _bootstrap() async {
    await _loadInitialInternal();
  }

  Future<void> _loadInitialInternal() async {
    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getGigPostedFeed(
      creatorId: creatorId,
      page: 1,
      pageSize: kGigPostedFeedPageSize,
    );
    if (!_canUseRef) return;

    if (result.isSuccess && result.data != null) {
      final list = result.data!.items;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      state = UserGigPostedVideosListState(
        videos: list,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
      );
    } else {
      state = UserGigPostedVideosListState(
        isLoading: false,
        error: result.error ?? 'Failed to load gigs posted',
      );
    }
  }

  Future<void> loadInitial() async {
    if (creatorId.isEmpty) {
      if (_canUseRef) state = const UserGigPostedVideosListState();
      return;
    }
    if (!_canUseRef) return;
    state = state.copyWith(isLoading: state.videos.isEmpty, error: null);
    await _loadInitialInternal();
  }

  Future<void> loadMore() async {
    if (!_canUseRef) return;
    if (creatorId.isEmpty) return;
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, error: null);

    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getGigPostedFeed(
      creatorId: creatorId,
      page: state.page,
      pageSize: kGigPostedFeedPageSize,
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

/// Family provider: pass [creatorId] (own or viewed user).
final userGigPostedVideosListProvider = NotifierProvider.autoDispose
    .family<
      UserGigPostedVideosListNotifier,
      UserGigPostedVideosListState,
      String
    >(UserGigPostedVideosListNotifier.new);
