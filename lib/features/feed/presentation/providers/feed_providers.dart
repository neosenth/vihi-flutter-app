import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../data/feed_creator_cache.dart';
import '../../data/feed_creator_resolver.dart';
import '../../data/feed_playback_cache.dart';
import '../../data/feed_playback_resolver.dart';
import '../../data/feed_snapshot_cache.dart';
import '../../data/repositories/feed_repository.dart';
import '../../domain/feed_video.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../chat/presentation/providers/inbox_state_notifier.dart';
import '../../../interaction/presentation/video_interaction_overrides.dart';
import '../../../video_player/core/video_hydration_policy.dart';
import '../../../video_player/core/platform_video_snapshot_cache.dart';
import '../../../video_player/domain/feed_video_mappers.dart';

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

final feedSnapshotCacheProvider = Provider<FeedSnapshotCache>((ref) {
  return FeedSnapshotCache(ttl: const Duration(minutes: 20));
});

/// Single-video hydration path for share-link deep links (/v/:videoId).
/// Uses cache-first + background refresh (SWR).
final singleVideoForShareProvider = StreamProvider.autoDispose
    .family<List<FeedVideo>, String>((ref, videoId) async* {
      if (videoId.isEmpty) {
        yield const [];
        return;
      }

      final cache = ref.read(platformVideoSnapshotCacheProvider);
      final cached = await cache.getSharedVideo(videoId);
      if (cached != null) {
        yield [cached];
      }

      final resolver = ref.read(feedPlaybackResolverProvider);
      FeedVideo fresh;
      try {
        fresh = await resolver.resolveOne(videoId);
      } catch (e) {
        if (cached != null) {
          if (kDebugMode) {
            debugPrint(
              '[ShareVideo] resolver exception videoId=$videoId using cached: $e',
            );
          }
          yield [cached];
          return;
        }
        yield [
          FeedVideo(
            id: videoId,
            isResolved: true,
            error: 'Failed to load video',
          ),
        ];
        return;
      }

      // Keep stale value on transient refresh failure when we already have usable cache.
      if (cached != null && fresh.error != null && !fresh.hasPlayableUrl) {
        yield [cached];
        return;
      }

      if (fresh.error == null ||
          fresh.hasPlayableUrl ||
          fresh.thumbnailUrl != null) {
        await cache.putSharedVideo(videoId, fresh);
      }
      yield [fresh];
    });

/// Timeline used when opening a shared video from chat:
/// first item is the shared video, followed by deduped feed videos.
final chatSharedFeedTimelineProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedVideo>>, String>((ref, videoId) {
      final sharedAsync = ref.watch(singleVideoForShareProvider(videoId));
      final feedAsync = ref.watch(feedVideosProvider(FeedMode.forYou));

      return sharedAsync.when(
        data: (sharedList) {
          if (sharedList.isEmpty) {
            if (feedAsync.hasValue && feedAsync.value!.isNotEmpty) {
              return AsyncValue.data(feedAsync.value!);
            }
            return const AsyncValue.loading();
          }
          final shared = sharedList.first;
          final merged = <FeedVideo>[shared];
          if (feedAsync.hasValue) {
            for (final v in feedAsync.value!) {
              if (v.id == shared.id) continue;
              merged.add(v);
            }
          }
          return AsyncValue.data(merged);
        },
        loading: () {
          if (feedAsync.hasValue && feedAsync.value!.isNotEmpty) {
            return AsyncValue.data(feedAsync.value!);
          }
          return const AsyncValue.loading();
        },
        error: (error, stackTrace) {
          if (feedAsync.hasValue && feedAsync.value!.isNotEmpty) {
            return AsyncValue.data(feedAsync.value!);
          }
          return AsyncValue.error(error, stackTrace);
        },
      );
    });

final feedCreatorCacheProvider = Provider<FeedCreatorCache>((ref) {
  return FeedCreatorCache(ttl: const Duration(hours: 24), maxEntries: 200);
});

final feedCreatorResolverProvider = Provider<FeedCreatorResolver>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  final cache = ref.watch(feedCreatorCacheProvider);
  return FeedCreatorResolver(repo, cache);
});

/// Resolves creator IDs to summaries (for profile feed and any consumer that needs creator map by IDs).
final creatorSummariesForIdsProvider = FutureProvider.autoDispose
    .family<Map<String, CreatorSummary>, List<String>>((ref, creatorIds) async {
      final distinct = creatorIds.where((id) => id.isNotEmpty).toSet().toList();
      if (distinct.isEmpty) return {};
      final resolver = ref.read(feedCreatorResolverProvider);
      return resolver.resolve(distinct);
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
  bool _bootstrapped = false;

  @override
  FeedFeedState build() {
    if (kDebugMode) {
      debugPrint('[Feed] FeedFeedNotifier.build() mode=${mode.name}');
    }
    if (!_bootstrapped) {
      _bootstrapped = true;
      unawaited(_bootstrap());
    }
    return const FeedFeedState(isLoading: true);
  }

  static const int _pageSize = 20;

  FeedRepository get _feedRepo => ref.read(feedRepositoryProvider);
  FeedPlaybackResolver get _resolver => ref.read(feedPlaybackResolverProvider);
  FeedCreatorResolver get _creatorResolver =>
      ref.read(feedCreatorResolverProvider);
  FeedSnapshotCache get _snapshotCache => ref.read(feedSnapshotCacheProvider);

  Future<void> _bootstrap() async {
    final hydrated = await _hydrateFromSnapshot();
    if (kDebugMode) {
      debugPrint(
        '[Feed] bootstrap mode=${mode.name} hydrated=$hydrated ${FeedSnapshotCache.debugStats()}',
      );
    }
    await _loadInitial(showBlocking: !hydrated);
  }

  Future<bool> _hydrateFromSnapshot() async {
    final cached = await _snapshotCache.get(mode.name);
    if (cached.isEmpty) return false;
    final merged = VideoHydrationPolicy.appendWithDedupe(state.videos, cached);
    state = state.copyWith(
      videos: merged,
      page: state.page > 1 ? state.page : 2,
      hasMore: true,
      isLoading: false,
      error: null,
    );
    return true;
  }

  /// Reload feed from page 1 (e.g. retry after error or pull-to-refresh).
  Future<void> refresh() async {
    state = state.copyWith(isLoading: state.videos.isEmpty, error: null);
    await _loadInitial(showBlocking: state.videos.isEmpty);
  }

  Future<void> _loadInitial({bool showBlocking = true}) async {
    if (kDebugMode) {
      debugPrint('[Feed] _loadInitial started (mode=${mode.name})');
    }
    state = state.copyWith(
      isLoading: showBlocking && state.videos.isEmpty,
      error: null,
    );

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

      final baseVideos = protos.map(feedProtoToDomain).toList();

      // Resolve creator only for videos that don't have it from proto (enriched by feed service).
      final needCreatorIds = baseVideos
          .where((v) => v.creatorId.isNotEmpty && v.creatorAvatarUrl == null)
          .map((v) => v.creatorId)
          .toSet()
          .toList();
      final creatorMap = needCreatorIds.isNotEmpty
          ? await _creatorResolver.resolve(needCreatorIds)
          : <String, CreatorSummary>{};
      final baseVideosWithCreators = baseVideos.map((v) {
        if (v.creatorAvatarUrl != null) return v; // Already from proto
        final summary = creatorMap[v.creatorId];
        return v.copyWith(
          username: summary?.username ?? '',
          displayName: summary?.displayName,
          creatorAvatarUrl: summary?.avatarUrl,
        );
      }).toList();

      state = state.copyWith(
        videos: baseVideosWithCreators,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
      );
      unawaited(_snapshotCache.put(mode.name, baseVideosWithCreators));

      if (baseVideosWithCreators.isEmpty) return;

      final ids = baseVideosWithCreators.map((v) => v.id).toList();
      var latest = baseVideosWithCreators;
      await for (final resolvedList
          in _resolver.resolve(ids).handleError((_) => <FeedVideo>[])) {
        if (state.videos.length != resolvedList.length) continue;
        final merged = <FeedVideo>[];
        for (var i = 0; i < state.videos.length; i++) {
          final base = state.videos[i];
          final resolved = i < resolvedList.length ? resolvedList[i] : base;
          // Keep proto-enriched URLs when already resolved; else use resolver result.
          merged.add(
            base.copyWith(
              hlsUrl: base.isResolved
                  ? base.hlsUrl
                  : (resolved.hlsUrl ?? base.hlsUrl),
              thumbnailUrl: base.isResolved
                  ? base.thumbnailUrl
                  : (resolved.thumbnailUrl ?? base.thumbnailUrl),
              vttUrl: base.isResolved
                  ? base.vttUrl
                  : (resolved.vttUrl ?? base.vttUrl),
              isResolved: base.isResolved || resolved.isResolved,
              error: base.isResolved
                  ? base.error
                  : (resolved.error ?? base.error),
            ),
          );
        }
        latest = merged;
        state = state.copyWith(videos: merged);
      }
      unawaited(_snapshotCache.put(mode.name, latest));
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

    final newBase = protos.map(feedProtoToDomain).toList();
    final oldVideos = state.videos;
    final newIds = newBase.map((v) => v.id).toList();

    if (newBase.isEmpty) {
      state = state.copyWith(
        page: state.page + 1,
        hasMore: hasNext,
        isLoadingMore: false,
      );
      return;
    }

    // Resolve creator only for videos that don't have it from proto.
    final needCreatorIds = newBase
        .where((v) => v.creatorId.isNotEmpty && v.creatorAvatarUrl == null)
        .map((v) => v.creatorId)
        .toSet()
        .toList();
    final newCreatorMap = needCreatorIds.isNotEmpty
        ? await _creatorResolver.resolve(needCreatorIds)
        : <String, CreatorSummary>{};
    final newBaseWithCreators = newBase.map((v) {
      if (v.creatorAvatarUrl != null) return v;
      final summary = newCreatorMap[v.creatorId];
      return v.copyWith(
        username: summary?.username ?? '',
        displayName: summary?.displayName,
        creatorAvatarUrl: summary?.avatarUrl,
      );
    }).toList();

    state = state.copyWith(
      videos: [...oldVideos, ...newBaseWithCreators],
      page: state.page + 1,
      hasMore: hasNext,
      isLoadingMore: false,
    );

    final mergedNew = <FeedVideo>[];
    await for (final resolvedList
        in _resolver.resolve(newIds).handleError((_) => <FeedVideo>[])) {
      for (var i = 0; i < newBaseWithCreators.length; i++) {
        final base = newBaseWithCreators[i];
        final resolved = i < resolvedList.length ? resolvedList[i] : base;
        mergedNew.add(
          base.copyWith(
            hlsUrl: base.isResolved
                ? base.hlsUrl
                : (resolved.hlsUrl ?? base.hlsUrl),
            thumbnailUrl: base.isResolved
                ? base.thumbnailUrl
                : (resolved.thumbnailUrl ?? base.thumbnailUrl),
            vttUrl: base.isResolved
                ? base.vttUrl
                : (resolved.vttUrl ?? base.vttUrl),
            isResolved: base.isResolved || resolved.isResolved,
            error: base.isResolved
                ? base.error
                : (resolved.error ?? base.error),
          ),
        );
      }
      break;
    }

    if (mergedNew.length == newBaseWithCreators.length) {
      final all = [...oldVideos, ...mergedNew];
      state = state.copyWith(videos: all);
      unawaited(_snapshotCache.put(mode.name, all));
    }
  }
}

/// Feed state is kept alive (no autoDispose) so when navigating away and back
/// we reuse the same list + hlsUrls and pool → instant resume like profile.
final feedFeedNotifierProvider =
    NotifierProvider.family<FeedFeedNotifier, FeedFeedState, FeedMode>(
      FeedFeedNotifier.new,
    );

/// List of [FeedVideo] for the current feed mode from GetForYouFeed / GetFollowingFeed.
/// Resolves playback URLs via [VideoRepository.getPlaybackURLs]. Merges [videoInteractionOverridesProvider] for local like/bookmark/comment/share.
final feedVideosProvider =
    Provider.family<AsyncValue<List<FeedVideo>>, FeedMode>((ref, mode) {
      if (kDebugMode) {
        debugPrint('[Feed] feedVideosProvider built mode=${mode.name}');
      }
      final state = ref.watch(feedFeedNotifierProvider(mode));
      final overrides = ref.watch(videoInteractionOverridesProvider);
      if (state.isLoading && state.videos.isEmpty) {
        return const AsyncValue.loading();
      }
      if (state.error != null && state.videos.isEmpty) {
        return AsyncValue.error(state.error!, StackTrace.current);
      }
      final merged = state.videos
          .map((v) => v.mergeWith(overrides[v.id]))
          .toList();
      return AsyncValue.data(merged);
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
    error: (_, _) => 0,
  );
});
