import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../feed/data/repositories/feed_repository.dart';

/// Page size for paginated job done feed.
const int kJobDoneFeedPageSize = 10;

/// State for paginated job done videos (Jobs Done tab).
class UserJobDoneVideosListState {
  final List<feedv1.FeedVideo> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const UserJobDoneVideosListState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  UserJobDoneVideosListState copyWith({
    List<feedv1.FeedVideo>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return UserJobDoneVideosListState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

/// Notifier for paginated job done feed. [userId] = whose completed jobs to show.
class UserJobDoneVideosListNotifier extends Notifier<UserJobDoneVideosListState> {
  UserJobDoneVideosListNotifier(this.userId);
  final String userId;
  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;
  StreamSubscription<void>? _connectivityRestoredSub;

  bool get _canUseRef => !_disposed && ref.mounted;

  @override
  UserJobDoneVideosListState build() {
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
    if (userId.isEmpty) return const UserJobDoneVideosListState();
    if (!_bootstrapped) {
      _bootstrapped = true;
      _bootstrap();
    }
    return const UserJobDoneVideosListState(isLoading: true);
  }

  Future<void> _bootstrap() async {
    await _loadInitialInternal();
  }

  Future<void> _loadInitialInternal() async {
    final repository = ref.read(feedRepositoryProvider);
    final result = await repository.getJobDoneFeed(
      userId: userId,
      page: 1,
      pageSize: kJobDoneFeedPageSize,
    );
    if (!_canUseRef) return;

    if (result.isSuccess && result.data != null) {
      final list = result.data!.videos;
      final pagination = result.data!.pagination;
      final hasNext = pagination.hasNext;
      state = UserJobDoneVideosListState(
        videos: list,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
      );
    } else {
      state = UserJobDoneVideosListState(
        isLoading: false,
        error: result.error ?? 'Failed to load jobs done',
      );
    }
  }

  Future<void> loadInitial() async {
    if (userId.isEmpty) {
      if (_canUseRef) state = const UserJobDoneVideosListState();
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
    final result = await repository.getJobDoneFeed(
      userId: userId,
      page: state.page,
      pageSize: kJobDoneFeedPageSize,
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

/// Family provider: pass [userId] (own or viewed user).
final userJobDoneVideosListProvider =
    NotifierProvider.autoDispose.family<UserJobDoneVideosListNotifier, UserJobDoneVideosListState, String>(
  UserJobDoneVideosListNotifier.new,
);
