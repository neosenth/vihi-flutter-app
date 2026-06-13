import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/cache_key_builder.dart';
import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../data/feed_creator_cache.dart';
import '../../data/feed_creator_resolver.dart';
import '../../data/feed_playback_cache.dart';
import '../../data/feed_playback_resolver.dart';
import '../../data/feed_snapshot_cache.dart';
import '../../data/repositories/feed_repository.dart';
import '../../domain/feed_content.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../chat/data/repositories/chat_repository.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../chat/presentation/providers/inbox_state_notifier.dart';
import '../../../interaction/presentation/content_interaction_overrides.dart';
import 'content_presentation_overrides.dart';
import '../../../video_player/core/video_hydration_policy.dart';
import '../../../video_player/core/platform_video_snapshot_cache.dart';
import '../../../video_player/core/feed_content_snapshot_codec.dart';
import '../../../video_player/domain/feed_content_mappers.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import 'feed_resolution_utils.dart';

enum FeedMode { forYou, following }

class FeedModeNotifier extends Notifier<FeedMode> {
  @override
  FeedMode build() => FeedMode.forYou;

  void setMode(FeedMode value) {
    state = value;
  }

  void reset() {
    state = FeedMode.forYou;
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
  final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
  final viewerId = ref.watch(authStateProvider).value?.user?.id.trim() ?? '';
  return FeedPlaybackResolver(repo, viewerId, cache, (candidateViewerId) {
    final authState = ref.read(authStateProvider).value;
    final activeViewerId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    return !ref.read(sessionTeardownInProgressProvider) &&
        ref.read(sessionTeardownEpochProvider) == sessionEpoch &&
        activeViewerId.isNotEmpty &&
        activeViewerId == candidateViewerId;
  });
});

final feedSnapshotCacheProvider = Provider<FeedSnapshotCache>((ref) {
  return FeedSnapshotCache(ttl: const Duration(minutes: 20));
});

/// Single-content hydration path for share-link deep links (/v/:contentId).
/// Uses cache-first + background refresh (SWR).
final singleVideoForShareProvider = StreamProvider.autoDispose
    .family<List<FeedContent>, String>((ref, contentId) async* {
      final keepAliveLink = ref.keepAlive();
      var disposed = false;
      ref.onDispose(() {
        disposed = true;
      });

      bool canContinue() => !disposed;

      if (contentId.isEmpty) {
        yield const [];
        keepAliveLink.close();
        return;
      }

      ref.watch(sessionTeardownEpochProvider);
      final isSessionTeardownInProgress = ref.watch(
        sessionTeardownInProgressProvider,
      );
      final overrides = ref.watch(contentInteractionOverridesProvider);
      final presentationOverrides = ref.watch(
        contentPresentationOverridesProvider,
      );
      if (isSessionTeardownInProgress) {
        yield const [];
        keepAliveLink.close();
        return;
      }
      final cache = ref.read(platformVideoSnapshotCacheProvider);
      final feedRepo = ref.read(feedRepositoryProvider);
      final resolver = ref.read(feedPlaybackResolverProvider);
      final authState = ref.watch(authStateProvider).value;
      final viewerId = authState?.status == AuthStatus.authenticated
          ? authState?.user?.id.trim() ?? ''
          : '';

      bool isSessionCurrent() => canContinue();

      final cached = await cache.getSharedVideo(
        viewerId: viewerId,
        contentId: contentId,
      );
      if (!isSessionCurrent()) {
        keepAliveLink.close();
        return;
      }
      if (cached != null) {
        yield [
          cached
              .mergeWith(overrides[cached.contentId])
              .mergePresentation(presentationOverrides[cached.contentId]),
        ];
      }

      FeedContent fresh;
      try {
        final feedResult = await feedRepo.getFeedItem(contentId);
        if (!feedResult.isSuccess || feedResult.data == null) {
          throw Exception(feedResult.error ?? 'Failed to load content');
        }
        fresh = feedProtoToDomain(feedResult.data!.item);
        if (!fresh.isResolved && fresh.heroMediaAssetId.isNotEmpty) {
          final playback = await resolver.resolveOne(fresh.heroMediaAssetId);
          fresh = fresh.copyWith(
            hlsUrl: playback.hlsUrl,
            playbackUrlSource: playback.playbackUrlSource,
            thumbnailUrl: playback.thumbnailUrl ?? fresh.thumbnailUrl,
            captionTracks: playback.captionTracks.isNotEmpty
                ? playback.captionTracks
                : fresh.captionTracks,
            isResolved: playback.isResolved,
            error: playback.error,
          );
        }
      } catch (e) {
        if (!isSessionCurrent()) {
          keepAliveLink.close();
          return;
        }
        if (cached != null) {
          if (kDebugMode) {
            debugPrint(
              '[ShareVideo] resolver exception contentId=$contentId using cached: $e',
            );
          }
          yield [
            cached
                .mergeWith(overrides[cached.contentId])
                .mergePresentation(presentationOverrides[cached.contentId]),
          ];
          return;
        }
        yield [
          FeedContent(
            id: '',
            contentId: contentId,
            isResolved: true,
            error: 'Failed to load content',
          ).mergePresentation(presentationOverrides[contentId]),
        ];
        keepAliveLink.close();
        return;
      }

      // Keep stale value on transient refresh failure when we already have usable cache.
      if (cached != null && fresh.error != null && !fresh.hasPlayableUrl) {
        if (!isSessionCurrent()) {
          keepAliveLink.close();
          return;
        }
        yield [
          cached
              .mergeWith(overrides[cached.contentId])
              .mergePresentation(presentationOverrides[cached.contentId]),
        ];
        keepAliveLink.close();
        return;
      }

      if (fresh.error == null ||
          fresh.hasPlayableUrl ||
          fresh.thumbnailUrl != null) {
        if (!isSessionCurrent()) {
          keepAliveLink.close();
          return;
        }
        await cache.putSharedVideo(
          viewerId: viewerId,
          contentId: contentId,
          video: fresh,
        );
      }
      if (!isSessionCurrent()) {
        keepAliveLink.close();
        return;
      }
      yield [
        fresh
            .mergeWith(overrides[fresh.contentId])
            .mergePresentation(presentationOverrides[fresh.contentId]),
      ];
      keepAliveLink.close();
    });

class ChatSharedFeedTimelineArgs {
  const ChatSharedFeedTimelineArgs({
    required this.contentId,
    this.conversationId,
  });

  final String contentId;
  final String? conversationId;

  @override
  bool operator ==(Object other) {
    return other is ChatSharedFeedTimelineArgs &&
        other.contentId == contentId &&
        other.conversationId == conversationId;
  }

  @override
  int get hashCode => Object.hash(contentId, conversationId);
}

class ChatSharedFeedTimelineState {
  const ChatSharedFeedTimelineState({
    this.sharedVideos = const [],
    this.sharedPage = 1,
    this.hasMoreShared = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  final List<FeedContent> sharedVideos;
  final int sharedPage;
  final bool hasMoreShared;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  ChatSharedFeedTimelineState copyWith({
    List<FeedContent>? sharedVideos,
    int? sharedPage,
    bool? hasMoreShared,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return ChatSharedFeedTimelineState(
      sharedVideos: sharedVideos ?? this.sharedVideos,
      sharedPage: sharedPage ?? this.sharedPage,
      hasMoreShared: hasMoreShared ?? this.hasMoreShared,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

class ChatSharedFeedTimelineNotifier
    extends Notifier<ChatSharedFeedTimelineState> {
  ChatSharedFeedTimelineNotifier(this.args);

  final ChatSharedFeedTimelineArgs args;
  static const int _sharedPageSize = 20;
  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;

  bool get _canUseRef => !_disposed && ref.mounted;

  ChatRepository get _chatRepo => ref.read(chatRepositoryProvider);
  FeedPlaybackResolver get _resolver => ref.read(feedPlaybackResolverProvider);
  FeedFeedNotifier get _feedNotifier =>
      ref.read(feedFeedNotifierProvider(FeedMode.forYou).notifier);
  FeedRepository get _feedRepo => ref.read(feedRepositoryProvider);

  @override
  ChatSharedFeedTimelineState build() {
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() {
        _disposed = true;
      });
    }
    if (!_bootstrapped) {
      _bootstrapped = true;
      // Defer async bootstrap until after initial state is established.
      unawaited(Future<void>(() => _loadInitial()));
    }
    return const ChatSharedFeedTimelineState(isLoading: true);
  }

  Future<void> refresh() async {
    await _loadInitial();
    await _feedNotifier.refresh();
  }

  Future<void> loadMore() async {
    if (state.hasMoreShared) {
      await _loadMoreShared();
      return;
    }
    await _feedNotifier.loadMore();
  }

  Future<void> retrySharedLoad() async {
    if (state.isLoading || state.isLoadingMore) return;
    if (state.hasMoreShared) {
      await _loadMoreShared();
      return;
    }
    await _loadInitial();
  }

  Future<void> _loadInitial() async {
    state = state.copyWith(isLoading: true, error: null);
    final conversationId = (args.conversationId ?? '').trim();
    if (conversationId.isEmpty) {
      final fallbackVideos = await ref.read(
        singleVideoForShareProvider(args.contentId).future,
      );
      if (!_canUseRef) return;
      state = state.copyWith(
        sharedVideos: fallbackVideos,
        sharedPage: 1,
        hasMoreShared: false,
        isLoading: false,
        isLoadingMore: false,
        error: null,
      );
      return;
    }

    final result = await _chatRepo.listConversationSharedContents(
      conversationId: conversationId,
      page: 1,
      pageSize: _sharedPageSize,
      pivotContentId: args.contentId,
    );
    if (!_canUseRef) return;

    if (!result.isSuccess || result.data == null) {
      final fallbackVideos = await ref.read(
        singleVideoForShareProvider(args.contentId).future,
      );
      if (!_canUseRef) return;
      state = state.copyWith(
        sharedVideos: fallbackVideos,
        sharedPage: 1,
        hasMoreShared: false,
        isLoading: false,
        isLoadingMore: false,
        error: result.error,
      );
      return;
    }

    final ids = _normalizeIdList(
      result.data!.items
          .map((item) => item.contentId)
          .where((id) => id.isNotEmpty)
          .toList(growable: false),
      ensureFirst: args.contentId,
    );
    final resolved = await _resolveVideos(ids);
    if (!_canUseRef) return;
    state = state.copyWith(
      sharedVideos: resolved,
      sharedPage: 1,
      hasMoreShared: result.data!.pagination.hasNext,
      isLoading: false,
      isLoadingMore: false,
      error: null,
    );
  }

  Future<void> _loadMoreShared() async {
    if (state.isLoadingMore || !state.hasMoreShared) return;
    final conversationId = (args.conversationId ?? '').trim();
    if (conversationId.isEmpty) {
      state = state.copyWith(hasMoreShared: false);
      return;
    }
    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.sharedPage + 1;

    final result = await _chatRepo.listConversationSharedContents(
      conversationId: conversationId,
      page: nextPage,
      pageSize: _sharedPageSize,
    );
    if (!_canUseRef) return;

    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(isLoadingMore: false, error: result.error);
      return;
    }

    final ids = _normalizeIdList(
      result.data!.items
          .map((item) => item.contentId)
          .where((id) => id.isNotEmpty)
          .toList(growable: false),
    );
    final resolved = await _resolveVideos(ids);
    if (!_canUseRef) return;
    final merged = VideoHydrationPolicy.appendWithDedupe(
      state.sharedVideos,
      resolved,
    );

    state = state.copyWith(
      sharedVideos: merged,
      sharedPage: nextPage,
      hasMoreShared: result.data!.pagination.hasNext,
      isLoadingMore: false,
      error: null,
    );
  }

  Future<List<FeedContent>> _resolveVideos(List<String> contentIds) async {
    if (contentIds.isEmpty) return const [];
    final fetched = await Future.wait(
      contentIds.map((contentId) => _feedRepo.getFeedItem(contentId)),
    );
    final videos = <FeedContent>[];
    for (final result in fetched) {
      if (!result.isSuccess || result.data == null) continue;
      var video = feedProtoToDomain(result.data!.item);
      if (!video.isResolved && video.heroMediaAssetId.isNotEmpty) {
        final playback = await _resolver.resolveOne(video.heroMediaAssetId);
        video = video.copyWith(
          hlsUrl: playback.hlsUrl,
          playbackUrlSource: playback.playbackUrlSource,
          thumbnailUrl: playback.thumbnailUrl ?? video.thumbnailUrl,
          captionTracks: playback.captionTracks.isNotEmpty
              ? playback.captionTracks
              : video.captionTracks,
          isResolved: playback.isResolved,
          error: playback.error,
        );
      }
      videos.add(video);
    }
    return videos;
  }

  List<String> _normalizeIdList(List<String> ids, {String? ensureFirst}) {
    final out = <String>[];
    final seen = <String>{};
    if (ensureFirst != null && ensureFirst.isNotEmpty) {
      seen.add(ensureFirst);
      out.add(ensureFirst);
    }
    for (final id in ids) {
      if (id.isEmpty || seen.contains(id)) continue;
      seen.add(id);
      out.add(id);
    }
    return out;
  }
}

final chatSharedFeedTimelineNotifierProvider = NotifierProvider.autoDispose
    .family<
      ChatSharedFeedTimelineNotifier,
      ChatSharedFeedTimelineState,
      ChatSharedFeedTimelineArgs
    >(ChatSharedFeedTimelineNotifier.new);

/// Timeline used when opening a shared video from chat:
/// API-backed shared queue first, then deduped feed videos.
final chatSharedFeedTimelineProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedContent>>, ChatSharedFeedTimelineArgs>((
      ref,
      args,
    ) {
      final sharedState = ref.watch(
        chatSharedFeedTimelineNotifierProvider(args),
      );
      final initialSharedAsync = ref.watch(
        singleVideoForShareProvider(args.contentId),
      );
      final feedAsync = ref.watch(feedVideosProvider(FeedMode.forYou));
      final overrides = ref.watch(contentInteractionOverridesProvider);
      final presentationOverrides = ref.watch(
        contentPresentationOverridesProvider,
      );

      final merged = <FeedContent>[];
      // Always anchor the experience on the requested shared video first.
      // While hydration is pending, keep a placeholder at index 0 instead of
      // returning loading forever (which can show a stuck spinner).
      if (sharedState.sharedVideos.isNotEmpty) {
        merged.addAll(
          sharedState.sharedVideos.map(
            (v) => v
                .mergeWith(overrides[v.contentId])
                .mergePresentation(presentationOverrides[v.contentId]),
          ),
        );
      } else if (initialSharedAsync.hasValue &&
          initialSharedAsync.value!.isNotEmpty) {
        merged.addAll(
          initialSharedAsync.value!.map(
            (v) => v
                .mergeWith(overrides[v.contentId])
                .mergePresentation(presentationOverrides[v.contentId]),
          ),
        );
      } else {
        merged.add(
          FeedContent(id: '', contentId: args.contentId)
              .mergeWith(overrides[args.contentId])
              .mergePresentation(presentationOverrides[args.contentId]),
        );
      }
      if (feedAsync.hasValue) {
        for (final v in feedAsync.value!) {
          final existingIndex = merged.indexWhere(
            (e) =>
                e.contentId == v.contentId || (e.id.isNotEmpty && e.id == v.id),
          );
          if (existingIndex == -1) {
            merged.add(v); // feedAsync already has overrides merged
            continue;
          }
          merged[existingIndex] = _preferRicherVideo(merged[existingIndex], v);
        }
      }

      if (merged.isNotEmpty) {
        return AsyncValue.data(merged);
      }
      if (sharedState.error != null && !feedAsync.hasValue) {
        return AsyncValue.error(sharedState.error!, StackTrace.current);
      }
      if (feedAsync.hasError) {
        return AsyncValue.error(
          feedAsync.error!,
          feedAsync.stackTrace ?? StackTrace.current,
        );
      }
      return const AsyncValue.loading();
    });

FeedContent _preferRicherVideo(FeedContent current, FeedContent incoming) {
  int richness(FeedContent v) {
    var score = 0;
    if (v.creatorId.isNotEmpty) score += 2;
    if (v.username.isNotEmpty) score += 2;
    if ((v.creatorAvatarUrl ?? '').isNotEmpty) score += 2;
    if (v.caption.isNotEmpty) score += 1;
    if (v.likeCount > 0 || v.commentCount > 0 || v.shareCount > 0) score += 2;
    if (v.isGigPost) score += 2;
    if (v.hasPlayableUrl) score += 1;
    if (v.isResolved) score += 1;
    if ((v.error ?? '').isNotEmpty) score -= 2;
    return score;
  }

  return richness(incoming) >= richness(current) ? incoming : current;
}

final feedCreatorCacheProvider = Provider<FeedCreatorCache>((ref) {
  return FeedCreatorCache(ttl: const Duration(hours: 24), maxEntries: 200);
});

final feedCreatorResolverProvider = Provider<FeedCreatorResolver>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  final cache = ref.watch(feedCreatorCacheProvider);
  final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
  final viewerId = ref.watch(authStateProvider).value?.user?.id.trim() ?? '';
  return FeedCreatorResolver(repo, viewerId, cache, (candidateViewerId) {
    final authState = ref.read(authStateProvider).value;
    final activeViewerId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    return !ref.read(sessionTeardownInProgressProvider) &&
        ref.read(sessionTeardownEpochProvider) == sessionEpoch &&
        activeViewerId.isNotEmpty &&
        activeViewerId == candidateViewerId;
  });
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
  final List<FeedContent> videos;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? error;

  const FeedFeedState({
    this.videos = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.error,
  });

  FeedFeedState copyWith({
    List<FeedContent>? videos,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? error,
  }) {
    return FeedFeedState(
      videos: videos ?? this.videos,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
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
  int _generation = 0;
  String _sessionSignature = '';

  StreamSubscription<void>? _connectivityRestoredSub;

  @override
  FeedFeedState build() {
    final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
    final isSessionTeardownInProgress = ref.watch(
      sessionTeardownInProgressProvider,
    );
    final authState = ref.watch(authStateProvider).value;
    final currentViewerId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    final sessionSignature =
        '$sessionEpoch|$currentViewerId|${isSessionTeardownInProgress ? 1 : 0}';

    if (_sessionSignature != sessionSignature) {
      _sessionSignature = sessionSignature;
      _generation++;
      _bootstrapped = false;
      _connectivityRestoredSub?.cancel();
      _connectivityRestoredSub = null;
    }

    if (kDebugMode) {
      debugPrint('[Feed] FeedFeedNotifier.build() mode=${mode.name}');
    }
    ref.onDispose(() {
      _connectivityRestoredSub?.cancel();
    });
    if (isSessionTeardownInProgress || currentViewerId.isEmpty) {
      return const FeedFeedState();
    }
    _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = ref
        .read(networkRecoveryServiceProvider)
        .onConnectivityRestored
        .listen((_) {
          if (state.error != null) {
            unawaited(refresh());
          }
        });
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

  void reset() {
    _generation++;
    _bootstrapped = false;
    _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = null;
    state = const FeedFeedState();
  }

  String get _viewerId =>
      ref.read(authStateProvider).value?.user?.id.trim() ?? '';

  bool _isSessionCurrent({required int generation, required String viewerId}) {
    if (generation != _generation) return false;
    if (viewerId.isEmpty) return false;
    if (ref.read(sessionTeardownInProgressProvider)) return false;
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) return false;
    return (authState?.user?.id.trim() ?? '') == viewerId;
  }

  Future<void> _bootstrap() async {
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final hydrated =
        await _hydrateFromSnapshot(
          viewerId: viewerId,
          generation: generation,
        ) ||
        await _hydrateFromSqlite(viewerId: viewerId, generation: generation);
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (kDebugMode) {
      debugPrint(
        '[Feed] bootstrap mode=${mode.name} hydrated=$hydrated ${FeedSnapshotCache.debugStats()}',
      );
    }
    await _loadInitial(
      viewerId: viewerId,
      generation: generation,
      showBlocking: !hydrated,
    );
  }

  Future<bool> _hydrateFromSnapshot({
    required String viewerId,
    required int generation,
  }) async {
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return false;
    }
    final cached = await _snapshotCache.get(
      viewerId: viewerId,
      modeKey: mode.name,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return false;
    }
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

  Future<bool> _hydrateFromSqlite({
    required String viewerId,
    required int generation,
  }) async {
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return false;
    }
    final userScope = viewerId;
    final policy = ApiCachePolicies.feedPage;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'mode': mode.name, 'page': 1},
    );
    final cache = ref.read(sqliteApiCacheServiceProvider);
    final cached = await cache.get<List<FeedContent>>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: (json) {
        final videos = (json['videos'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((e) => decodeFeedContentSnapshot(e.cast<String, dynamic>()))
            .where((v) => v.id.isNotEmpty)
            .toList(growable: false);
        return videos;
      },
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return false;
    }
    if (cached == null || cached.value.isEmpty) return false;
    final merged = VideoHydrationPolicy.appendWithDedupe(
      state.videos,
      cached.value,
    );
    state = state.copyWith(
      videos: merged,
      page: state.page > 1 ? state.page : 2,
      hasMore: true,
      isLoading: false,
      error: null,
    );
    return true;
  }

  Future<void> _persistSqlite({
    required String viewerId,
    required int generation,
    required List<FeedContent> videos,
  }) async {
    final userScope = viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final policy = ApiCachePolicies.feedPage;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'mode': mode.name, 'page': 1},
    );
    await ref
        .read(sqliteApiCacheServiceProvider)
        .put(
          cacheKey: cacheKey,
          namespace: policy.namespace,
          userScope: userScope,
          ttl: policy.ttl,
          version: policy.version,
          payload: {
            'videos': videos
                .take(300)
                .map(encodeFeedContentSnapshot)
                .toList(growable: false),
          },
        );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
  }

  /// Reload feed from page 1 (e.g. retry after error or pull-to-refresh).
  Future<void> refresh() async {
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final hasVisibleVideos = state.videos.isNotEmpty;
    state = state.copyWith(
      isLoading: !hasVisibleVideos,
      isRefreshing: hasVisibleVideos,
      error: null,
    );
    await _loadInitial(
      viewerId: viewerId,
      generation: generation,
      showBlocking: !hasVisibleVideos,
    );
  }

  Future<void> upsertVideo(FeedContent video) async {
    if (video.id.isEmpty) return;
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final enrichedVideos = await enrichFeedContentsWithCreators([
      video,
    ], _creatorResolver.resolve);
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final hydratedVideo = enrichedVideos.first;
    final index = state.videos.indexWhere(
      (existing) => existing.id == video.id,
    );
    final nextVideos = [...state.videos];
    if (index >= 0) {
      nextVideos[index] = _preferRicherVideo(nextVideos[index], hydratedVideo);
    } else {
      nextVideos.add(hydratedVideo);
    }
    state = state.copyWith(videos: nextVideos, error: null);
    if (_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      await _snapshotCache.put(
        viewerId: viewerId,
        modeKey: mode.name,
        videos: nextVideos,
      );
    }
    await _persistSqlite(
      viewerId: viewerId,
      generation: generation,
      videos: nextVideos,
    );
  }

  Future<void> _loadInitial({
    required String viewerId,
    required int generation,
    bool showBlocking = true,
  }) async {
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (kDebugMode) {
      debugPrint('[Feed] _loadInitial started (mode=${mode.name})');
    }
    state = state.copyWith(
      isLoading: showBlocking && state.videos.isEmpty,
      error: null,
    );

    try {
      List<feedv1.FeedItem> protos;
      bool hasNext;
      if (mode == FeedMode.forYou) {
        if (kDebugMode) debugPrint('[Feed] Calling getForYouFeed...');
        final result = await _feedRepo.getForYouFeed(
          page: 1,
          pageSize: _pageSize,
        );
        if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
          return;
        }
        if (!result.isSuccess || result.data == null) {
          if (kDebugMode) {
            debugPrint(
              '[Feed] GetForYouFeed failed: ${result.error ?? "unknown"}',
            );
          }
          state = state.copyWith(
            isLoading: false,
            isRefreshing: false,
            error: result.error ?? 'Failed to load feed',
          );
          return;
        }
        final response = result.data!;
        protos = response.items;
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
        if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
          return;
        }
        if (!result.isSuccess || result.data == null) {
          if (kDebugMode) {
            debugPrint(
              '[Feed] GetFollowingFeed failed: ${result.error ?? "unknown"}',
            );
          }
          state = state.copyWith(
            isLoading: false,
            isRefreshing: false,
            error: result.error ?? 'Failed to load feed',
          );
          return;
        }
        final response = result.data!;
        protos = response.items;
        hasNext = response.pagination.hasNext || (protos.length >= _pageSize);
        if (kDebugMode) {
          debugPrint(
            '[Feed] GetFollowingFeed success: ${protos.length} videos',
          );
        }
      }

      final baseVideos = protos.map(feedProtoToDomain).toList();
      final baseVideosWithCreators = await enrichFeedContentsWithCreators(
        baseVideos,
        _creatorResolver.resolve,
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }

      state = state.copyWith(
        videos: baseVideosWithCreators,
        page: 2,
        hasMore: hasNext,
        isLoading: false,
        isRefreshing: false,
      );
      if (_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        unawaited(
          _snapshotCache.put(
            viewerId: viewerId,
            modeKey: mode.name,
            videos: baseVideosWithCreators,
          ),
        );
      }
      unawaited(
        _persistSqlite(
          viewerId: viewerId,
          generation: generation,
          videos: baseVideosWithCreators,
        ),
      );

      if (baseVideosWithCreators.isEmpty) return;

      final unresolvedIds = baseVideosWithCreators
          .where((v) => !v.isResolved)
          .map((v) => v.heroMediaAssetId)
          .where((id) => id.isNotEmpty)
          .toList(growable: false);
      if (unresolvedIds.isEmpty) {
        return;
      }

      // The resolver streams one batch per resolved video. Pushing `state` on
      // every batch triggers a full feed rebuild — ~N rebuilds back-to-back on
      // fresh open, which starves the UI thread and makes the first few swipes
      // stutter. Coalesce: emit immediately when a video in the initial visible
      // window becomes playable (so the first frame isn't black on landing),
      // otherwise throttle trailing batches and flush the final list once.
      var latest = baseVideosWithCreators;
      final emitThrottle = Stopwatch()..start();
      const coalesceWindow = Duration(milliseconds: 200);
      const priorityWindow = 3;
      var pendingUnemitted = false;
      await for (final resolvedList
          in _resolver
              .resolve(unresolvedIds)
              .handleError((_) => <FeedContent>[])) {
        if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
          return;
        }
        final resolvedById = {
          for (final video in resolvedList) video.heroMediaAssetId: video,
        };
        final previousLatest = latest;
        final merged = <FeedContent>[];
        for (var i = 0; i < state.videos.length; i++) {
          final base = state.videos[i];
          final resolved = resolvedById[base.heroMediaAssetId];
          if (resolved == null) {
            merged.add(base);
            continue;
          }
          merged.add(
            base.copyWith(
              hlsUrl: resolved.hlsUrl ?? base.hlsUrl,
              playbackUrlSource:
                  resolved.playbackUrlSource ?? base.playbackUrlSource,
              thumbnailUrl: resolved.thumbnailUrl ?? base.thumbnailUrl,
              captionTracks: resolved.captionTracks.isNotEmpty
                  ? resolved.captionTracks
                  : base.captionTracks,
              isResolved: resolved.isResolved || base.isResolved,
              error: resolved.error ?? base.error,
            ),
          );
        }
        latest = merged;

        // Did a video in the initial visible window just become playable?
        var priorityBecamePlayable = false;
        final priorityCount = priorityWindow < merged.length
            ? priorityWindow
            : merged.length;
        for (var i = 0; i < priorityCount; i++) {
          final wasPlayable =
              i < previousLatest.length && previousLatest[i].hasPlayableUrl;
          if (!wasPlayable && merged[i].hasPlayableUrl) {
            priorityBecamePlayable = true;
            break;
          }
        }

        pendingUnemitted = true;
        if (priorityBecamePlayable || emitThrottle.elapsed >= coalesceWindow) {
          state = state.copyWith(videos: merged);
          pendingUnemitted = false;
          emitThrottle.reset();
        }
      }
      // Flush the final, fully-resolved list if the last batch was coalesced.
      if (pendingUnemitted &&
          _isSessionCurrent(generation: generation, viewerId: viewerId)) {
        state = state.copyWith(videos: latest);
      }
      if (_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        unawaited(
          _snapshotCache.put(
            viewerId: viewerId,
            modeKey: mode.name,
            videos: latest,
          ),
        );
      }
      unawaited(
        _persistSqlite(
          viewerId: viewerId,
          generation: generation,
          videos: latest,
        ),
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[Feed] _loadInitial error: $e');
        debugPrint('[Feed] $st');
      }
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    state = state.copyWith(isLoadingMore: true, error: null);

    List<feedv1.FeedItem> protos;
    bool hasNext;
    if (mode == FeedMode.forYou) {
      final result = await _feedRepo.getForYouFeed(
        page: state.page,
        pageSize: _pageSize,
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      if (!result.isSuccess || result.data == null) {
        state = state.copyWith(
          isLoadingMore: false,
          error: result.error ?? 'Failed to load more',
        );
        return;
      }
      final response = result.data!;
      protos = response.items;
      hasNext = response.pagination.hasNext || (protos.length >= _pageSize);
    } else {
      final result = await _feedRepo.getFollowingFeed(
        page: state.page,
        pageSize: _pageSize,
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      if (!result.isSuccess || result.data == null) {
        state = state.copyWith(
          isLoadingMore: false,
          error: result.error ?? 'Failed to load more',
        );
        return;
      }
      final response = result.data!;
      protos = response.items;
      hasNext = response.pagination.hasNext || (protos.length >= _pageSize);
    }

    final newBase = protos.map(feedProtoToDomain).toList();
    final oldVideos = state.videos;

    if (newBase.isEmpty) {
      state = state.copyWith(
        page: state.page + 1,
        hasMore: hasNext,
        isLoadingMore: false,
      );
      return;
    }

    // Resolve creator only for videos that don't have it from proto.
    final newBaseWithCreators = await enrichFeedContentsWithCreators(
      newBase,
      _creatorResolver.resolve,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    state = state.copyWith(
      videos: [...oldVideos, ...newBaseWithCreators],
      page: state.page + 1,
      hasMore: hasNext,
      isLoadingMore: false,
    );

    final unresolvedIds = newBaseWithCreators
        .where((v) => !v.isResolved)
        .map((v) => v.heroMediaAssetId)
        .where((id) => id.isNotEmpty)
        .toList(growable: false);

    final mergedNew = <FeedContent>[];
    final resolvedList = unresolvedIds.isEmpty
        ? const <FeedContent>[]
        : await collectFinalResolvedVideos(
            _resolver
                .resolve(unresolvedIds)
                .handleError((_) => <FeedContent>[]),
          );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final resolvedById = {
      for (final video in resolvedList) video.heroMediaAssetId: video,
    };
    for (var i = 0; i < newBaseWithCreators.length; i++) {
      final base = newBaseWithCreators[i];
      final resolved = resolvedById[base.heroMediaAssetId];
      if (resolved == null) {
        mergedNew.add(base);
        continue;
      }
      mergedNew.add(
        base.copyWith(
          hlsUrl: resolved.hlsUrl ?? base.hlsUrl,
          playbackUrlSource:
              resolved.playbackUrlSource ?? base.playbackUrlSource,
          thumbnailUrl: resolved.thumbnailUrl ?? base.thumbnailUrl,
          captionTracks: resolved.captionTracks.isNotEmpty
              ? resolved.captionTracks
              : base.captionTracks,
          isResolved: resolved.isResolved || base.isResolved,
          error: resolved.error ?? base.error,
        ),
      );
    }

    if (mergedNew.length == newBaseWithCreators.length) {
      final all = [...oldVideos, ...mergedNew];
      state = state.copyWith(videos: all);
      if (_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        unawaited(
          _snapshotCache.put(
            viewerId: viewerId,
            modeKey: mode.name,
            videos: all,
          ),
        );
      }
      unawaited(
        _persistSqlite(viewerId: viewerId, generation: generation, videos: all),
      );
    }
  }

  Future<void> markNotInterested({
    required String contentId,
    feedv1.ContentType contentType = feedv1.ContentType.CONTENT_TYPE_VIDEO,
    String? reason,
  }) async {
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    // Remove from local list immediately for better UX
    state = state.copyWith(
      videos: state.videos.where((v) => v.id != contentId).toList(),
    );
    if (_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      unawaited(
        _snapshotCache.put(
          viewerId: viewerId,
          modeKey: mode.name,
          videos: state.videos,
        ),
      );
    }
    unawaited(
      _persistSqlite(
        viewerId: viewerId,
        generation: generation,
        videos: state.videos,
      ),
    );

    // Call API (fire and forget for now, as video is already removed from UI)
    if (contentId.isNotEmpty) {
      unawaited(
        _feedRepo.notInterested(
          contentType: contentType,
          contentId: contentId,
          reason: reason,
        ),
      );
    }
  }
}

/// Feed state is kept alive (no autoDispose) so when navigating away and back
/// we reuse the same list + hlsUrls and pool → instant resume like profile.
final feedFeedNotifierProvider =
    NotifierProvider.family<FeedFeedNotifier, FeedFeedState, FeedMode>(
      FeedFeedNotifier.new,
    );

/// List of [FeedContent] for the current feed mode from GetForYouFeed / GetFollowingFeed.
/// Resolves playback URLs via [VideoRepository.getPlaybackURLs]. Merges [contentInteractionOverridesProvider] for local like/bookmark/comment/share.
final feedVideosProvider =
    Provider.family<AsyncValue<List<FeedContent>>, FeedMode>((ref, mode) {
      if (kDebugMode) {
        debugPrint('[Feed] feedVideosProvider built mode=${mode.name}');
      }
      final state = ref.watch(feedFeedNotifierProvider(mode));
      final overrides = ref.watch(contentInteractionOverridesProvider);
      final presentationOverrides = ref.watch(
        contentPresentationOverridesProvider,
      );
      if (state.isLoading && state.videos.isEmpty) {
        return const AsyncValue.loading();
      }
      if (state.error != null && state.videos.isEmpty) {
        return AsyncValue.error(state.error!, StackTrace.current);
      }
      final merged = state.videos
          .map(
            (v) => v
                .mergeWith(overrides[v.contentId])
                .mergePresentation(presentationOverrides[v.contentId]),
          )
          .toList();
      return AsyncValue.data(merged);
    });

/// Total unread message count across all conversations. Use for inbox badge.
/// Clamp display to 99+ in UI.
final inboxTotalUnreadProvider = Provider.autoDispose<int>((ref) {
  final inboxState = ref.watch(inboxStateNotifierProvider);
  final currentUserId = ref.watch(authStateProvider).value?.user?.id ?? '';
  return inboxState.when(
    data: (state) => mergedInboxTotalUnreadFromState(
      state: state,
      currentUserId: currentUserId,
    ),
    loading: () => 0,
    error: (_, _) => 0,
  );
});
