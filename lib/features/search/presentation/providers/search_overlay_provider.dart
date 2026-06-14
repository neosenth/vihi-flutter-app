import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/search/v1/search.pbenum.dart';

import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../data/search_cache.dart';
import '../../data/repositories/search_repository.dart';
import '../../domain/entities/discover_home_data.dart';
import '../../domain/entities/discover_result_item.dart';

/// Results-only tab model for the search overlay. Deliberately separate from the
/// shared [DiscoverTab] (videos/people/topics) used by the Discover home screen:
/// "For You" is a composed view, not a content type. videos/people/topics map
/// 1:1 onto [DiscoverTab]/[SearchType]; [forYou] blends accounts + videos.
enum SearchResultsTab { forYou, videos, people, topics }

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
    this.activeTab = SearchResultsTab.forYou,
    this.recentSearches = const [],
    this.autocompleteSuggestions = const [],
    this.autocompleteLoading = false,
    this.userSuggestions = const [],
    this.userSuggestionsLoading = false,
    this.forYouAccounts = const [],
    this.forYouAccountsLoading = false,
    required this.tabCounts,
    required this.tabs,
  });

  final String query;
  final String submittedQuery;
  final DiscoverSearchMode mode;
  final SearchResultsTab activeTab;
  final List<String> recentSearches;
  final List<String> autocompleteSuggestions;
  final bool autocompleteLoading;

  /// Matching accounts shown under autocomplete/recents while typing.
  final List<DiscoverResultUser> userSuggestions;
  final bool userSuggestionsLoading;

  /// Accounts strip shown at the top of the "For You" results tab.
  final List<DiscoverResultUser> forYouAccounts;
  final bool forYouAccountsLoading;

  /// Per-type tab data + counts, keyed by the shared [DiscoverTab]. "For You"
  /// reuses the [DiscoverTab.videos] state for its videos portion.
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

  /// The videos portion of the "For You" tab is the content tab's state.
  SearchOverlayTabState get forYouVideos => tabState(DiscoverTab.videos);

  SearchOverlayState copyWith({
    String? query,
    String? submittedQuery,
    DiscoverSearchMode? mode,
    SearchResultsTab? activeTab,
    List<String>? recentSearches,
    List<String>? autocompleteSuggestions,
    bool? autocompleteLoading,
    List<DiscoverResultUser>? userSuggestions,
    bool? userSuggestionsLoading,
    List<DiscoverResultUser>? forYouAccounts,
    bool? forYouAccountsLoading,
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
      userSuggestions: userSuggestions ?? this.userSuggestions,
      userSuggestionsLoading:
          userSuggestionsLoading ?? this.userSuggestionsLoading,
      forYouAccounts: forYouAccounts ?? this.forYouAccounts,
      forYouAccountsLoading:
          forYouAccountsLoading ?? this.forYouAccountsLoading,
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

  /// Accounts shown in the For You strip and under typeahead.
  static const _accountsPageSize = 6;

  int _generation = 0;
  String _sessionSignature = '';
  // Per-session in-memory cache of typeahead account results, keyed by lowercased
  // query. Personalized account state is viewer-scoped, so this is cleared on any
  // session/viewer change (never persisted across viewers — see §5/§6 of the plan).
  final Map<String, List<DiscoverResultUser>> _userSuggestionCache = {};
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
      _userSuggestionCache.clear();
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
        userSuggestions: const [],
        userSuggestionsLoading: false,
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

  /// Fetches a few matching accounts for the typeahead view. Uses
  /// `skipAnalytics: true` so typing never pollutes popular-search analytics.
  Future<void> fetchUserSuggestions(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 2) {
      state = state.copyWith(
        userSuggestions: const [],
        userSuggestionsLoading: false,
      );
      return;
    }
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    final cacheKey = query.toLowerCase();
    final cached = _userSuggestionCache[cacheKey];
    if (cached != null) {
      state = state.copyWith(
        userSuggestions: cached,
        userSuggestionsLoading: true,
      );
    } else {
      state = state.copyWith(userSuggestionsLoading: true);
    }

    final result = await ref
        .read(searchRepositoryProvider)
        .search(
          query: query,
          page: 1,
          pageSize: _accountsPageSize,
          types: const [SearchType.SEARCH_TYPE_USERS],
          skipAnalytics: true,
        );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        userSuggestions: cached ?? const [],
        userSuggestionsLoading: false,
      );
      return;
    }

    final users = result.data!.whereType<DiscoverResultUser>().toList(
      growable: false,
    );
    _userSuggestionCache[cacheKey] = users;
    state = state.copyWith(
      userSuggestions: users,
      userSuggestionsLoading: false,
    );
  }

  Future<void> submitSearch({String? query, SearchResultsTab? tab}) async {
    final normalized = (query ?? state.query).trim();
    if (normalized.isEmpty) {
      state = state.copyWith(
        query: '',
        submittedQuery: '',
        mode: DiscoverSearchMode.suggestions,
        autocompleteSuggestions: const [],
        userSuggestions: const [],
        userSuggestionsLoading: false,
        forYouAccounts: const [],
        forYouAccountsLoading: false,
        tabCounts: SearchOverlayState._initialTabCounts(),
        tabs: SearchOverlayState._initialTabStates(),
      );
      return;
    }
    final targetTab = tab ?? SearchResultsTab.forYou;
    final shouldResetTabs = normalized != state.submittedQuery;
    final nextState = state.copyWith(
      query: normalized,
      submittedQuery: normalized,
      activeTab: targetTab,
      mode: DiscoverSearchMode.results,
      autocompleteSuggestions: const [],
      autocompleteLoading: false,
      userSuggestions: const [],
      userSuggestionsLoading: false,
      forYouAccounts: shouldResetTabs ? const [] : state.forYouAccounts,
      tabCounts: shouldResetTabs
          ? SearchOverlayState._initialTabCounts()
          : state.tabCounts,
      tabs: shouldResetTabs
          ? SearchOverlayState._initialTabStates()
          : state.tabs,
    );
    state = nextState;
    await _saveRecentSearch(normalized);
    await _loadActiveTab(replace: true, includeAllTypeSummary: true);
  }

  Future<void> setActiveTab(SearchResultsTab tab) async {
    state = state.copyWith(activeTab: tab);
    if (state.mode != DiscoverSearchMode.results ||
        state.submittedQuery.trim().isEmpty) {
      return;
    }
    if (tab == SearchResultsTab.forYou) {
      // Videos + accounts are typically already loaded from submit; only fetch
      // what's missing so re-selecting For You is cheap.
      final videos = state.tabState(DiscoverTab.videos);
      final needsVideos =
          videos.query != state.submittedQuery || videos.items.isEmpty;
      final needsAccounts =
          state.forYouAccounts.isEmpty && !state.forYouAccountsLoading;
      if (needsVideos || needsAccounts) {
        await _loadActiveTab(replace: true);
      }
      return;
    }
    final discoverTab = _discoverTabFor(tab);
    if (discoverTab == null) {
      return;
    }
    final currentTab = state.tabState(discoverTab);
    if (currentTab.query == state.submittedQuery &&
        currentTab.items.isNotEmpty) {
      return;
    }
    await _loadTabPage(tab: discoverTab, page: 1, replace: true);
  }

  Future<void> loadMoreActiveTab() async {
    if (state.mode != DiscoverSearchMode.results) {
      return;
    }
    // For You paginates its videos portion (DiscoverTab.videos).
    final discoverTab =
        _discoverTabFor(state.activeTab) ?? DiscoverTab.videos;
    final currentTab = state.tabState(discoverTab);
    if (currentTab.isLoading ||
        currentTab.isLoadingMore ||
        !currentTab.hasMore ||
        currentTab.query.trim().isEmpty) {
      return;
    }
    await _loadTabPage(
      tab: discoverTab,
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

  /// Loads the currently active results tab. For You loads its videos page and
  /// the accounts strip concurrently (§6 parallelism).
  Future<void> _loadActiveTab({
    required bool replace,
    bool includeAllTypeSummary = false,
  }) async {
    if (state.activeTab == SearchResultsTab.forYou) {
      final generation = _generation;
      final viewerId = _viewerId;
      await Future.wait<void>([
        _loadTabPage(
          tab: DiscoverTab.videos,
          page: 1,
          replace: replace,
          includeAllTypeSummary: includeAllTypeSummary,
        ),
        _fetchForYouAccounts(generation: generation, viewerId: viewerId),
      ]);
      return;
    }
    final discoverTab = _discoverTabFor(state.activeTab);
    if (discoverTab == null) {
      return;
    }
    await _loadTabPage(
      tab: discoverTab,
      page: 1,
      replace: replace,
      includeAllTypeSummary: includeAllTypeSummary,
    );
  }

  Future<void> _fetchForYouAccounts({
    required int generation,
    required String viewerId,
  }) async {
    final query = state.submittedQuery.trim();
    if (query.isEmpty ||
        !_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    state = state.copyWith(forYouAccountsLoading: true);
    final result = await ref
        .read(searchRepositoryProvider)
        .search(
          query: query,
          page: 1,
          pageSize: _accountsPageSize,
          types: const [SearchType.SEARCH_TYPE_USERS],
          // Content submit already records analytics for this query; avoid
          // double-counting from the parallel accounts fan-out.
          skipAnalytics: true,
        );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(forYouAccountsLoading: false);
      return;
    }
    final users = result.data!.whereType<DiscoverResultUser>().toList(
      growable: false,
    );
    state = state.copyWith(
      forYouAccounts: users,
      forYouAccountsLoading: false,
    );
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
    if (replace && page == 1) {
      final cached = await cacheStore.getOverlayResults(
        viewerId: viewerId,
        query: submittedQuery,
        tabKey: tab.name,
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      final cachedSnapshot = cached?.value;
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

    // distance_km + gig now arrive fully populated on each ContentResult — no
    // per-item GetFeedItem hydration (the search N+1 is gone).
    final items = result.data!.items;
    final resultPage = result.data!.page;
    final resultHasNext = result.data!.hasNext;
    final mergedItems = replace
        ? items
        : [...state.tabState(tab).items, ...items];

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
          page: resultPage,
          hasMore: resultHasNext,
        ),
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
    }

    // Commit from the freshest state (no awaits after this point) so concurrent
    // For You account updates are never clobbered.
    var nextState = state.copyWithTab(
      tab,
      (_) => SearchOverlayTabState(
        query: submittedQuery,
        items: mergedItems,
        page: resultPage,
        hasMore: resultHasNext,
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
    state = nextState;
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

  DiscoverTab? _discoverTabFor(SearchResultsTab tab) {
    switch (tab) {
      case SearchResultsTab.forYou:
        return null;
      case SearchResultsTab.videos:
        return DiscoverTab.videos;
      case SearchResultsTab.people:
        return DiscoverTab.people;
      case SearchResultsTab.topics:
        return DiscoverTab.topics;
    }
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
    // Guard against using a disposed Ref when async work outlives the provider
    // (e.g. session teardown rebuilds it mid-flight).
    if (!ref.mounted) return false;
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
