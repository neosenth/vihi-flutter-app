import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../feed/data/repositories/feed_repository.dart';

/// Page size for paginated job posted feed.
const int kJobPostedFeedPageSize = 10;

/// State for paginated job posted videos (Jobs Posted tab).
class UserJobPostedVideosListState {
  final List<feedv1.FeedVideo> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const UserJobPostedVideosListState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  UserJobPostedVideosListState copyWith({
    List<feedv1.FeedVideo>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return UserJobPostedVideosListState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

/// Notifier for paginated job posted feed. [creatorId] = whose jobs to show.
class UserJobPostedVideosListNotifier extends Notifier<UserJobPostedVideosListState> {
  UserJobPostedVideosListNotifier(this.creatorId);
  final String creatorId;
  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;
  StreamSubscription<void>? _connectivityRestoredSub;

  bool get _canUseRef => !_disposed && ref.mounted;

  @override
  UserJobPostedVideosListState build() {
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
    if (creatorId.isEmpty) return const UserJobPostedVideosListState();
    if (!_bootstrapped) {
      _bootstrapped = true;
      _bootstrap();
    }
    return const UserJobPostedVideosListState(isLoading: true);
  }

  Future<void> _bootstrap() async {
    await _loadInitialInternal();
  }

  Future<void> _loadInitialInternal() async {
    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getJobPostedFeed(
      creatorId: creatorId,
      page: 1,
      pageSize: kJobPostedFeedPageSize,
    );
    if (!_canUseRef) return;

    if (result.isSuccess && result.data != null) {
      final list = result.data!.videos;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      state = UserJobPostedVideosListState(
        videos: list,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
      );
    } else {
      state = UserJobPostedVideosListState(
        isLoading: false,
        error: result.error ?? 'Failed to load jobs posted',
      );
    }
  }

  Future<void> loadInitial() async {
    if (creatorId.isEmpty) {
      if (_canUseRef) state = const UserJobPostedVideosListState();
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
    final result = await repository.getJobPostedFeed(
      creatorId: creatorId,
      page: state.page,
      pageSize: kJobPostedFeedPageSize,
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

/// Family provider: pass [creatorId] (own or viewed user).
final userJobPostedVideosListProvider =
    NotifierProvider.autoDispose.family<UserJobPostedVideosListNotifier, UserJobPostedVideosListState, String>(
  UserJobPostedVideosListNotifier.new,
);
