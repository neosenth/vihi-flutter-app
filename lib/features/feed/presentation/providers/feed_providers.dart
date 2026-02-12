import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../data/feed_playback_cache.dart';
import '../../data/feed_playback_resolver.dart';
import '../../data/repositories/feed_repository.dart';
import '../../domain/feed_video.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../chat/presentation/providers/inbox_state_notifier.dart';

enum FeedMode { forYou, following }

class FeedModeNotifier extends Notifier<FeedMode> {
  @override
  FeedMode build() => FeedMode.forYou;

  void setMode(FeedMode value) {
    state = value;
  }
}

final feedModeProvider = NotifierProvider<FeedModeNotifier, FeedMode>(
  FeedModeNotifier.new,
);

final feedPlaybackCacheProvider = Provider<FeedPlaybackCache>((ref) {
  return FeedPlaybackCache(ttl: const Duration(hours: 24), maxEntries: 300);
});

final feedPlaybackResolverProvider = Provider<FeedPlaybackResolver>((ref) {
  final repo = ref.watch(videoRepositoryProvider);
  final cache = ref.watch(feedPlaybackCacheProvider);
  return FeedPlaybackResolver(repo, cache);
});

/// State for the main feed (For You / Following).
class FeedFeedState {
  final List<FeedVideo> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const FeedFeedState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  FeedFeedState copyWith({
    List<FeedVideo>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return FeedFeedState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

/// Notifier for the main feed. Fetches from FeedRepository (GetForYouFeed / GetFollowingFeed)
/// and resolves playback URLs via VideoRepository.getPlaybackURLs.
class FeedFeedNotifier extends Notifier<FeedFeedState> {
  FeedFeedNotifier(this.mode);
  final FeedMode mode;

  @override
  FeedFeedState build() {
    if (kDebugMode) {
      debugPrint('[Feed] FeedFeedNotifier.build() mode=${mode.name}');
    }
    _loadInitial();
    return const FeedFeedState(isLoading: true);
  }

  static const int _pageSize = 20;

  FeedRepository get _feedRepo => ref.read(feedRepositoryProvider);
  FeedPlaybackResolver get _resolver => ref.read(feedPlaybackResolverProvider);

  /// Reload feed from page 1 (e.g. retry after error or pull-to-refresh).
  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, error: null);
    await _loadInitial();
  }

  Future<void> _loadInitial() async {
    if (kDebugMode) {
      debugPrint('[Feed] _loadInitial started (mode=${mode.name})');
    }
    state = state.copyWith(isLoading: true, error: null);

    try {
      List<feedv1.FeedVideo> protos;
      bool hasNext;
      if (mode == FeedMode.forYou) {
        if (kDebugMode) debugPrint('[Feed] Calling getForYouFeed...');
        final result = await _feedRepo.getForYouFeed(
          page: 1,
          pageSize: _pageSize,
        );
        if (!result.isSuccess || result.data == null) {
          if (kDebugMode) {
            debugPrint(
              '[Feed] GetForYouFeed failed: ${result.error ?? "unknown"}',
            );
          }
          state = state.copyWith(
            isLoading: false,
            error: result.error ?? 'Failed to load feed',
          );
          return;
        }
        final response = result.data!;
        protos = response.videos;
        hasNext = response.pagination.hasNext || (protos.length >= _pageSize);
        if (kDebugMode) {
          debugPrint('[Feed] GetForYouFeed success: ${protos.length} videos');
        }
      } else {
        if (kDebugMode) debugPrint('[Feed] Calling getFollowingFeed...');
        final result = await _feedRepo.getFollowingFeed(
          page: 1,
          pageSize: _pageSize,
        );
        if (!result.isSuccess || result.data == null) {
          if (kDebugMode) {
            debugPrint(
              '[Feed] GetFollowingFeed failed: ${result.error ?? "unknown"}',
            );
          }
          state = state.copyWith(
            isLoading: false,
            error: result.error ?? 'Failed to load feed',
          );
          return;
        }
        final response = result.data!;
        protos = response.videos;
        hasNext = response.pagination.hasNext || (protos.length >= _pageSize);
        if (kDebugMode) {
          debugPrint(
            '[Feed] GetFollowingFeed success: ${protos.length} videos',
          );
        }
      }

      final baseVideos = protos.map(_feedProtoToDomain).toList();
      state = state.copyWith(
        videos: baseVideos,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
      );

      if (baseVideos.isEmpty) return;

      final ids = baseVideos.map((v) => v.id).toList();
      await for (final resolvedList
          in _resolver.resolve(ids).handleError((_) => <FeedVideo>[])) {
        if (state.videos.length != resolvedList.length) continue;
        final merged = <FeedVideo>[];
        for (var i = 0; i < state.videos.length; i++) {
          final base = state.videos[i];
          final resolved = i < resolvedList.length ? resolvedList[i] : base;
          merged.add(
            base.copyWith(
              hlsUrl: resolved.hlsUrl,
              thumbnailUrl: resolved.thumbnailUrl,
              vttUrl: resolved.vttUrl,
              isResolved: resolved.isResolved,
              error: resolved.error,
            ),
          );
        }
        state = state.copyWith(videos: merged);
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[Feed] _loadInitial error: $e');
        debugPrint('[Feed] $st');
      }
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, error: null);

    List<feedv1.FeedVideo> protos;
    bool hasNext;
    if (mode == FeedMode.forYou) {
      final result = await _feedRepo.getForYouFeed(
        page: state.page,
        pageSize: _pageSize,
      );
      if (!result.isSuccess || result.data == null) {
        state = state.copyWith(
          isLoadingMore: false,
          error: result.error ?? 'Failed to load more',
        );
        return;
      }
      final response = result.data!;
      protos = response.videos;
      hasNext = response.pagination.hasNext || (protos.length >= _pageSize);
    } else {
      final result = await _feedRepo.getFollowingFeed(
        page: state.page,
        pageSize: _pageSize,
      );
      if (!result.isSuccess || result.data == null) {
        state = state.copyWith(
          isLoadingMore: false,
          error: result.error ?? 'Failed to load more',
        );
        return;
      }
      final response = result.data!;
      protos = response.videos;
      hasNext = response.pagination.hasNext || (protos.length >= _pageSize);
    }

    final newBase = protos.map(_feedProtoToDomain).toList();
    final oldVideos = state.videos;
    final newIds = newBase.map((v) => v.id).toList();

    state = state.copyWith(
      videos: [...oldVideos, ...newBase],
      page: state.page + 1,
      hasMore: hasNext,
      isLoadingMore: false,
    );

    if (newBase.isEmpty) return;

    final mergedNew = <FeedVideo>[];
    await for (final resolvedList
        in _resolver.resolve(newIds).handleError((_) => <FeedVideo>[])) {
      for (var i = 0; i < newBase.length; i++) {
        final base = newBase[i];
        final resolved = i < resolvedList.length ? resolvedList[i] : base;
        mergedNew.add(
          base.copyWith(
            hlsUrl: resolved.hlsUrl,
            thumbnailUrl: resolved.thumbnailUrl,
            vttUrl: resolved.vttUrl,
            isResolved: resolved.isResolved,
            error: resolved.error,
          ),
        );
      }
      break;
    }

    if (mergedNew.length == newBase.length) {
      state = state.copyWith(videos: [...oldVideos, ...mergedNew]);
    }
  }
}

FeedVideo _feedProtoToDomain(feedv1.FeedVideo p) {
  final creator = p.creator;
  final username = creator.username.isNotEmpty ? creator.username : '';
  return FeedVideo(
    id: p.videoId,
    username: username,
    likeCount: p.likeCount.toInt(),
    commentCount: p.commentCount.toInt(),
    shareCount: p.shareCount.toInt(),
    saveCount: p.bookmarkCount.toInt(),
    isResolved: false,
  );
}

/// Feed state is kept alive (no autoDispose) so when navigating away and back
/// we reuse the same list + hlsUrls and pool → instant resume like profile.
final feedFeedNotifierProvider =
    NotifierProvider.family<FeedFeedNotifier, FeedFeedState, FeedMode>(
      FeedFeedNotifier.new,
    );

/// List of [FeedVideo] for the current feed mode from GetForYouFeed / GetFollowingFeed.
/// Resolves playback URLs via [VideoRepository.getPlaybackURLs]. Use [feedFeedNotifierProvider](mode).notifier.loadMore() for pagination.
final feedVideosProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedVideo>>, FeedMode>((ref, mode) {
      if (kDebugMode) {
        debugPrint('[Feed] feedVideosProvider built mode=${mode.name}');
      }
      final state = ref.watch(feedFeedNotifierProvider(mode));
      if (state.isLoading && state.videos.isEmpty) {
        return const AsyncValue.loading();
      }
      if (state.error != null && state.videos.isEmpty) {
        return AsyncValue.error(state.error!, StackTrace.current);
      }
      return AsyncValue.data(state.videos);
    });

/// Total unread message count across all conversations. Use for inbox badge.
/// Clamp display to 99+ in UI.
final inboxTotalUnreadProvider = Provider.autoDispose<int>((ref) {
  final merged = ref.watch(inboxMergedProvider);
  return merged.when(
    data: (m) {
      final total = m.unreadCounts.values.fold<int>(0, (s, c) => s + c);
      return total;
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
});
