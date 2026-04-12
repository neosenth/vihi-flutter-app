import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/search/v1/search.pbenum.dart';

import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import '../../../video_player/domain/feed_content_mappers.dart';
import '../../data/search_cache.dart';
import '../../data/repositories/search_repository.dart';
import '../../domain/entities/content_search_result.dart';
import '../../domain/entities/discover_home_data.dart';
import '../../domain/entities/discover_result_item.dart';

class SearchOverlayTabState {
  const SearchOverlayTabState({
    this.query = '',
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  final String query;
  final List<DiscoverResultItem> items;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  SearchOverlayTabState copyWith({
    String? query,
    List<DiscoverResultItem>? items,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return SearchOverlayTabState(
      query: query ?? this.query,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

class SearchOverlayState {
  const SearchOverlayState({
    this.query = '',
    this.submittedQuery = '',
    this.mode = DiscoverSearchMode.suggestions,
    this.activeTab = DiscoverTab.videos,
    this.recentSearches = const [],
    this.autocompleteSuggestions = const [],
    this.autocompleteLoading = false,
    required this.tabCounts,
    required this.tabs,
  });

  final String query;
  final String submittedQuery;
  final DiscoverSearchMode mode;
  final DiscoverTab activeTab;
  final List<String> recentSearches;
  final List<String> autocompleteSuggestions;
  final bool autocompleteLoading;
  final Map<DiscoverTab, int> tabCounts;
  final Map<DiscoverTab, SearchOverlayTabState> tabs;

  factory SearchOverlayState.initial() {
    return SearchOverlayState(
      tabCounts: _initialTabCounts(),
      tabs: _initialTabStates(),
    );
  }

  SearchOverlayTabState tabState(DiscoverTab tab) =>
      tabs[tab] ?? const SearchOverlayTabState();

  int tabCount(DiscoverTab tab) => tabCounts[tab] ?? 0;

  SearchOverlayState copyWith({
    String? query,
    String? submittedQuery,
    DiscoverSearchMode? mode,
    DiscoverTab? activeTab,
    List<String>? recentSearches,
    List<String>? autocompleteSuggestions,
    bool? autocompleteLoading,
    Map<DiscoverTab, int>? tabCounts,
    Map<DiscoverTab, SearchOverlayTabState>? tabs,
  }) {
    return SearchOverlayState(
      query: query ?? this.query,
      submittedQuery: submittedQuery ?? this.submittedQuery,
      mode: mode ?? this.mode,
      activeTab: activeTab ?? this.activeTab,
      recentSearches: recentSearches ?? this.recentSearches,
      autocompleteSuggestions:
          autocompleteSuggestions ?? this.autocompleteSuggestions,
      autocompleteLoading: autocompleteLoading ?? this.autocompleteLoading,
      tabCounts: tabCounts ?? this.tabCounts,
      tabs: tabs ?? this.tabs,
    );
  }

  SearchOverlayState copyWithTab(
    DiscoverTab tab,
    SearchOverlayTabState Function(SearchOverlayTabState current) update,
  ) {
    final nextTabs = Map<DiscoverTab, SearchOverlayTabState>.from(tabs);
    nextTabs[tab] = update(tabState(tab));
    return copyWith(tabs: nextTabs);
  }

  static Map<DiscoverTab, SearchOverlayTabState> _initialTabStates() {
    return const {
      DiscoverTab.videos: SearchOverlayTabState(),
      DiscoverTab.people: SearchOverlayTabState(),
      DiscoverTab.topics: SearchOverlayTabState(),
    };
  }

  static Map<DiscoverTab, int> _initialTabCounts() {
    return const {
      DiscoverTab.videos: 0,
      DiscoverTab.people: 0,
      DiscoverTab.topics: 0,
    };
  }
}

class SearchOverlayNotifier extends Notifier<SearchOverlayState> {
  static const _maxRecentEntries = 10;
  static const _pageSize = 20;

  int _generation = 0;
  String _sessionSignature = '';
  final Map<String, ContentSearchResult> _videoHydrationCache = {};
  bool _hasBuilt = false;

  @override
  SearchOverlayState build() {
    final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
    final isSessionTeardownInProgress = ref.watch(
      sessionTeardownInProgressProvider,
    );
    final authState = ref.watch(authStateProvider).value;
    final viewerId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    final sessionSignature =
        '$sessionEpoch|$viewerId|${isSessionTeardownInProgress ? 1 : 0}';
    if (_hasBuilt && _sessionSignature == sessionSignature) {
      return state;
    }
    _hasBuilt = true;
    if (_sessionSignature != sessionSignature) {
      _sessionSignature = sessionSignature;
      _generation++;
      _videoHydrationCache.clear();
      unawaited(
        _loadRecentSearches(generation: _generation, viewerId: viewerId),
      );
      return SearchOverlayState.initial();
    }
    return SearchOverlayState.initial();
  }

  Future<void> updateQuery(String rawQuery) async {
    final query = rawQuery;
    var nextState = state.copyWith(
      query: query,
      mode: DiscoverSearchMode.suggestions,
    );
    if (query.trim().length < 2) {
      nextState = nextState.copyWith(
        autocompleteSuggestions: const [],
        autocompleteLoading: false,
      );
    }
    state = nextState;
  }

  Future<void> fetchAutocomplete(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 2) {
      state = state.copyWith(
        autocompleteSuggestions: const [],
        autocompleteLoading: false,
      );
      return;
    }
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    final cacheStore = ref.read(searchCacheStoreProvider);
    var hadCachedSuggestions = false;
    final cached = await cacheStore.getAutocomplete(
      viewerId: viewerId,
      query: query,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (cached != null) {
      final decoded = cached.value;
      if (decoded.isNotEmpty) {
        hadCachedSuggestions = true;
        state = state.copyWith(
          autocompleteSuggestions: decoded,
          autocompleteLoading: true,
        );
      }
    }

    state = state.copyWith(autocompleteLoading: true);
    final result = await ref
        .read(searchRepositoryProvider)
        .searchAutocomplete(query: query, limit: 10);
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        autocompleteSuggestions: hadCachedSuggestions
            ? state.autocompleteSuggestions
            : const [],
        autocompleteLoading: false,
      );
      return;
    }

    await cacheStore.putAutocomplete(
      viewerId: viewerId,
      query: query,
      suggestions: result.data!,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    state = state.copyWith(
      autocompleteSuggestions: result.data!,
      autocompleteLoading: false,
    );
  }

  Future<void> submitSearch({String? query, DiscoverTab? tab}) async {
    final normalized = (query ?? state.query).trim();
    if (normalized.isEmpty) {
      state = state.copyWith(
        query: '',
        submittedQuery: '',
        mode: DiscoverSearchMode.suggestions,
        autocompleteSuggestions: const [],
        tabCounts: SearchOverlayState._initialTabCounts(),
        tabs: SearchOverlayState._initialTabStates(),
      );
      return;
    }
    final targetTab = tab ?? state.activeTab;
    final shouldResetTabs = normalized != state.submittedQuery;
    final nextState = state.copyWith(
      query: normalized,
      submittedQuery: normalized,
      activeTab: targetTab,
      mode: DiscoverSearchMode.results,
      autocompleteSuggestions: const [],
      autocompleteLoading: false,
      tabCounts: shouldResetTabs
          ? SearchOverlayState._initialTabCounts()
          : state.tabCounts,
      tabs: shouldResetTabs
          ? SearchOverlayState._initialTabStates()
          : state.tabs,
    );
    state = nextState;
    await _saveRecentSearch(normalized);
    await _loadTabPage(
      tab: targetTab,
      page: 1,
      replace: true,
      includeAllTypeSummary: true,
    );
  }

  Future<void> setActiveTab(DiscoverTab tab) async {
    state = state.copyWith(activeTab: tab);
    if (state.mode != DiscoverSearchMode.results ||
        state.submittedQuery.trim().isEmpty) {
      return;
    }
    final currentTab = state.tabState(tab);
    if (currentTab.query == state.submittedQuery &&
        currentTab.items.isNotEmpty) {
      return;
    }
    await _loadTabPage(tab: tab, page: 1, replace: true);
  }

  Future<void> loadMoreActiveTab() async {
    if (state.mode != DiscoverSearchMode.results) {
      return;
    }
    final currentTab = state.tabState(state.activeTab);
    if (currentTab.isLoading ||
        currentTab.isLoadingMore ||
        !currentTab.hasMore ||
        currentTab.query.trim().isEmpty) {
      return;
    }
    await _loadTabPage(
      tab: state.activeTab,
      page: currentTab.page + 1,
      replace: false,
    );
  }

  Future<void> removeRecentSearch(String query) async {
    final normalized = _normalizeRecentQuery(query);
    final updated = state.recentSearches
        .where((item) => _normalizeRecentQuery(item) != normalized)
        .toList(growable: false);
    state = state.copyWith(recentSearches: updated);
    await _persistRecentSearches(updated);
  }

  Future<void> _loadTabPage({
    required DiscoverTab tab,
    required int page,
    required bool replace,
    bool includeAllTypeSummary = false,
  }) async {
    final generation = _generation;
    final viewerId = _viewerId;
    final submittedQuery = state.submittedQuery.trim();
    if (submittedQuery.isEmpty ||
        !_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    final cacheStore = ref.read(searchCacheStoreProvider);
    SearchResultsCacheSnapshot? cachedSnapshot;
    if (replace && page == 1) {
      final cached = await cacheStore.getOverlayResults(
        viewerId: viewerId,
        query: submittedQuery,
        tabKey: tab.name,
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      cachedSnapshot = cached?.value;
      if (cachedSnapshot != null) {
        final snapshot = cachedSnapshot;
        state = state
            .copyWithTab(
              tab,
              (_) => SearchOverlayTabState(
                query: submittedQuery,
                items: snapshot.items,
                page: snapshot.page,
                hasMore: snapshot.hasMore,
                isLoading: true,
                isLoadingMore: false,
                error: null,
              ),
            )
            .copyWith(
              tabCounts: {
                DiscoverTab.videos: snapshot.summary.totalContents,
                DiscoverTab.people: snapshot.summary.totalUsers,
                DiscoverTab.topics: snapshot.summary.totalHashtags,
              },
            );
      } else {
        state = state.copyWithTab(
          tab,
          (current) => current.copyWith(
            query: submittedQuery,
            isLoading: true,
            isLoadingMore: false,
            error: null,
          ),
        );
      }
    } else {
      state = state.copyWithTab(
        tab,
        (current) => current.copyWith(
          query: submittedQuery,
          isLoading: replace,
          isLoadingMore: !replace,
          error: null,
        ),
      );
    }

    final result = await ref
        .read(searchRepositoryProvider)
        .searchPage(
          query: submittedQuery,
          page: page,
          pageSize: _pageSize,
          types: [_searchTypeForTab(tab)],
          includeAllTypeSummary: includeAllTypeSummary,
        );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (!result.isSuccess || result.data == null) {
      state = state.copyWithTab(
        tab,
        (current) => current.copyWith(
          isLoading: false,
          isLoadingMore: false,
          error: result.error ?? 'Search failed',
        ),
      );
      return;
    }

    var items = result.data!.items;
    if (tab == DiscoverTab.videos) {
      items = await _hydrateVideoItems(
        items,
        generation: generation,
        viewerId: viewerId,
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
    }
    final current = state.tabState(tab);
    final mergedItems = replace ? items : [...current.items, ...items];
    var nextState = state.copyWithTab(
      tab,
      (_) => SearchOverlayTabState(
        query: submittedQuery,
        items: mergedItems,
        page: result.data!.page,
        hasMore: result.data!.hasNext,
        isLoading: false,
        isLoadingMore: false,
        error: null,
      ),
    );
    if (includeAllTypeSummary) {
      nextState = nextState.copyWith(
        tabCounts: {
          DiscoverTab.videos: result.data!.summary.totalContents,
          DiscoverTab.people: result.data!.summary.totalUsers,
          DiscoverTab.topics: result.data!.summary.totalHashtags,
        },
      );
    }
    if (replace && page == 1) {
      final summaryForCache = includeAllTypeSummary
          ? result.data!.summary
          : SearchPageSummary(
              totalUsers: state.tabCount(DiscoverTab.people),
              totalContents: state.tabCount(DiscoverTab.videos),
              totalHashtags: state.tabCount(DiscoverTab.topics),
              totalResults:
                  state.tabCount(DiscoverTab.people) +
                  state.tabCount(DiscoverTab.videos) +
                  state.tabCount(DiscoverTab.topics),
            );
      await cacheStore.putOverlayResults(
        viewerId: viewerId,
        query: submittedQuery,
        tabKey: tab.name,
        snapshot: SearchResultsCacheSnapshot(
          items: mergedItems,
          summary: summaryForCache,
          page: result.data!.page,
          hasMore: result.data!.hasNext,
        ),
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
    }
    state = nextState;
  }

  Future<List<DiscoverResultItem>> _hydrateVideoItems(
    List<DiscoverResultItem> items, {
    required int generation,
    required String viewerId,
  }) async {
    final missingIds = <String>[];
    for (final item in items) {
      if (item case DiscoverResultVideo(:final video)) {
        final contentId = video.id.trim();
        if (contentId.isNotEmpty &&
            !_videoHydrationCache.containsKey(contentId)) {
          missingIds.add(contentId);
        }
      }
    }

    if (missingIds.isNotEmpty) {
      final uniqueIds = missingIds.toSet().toList(growable: false);
      final responses = await Future.wait(
        uniqueIds.map((contentId) {
          return ref.read(feedRepositoryProvider).getFeedItem(contentId);
        }),
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return items;
      }
      for (var i = 0; i < uniqueIds.length; i++) {
        final response = responses[i];
        if (!response.isSuccess || response.data == null) {
          continue;
        }
        final feedItem = feedProtoToDomain(response.data!.item);
        _videoHydrationCache[uniqueIds[i]] = ContentSearchResult(
          id: feedItem.contentId,
          heroMediaAssetId: feedItem.heroMediaAssetId,
          userId: feedItem.creatorId,
          caption: feedItem.caption,
          thumbnailUrl: feedItem.thumbnailUrl,
          viewCount: feedItem.viewCount,
          likeCount: feedItem.likeCount,
          creatorUsername: feedItem.username,
          creatorAvatarUrl: feedItem.creatorAvatarUrl,
          publishedAtMs: 0,
          contentType: feedItem.contentType,
          visibilityState: feedItem.visibility ?? '',
          distanceKm: feedItem.distanceKm,
          gigType: feedItem.gigSummary?.gigType ?? '',
          commentCount: feedItem.commentCount,
          shareCount: feedItem.shareCount,
          bookmarkCount: feedItem.saveCount,
          isLiked: feedItem.isLiked ?? false,
          isBookmarked: feedItem.isBookmarked ?? false,
        );
      }
    }

    return items
        .map((item) {
          if (item case DiscoverResultVideo(:final video)) {
            final enriched = _videoHydrationCache[video.id.trim()];
            if (enriched == null) {
              return item;
            }
            return DiscoverResultVideo(
              video.copyWith(
                caption: enriched.caption.isNotEmpty
                    ? enriched.caption
                    : video.caption,
                thumbnailUrl: enriched.thumbnailUrl ?? video.thumbnailUrl,
                creatorUsername: enriched.creatorUsername.isNotEmpty
                    ? enriched.creatorUsername
                    : video.creatorUsername,
                creatorAvatarUrl:
                    enriched.creatorAvatarUrl ?? video.creatorAvatarUrl,
                contentType: enriched.contentType.isNotEmpty
                    ? enriched.contentType
                    : video.contentType,
                visibilityState: enriched.visibilityState.isNotEmpty
                    ? enriched.visibilityState
                    : video.visibilityState,
                distanceKm: enriched.distanceKm,
                gigType: enriched.gigType.isNotEmpty
                    ? enriched.gigType
                    : video.gigType,
                commentCount: enriched.commentCount > 0
                    ? enriched.commentCount
                    : video.commentCount,
                shareCount: enriched.shareCount > 0
                    ? enriched.shareCount
                    : video.shareCount,
                bookmarkCount: enriched.bookmarkCount > 0
                    ? enriched.bookmarkCount
                    : video.bookmarkCount,
                isLiked: enriched.isLiked,
                isBookmarked: enriched.isBookmarked,
              ),
            );
          }
          return item;
        })
        .toList(growable: false);
  }

  Future<void> _loadRecentSearches({
    required int generation,
    required String viewerId,
  }) async {
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final recent = await ref
        .read(searchCacheStoreProvider)
        .getRecentSearches(viewerId: viewerId);
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    state = state.copyWith(recentSearches: recent);
  }

  Future<void> _saveRecentSearch(String query) async {
    final normalized = _normalizeRecentQuery(query);
    if (normalized.isEmpty) {
      return;
    }
    final existing = state.recentSearches;
    final updated = <String>[query.trim()];
    for (final item in existing) {
      if (_normalizeRecentQuery(item) == normalized) {
        continue;
      }
      updated.add(item);
      if (updated.length >= _maxRecentEntries) {
        break;
      }
    }
    state = state.copyWith(recentSearches: updated);
    await _persistRecentSearches(updated);
  }

  Future<void> _persistRecentSearches(List<String> queries) async {
    final viewerId = _viewerId;
    if (viewerId.isEmpty) {
      return;
    }
    await ref
        .read(searchCacheStoreProvider)
        .putRecentSearches(viewerId: viewerId, queries: queries);
  }

  String _normalizeRecentQuery(String query) {
    return query.trim().toLowerCase();
  }

  SearchType _searchTypeForTab(DiscoverTab tab) {
    switch (tab) {
      case DiscoverTab.videos:
        return SearchType.SEARCH_TYPE_CONTENT;
      case DiscoverTab.people:
        return SearchType.SEARCH_TYPE_USERS;
      case DiscoverTab.topics:
        return SearchType.SEARCH_TYPE_HASHTAGS;
    }
  }

  String get _viewerId {
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  bool _isSessionCurrent({required int generation, required String viewerId}) {
    if (generation != _generation) return false;
    if (viewerId.isEmpty) return false;
    if (ref.read(sessionTeardownInProgressProvider)) return false;
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) return false;
    return (authState?.user?.id.trim() ?? '') == viewerId;
  }
}

final searchOverlayProvider =
    NotifierProvider<SearchOverlayNotifier, SearchOverlayState>(
      SearchOverlayNotifier.new,
    );
