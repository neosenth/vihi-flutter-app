import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../data/feed_creator_cache.dart';
import '../../data/feed_creator_resolver.dart';
import '../../data/feed_playback_cache.dart';
import '../../data/feed_playback_resolver.dart';
import '../../data/repositories/feed_repository.dart';
import '../../domain/feed_video.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../chat/presentation/providers/inbox_state_notifier.dart';
import '../../../interaction/presentation/video_interaction_overrides.dart';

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

/// Single video by ID for share-link deep link (/v/:videoId). Returns one [FeedVideo] in a list.
final singleVideoForShareProvider = FutureProvider.autoDispose
    .family<List<FeedVideo>, String>((ref, videoId) async {
      if (videoId.isEmpty) return [];
      final resolver = ref.read(feedPlaybackResolverProvider);
      final video = await resolver.resolveOne(videoId);
      return [video];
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
  FeedCreatorResolver get _creatorResolver =>
      ref.read(feedCreatorResolverProvider);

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

      if (baseVideosWithCreators.isEmpty) return;

      final ids = baseVideosWithCreators.map((v) => v.id).toList();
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
      state = state.copyWith(videos: [...oldVideos, ...mergedNew]);
    }
  }
}

FeedVideo _feedProtoToDomain(feedv1.FeedVideo p) {
  // Use enriched creator when present (feed service attaches it); else creator resolver fills later.
  final creator = p.hasCreator() ? p.creator : null;
  // Flattened FeedVideo (v0.0.60): optional hlsUrl, thumbnailUrl, vttUrl, caption, previewUrl on FeedVideo.
  final caption = p.hasCaption() && p.caption.isNotEmpty ? p.caption : '';
  final hlsUrl = p.hasHlsUrl() && p.hlsUrl.isNotEmpty ? p.hlsUrl : null;
  final thumbnailUrl = p.hasThumbnailUrl() && p.thumbnailUrl.isNotEmpty
      ? p.thumbnailUrl
      : null;
  final vttUrl = p.hasVttUrl() && p.vttUrl.isNotEmpty ? p.vttUrl : null;
  final isResolved =
      hlsUrl != null || caption.isNotEmpty || thumbnailUrl != null;
  return FeedVideo(
    id: p.videoId,
    creatorId: p.creatorId,
    username: creator?.username ?? '',
    displayName: creator?.displayName,
    creatorAvatarUrl: creator?.avatarUrl,
    caption: caption,
    hlsUrl: hlsUrl,
    thumbnailUrl: thumbnailUrl,
    vttUrl: vttUrl,
    likeCount: p.likeCount.toInt(),
    commentCount: p.commentCount.toInt(),
    shareCount: p.shareCount.toInt(),
    saveCount: p.bookmarkCount.toInt(),
    isLiked: p.hasIsLiked() ? p.isLiked : null,
    isBookmarked: p.hasIsBookmarked() ? p.isBookmarked : null,
    isCommented: p.hasIsCommented() ? p.isCommented : null,
    isResolved: isResolved,
    visibility: p.hasVisibility() ? p.visibility : null,
    videoStatus: p.hasVideoStatus() ? p.videoStatus : null,
  );
}

/// Feed state is kept alive (no autoDispose) so when navigating away and back
/// we reuse the same list + hlsUrls and pool → instant resume like profile.
final feedFeedNotifierProvider =
    NotifierProvider.family<FeedFeedNotifier, FeedFeedState, FeedMode>(
      FeedFeedNotifier.new,
    );

/// List of [FeedVideo] for the current feed mode from GetForYouFeed / GetFollowingFeed.
/// Resolves playback URLs via [VideoRepository.getPlaybackURLs]. Merges [videoInteractionOverridesProvider] for local like/bookmark/comment/share.
final feedVideosProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedVideo>>, FeedMode>((ref, mode) {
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
