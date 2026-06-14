import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/sqlite_api_cache_service.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/features/search/data/repositories/search_repository.dart';
import 'package:vihi/features/search/data/search_cache.dart';
import 'package:vihi/features/search/domain/entities/discover_home_data.dart';
import 'package:vihi/features/search/domain/entities/discover_result_item.dart';
import 'package:vihi/features/search/domain/entities/content_search_result.dart';
import 'package:vihi/features/search/domain/entities/hashtag_search_result.dart';
import 'package:vihi/features/search/domain/entities/user_search_result.dart';
import 'package:vihi/features/search/presentation/providers/search_overlay_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/search/v1/search.pbenum.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSearchRepository extends SearchRepository {
  _FakeSearchRepository() : super(_NoopTransport());

  final List<bool> includeSummaryCalls = [];

  static const _summary = SearchPageSummary(
    totalUsers: 34,
    totalContents: 1200,
    totalHashtags: 156,
    totalResults: 1390,
  );

  @override
  Future<SearchResult<SearchPage<List<DiscoverResultItem>>>> searchPage({
    required String query,
    int page = 1,
    int pageSize = 20,
    List<SearchType> types = const [],
    bool includeAllTypeSummary = false,
    bool skipAnalytics = false,
  }) async {
    includeSummaryCalls.add(includeAllTypeSummary);
    final type = types.isEmpty ? SearchType.SEARCH_TYPE_CONTENT : types.first;

    return switch (type) {
      SearchType.SEARCH_TYPE_USERS => SearchResult.success(
        const SearchPage<List<DiscoverResultItem>>(
          items: [
            DiscoverResultUser(
              UserSearchResult(
                id: 'user-1',
                username: 'savinay_kumar',
                displayName: 'Savinay Kumar',
              ),
            ),
          ],
          summary: _summary,
          page: 1,
          hasNext: false,
        ),
      ),
      SearchType.SEARCH_TYPE_HASHTAGS => SearchResult.success(
        const SearchPage<List<DiscoverResultItem>>(
          items: [
            DiscoverResultHashtag(
              HashtagSearchResult(id: 'tag-1', name: 'savinay', useCount: 156),
            ),
          ],
          summary: _summary,
          page: 1,
          hasNext: false,
        ),
      ),
      _ => SearchResult.success(
        const SearchPage<List<DiscoverResultItem>>(
          items: [],
          summary: _summary,
          page: 1,
          hasNext: false,
        ),
      ),
    };
  }

  @override
  Future<SearchResult<List<String>>> searchAutocomplete({
    required String query,
    int limit = 10,
  }) async {
    return SearchResult.success(const []);
  }
}

class _DelayedSearchRepository extends SearchRepository {
  _DelayedSearchRepository() : super(_NoopTransport());

  final List<bool> includeSummaryCalls = [];
  final Completer<SearchResult<SearchPage<List<DiscoverResultItem>>>>
  completer = Completer<SearchResult<SearchPage<List<DiscoverResultItem>>>>();

  @override
  Future<SearchResult<SearchPage<List<DiscoverResultItem>>>> searchPage({
    required String query,
    int page = 1,
    int pageSize = 20,
    List<SearchType> types = const [],
    bool includeAllTypeSummary = false,
    bool skipAnalytics = false,
  }) {
    includeSummaryCalls.add(includeAllTypeSummary);
    return completer.future;
  }

  @override
  Future<SearchResult<List<String>>> searchAutocomplete({
    required String query,
    int limit = 10,
  }) async {
    return SearchResult.success(const []);
  }
}

class _PartialSummarySearchRepository extends SearchRepository {
  _PartialSummarySearchRepository() : super(_NoopTransport());

  @override
  Future<SearchResult<SearchPage<List<DiscoverResultItem>>>> searchPage({
    required String query,
    int page = 1,
    int pageSize = 20,
    List<SearchType> types = const [],
    bool includeAllTypeSummary = false,
    bool skipAnalytics = false,
  }) async {
    final type = types.isEmpty ? SearchType.SEARCH_TYPE_CONTENT : types.first;
    final summary = includeAllTypeSummary
        ? const SearchPageSummary(
            totalUsers: 34,
            totalContents: 1200,
            totalHashtags: 156,
            totalResults: 1390,
          )
        : switch (type) {
            SearchType.SEARCH_TYPE_USERS => const SearchPageSummary(
              totalUsers: 34,
              totalContents: 0,
              totalHashtags: 0,
              totalResults: 34,
            ),
            SearchType.SEARCH_TYPE_HASHTAGS => const SearchPageSummary(
              totalUsers: 0,
              totalContents: 0,
              totalHashtags: 156,
              totalResults: 156,
            ),
            _ => const SearchPageSummary(
              totalUsers: 0,
              totalContents: 1200,
              totalHashtags: 0,
              totalResults: 1200,
            ),
          };

    return switch (type) {
      SearchType.SEARCH_TYPE_USERS => SearchResult.success(
        SearchPage<List<DiscoverResultItem>>(
          items: const [
            DiscoverResultUser(
              UserSearchResult(
                id: 'user-1',
                username: 'savinay_kumar',
                displayName: 'Savinay Kumar',
              ),
            ),
          ],
          summary: summary,
          page: 1,
          hasNext: false,
        ),
      ),
      SearchType.SEARCH_TYPE_HASHTAGS => SearchResult.success(
        SearchPage<List<DiscoverResultItem>>(
          items: const [
            DiscoverResultHashtag(
              HashtagSearchResult(id: 'tag-1', name: 'savinay', useCount: 156),
            ),
          ],
          summary: summary,
          page: 1,
          hasNext: false,
        ),
      ),
      _ => SearchResult.success(
        SearchPage<List<DiscoverResultItem>>(
          items: const [],
          summary: summary,
          page: 1,
          hasNext: false,
        ),
      ),
    };
  }

  @override
  Future<SearchResult<List<String>>> searchAutocomplete({
    required String query,
    int limit = 10,
  }) async {
    return SearchResult.success(const []);
  }
}

/// Returns both accounts (USERS) and videos (CONTENT) so the blended For You
/// composition + accounts-while-typing can be exercised. Records the
/// (type, skipAnalytics) of every call so analytics hygiene can be asserted.
class _ForYouSearchRepository extends SearchRepository {
  _ForYouSearchRepository() : super(_NoopTransport());

  final List<(SearchType, bool)> calls = [];

  static const _summary = SearchPageSummary(
    totalUsers: 12,
    totalContents: 200,
    totalHashtags: 30,
    totalResults: 242,
  );

  @override
  Future<SearchResult<SearchPage<List<DiscoverResultItem>>>> searchPage({
    required String query,
    int page = 1,
    int pageSize = 20,
    List<SearchType> types = const [],
    bool includeAllTypeSummary = false,
    bool skipAnalytics = false,
  }) async {
    final type = types.isEmpty ? SearchType.SEARCH_TYPE_CONTENT : types.first;
    calls.add((type, skipAnalytics));

    return switch (type) {
      SearchType.SEARCH_TYPE_USERS => SearchResult.success(
        const SearchPage<List<DiscoverResultItem>>(
          items: [
            DiscoverResultUser(
              UserSearchResult(
                id: 'user-1',
                username: 'rohit_plumber',
                displayName: 'Rohit',
              ),
            ),
          ],
          summary: _summary,
          page: 1,
          hasNext: false,
        ),
      ),
      _ => SearchResult.success(
        const SearchPage<List<DiscoverResultItem>>(
          items: [
            DiscoverResultVideo(
              ContentSearchResult(
                id: 'content-1',
                userId: 'user-2',
                contentType: 'gig_post',
                distanceKm: 2.5,
                gigType: 'onsite',
              ),
            ),
          ],
          summary: _summary,
          page: 1,
          hasNext: false,
        ),
      ),
    };
  }

  @override
  Future<SearchResult<List<String>>> searchAutocomplete({
    required String query,
    int limit = 10,
  }) async {
    return SearchResult.success(const []);
  }
}

class _FakeAuthStateNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    return AuthState(
      status: AuthStatus.authenticated,
      user: User(id: 'viewer-1', username: 'viewer'),
      username: 'viewer',
      onboardingCompleted: true,
    );
  }
}

void main() {
  test(
    'search overlay stores and retains per-tab counts for a query',
    () async {
      final repo = _FakeSearchRepository();
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          searchRepositoryProvider.overrideWithValue(repo),
          authStateProvider.overrideWith(_FakeAuthStateNotifier.new),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(authStateProvider.future);
      final notifier = container.read(searchOverlayProvider.notifier);
      await notifier.submitSearch(query: 'savinay', tab: SearchResultsTab.people);

      var state = container.read(searchOverlayProvider);
      expect(state.mode, DiscoverSearchMode.results);
      expect(state.activeTab, SearchResultsTab.people);
      expect(state.tabCount(DiscoverTab.videos), 1200);
      expect(state.tabCount(DiscoverTab.people), 34);
      expect(state.tabCount(DiscoverTab.topics), 156);

      await notifier.setActiveTab(SearchResultsTab.topics);

      state = container.read(searchOverlayProvider);
      expect(state.activeTab, SearchResultsTab.topics);
      expect(state.tabCount(DiscoverTab.videos), 1200);
      expect(state.tabCount(DiscoverTab.people), 34);
      expect(state.tabCount(DiscoverTab.topics), 156);
      expect(repo.includeSummaryCalls, [true, false]);
    },
  );

  test(
    'search overlay restores cached tab results and counts before revalidation finishes',
    () async {
      final repo = _DelayedSearchRepository();
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
          searchRepositoryProvider.overrideWithValue(repo),
          authStateProvider.overrideWith(_FakeAuthStateNotifier.new),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(authStateProvider.future);
      await container
          .read(searchCacheStoreProvider)
          .putOverlayResults(
            viewerId: 'viewer-1',
            query: 'savinay',
            tabKey: DiscoverTab.people.name,
            snapshot: const SearchResultsCacheSnapshot(
              items: [
                DiscoverResultUser(
                  UserSearchResult(
                    id: 'cached-user',
                    username: 'cached_user',
                    displayName: 'Cached User',
                  ),
                ),
              ],
              summary: SearchPageSummary(
                totalUsers: 7,
                totalContents: 42,
                totalHashtags: 11,
                totalResults: 60,
              ),
              page: 1,
              hasMore: false,
            ),
          );

      final notifier = container.read(searchOverlayProvider.notifier);
      final future = notifier.submitSearch(
        query: 'savinay',
        tab: SearchResultsTab.people,
      );

      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      var state = container.read(searchOverlayProvider);
      expect(
        state.tabState(DiscoverTab.people).items.single,
        isA<DiscoverResultUser>(),
      );
      expect(state.tabCount(DiscoverTab.people), 7);
      expect(state.tabCount(DiscoverTab.videos), 42);
      expect(state.tabCount(DiscoverTab.topics), 11);

      repo.completer.complete(
        SearchResult.success(
          const SearchPage<List<DiscoverResultItem>>(
            items: [
              DiscoverResultUser(
                UserSearchResult(
                  id: 'fresh-user',
                  username: 'fresh_user',
                  displayName: 'Fresh User',
                ),
              ),
            ],
            summary: SearchPageSummary(
              totalUsers: 9,
              totalContents: 77,
              totalHashtags: 22,
              totalResults: 108,
            ),
            page: 1,
            hasNext: false,
          ),
        ),
      );
      await future;

      state = container.read(searchOverlayProvider);
      final people =
          state.tabState(DiscoverTab.people).items.single as DiscoverResultUser;
      expect(people.user.id, 'fresh-user');
      expect(state.tabCount(DiscoverTab.people), 9);
      expect(state.tabCount(DiscoverTab.videos), 77);
      expect(state.tabCount(DiscoverTab.topics), 22);
      expect(repo.includeSummaryCalls, [true]);
    },
  );

  test(
    'search overlay keeps full cached counts after a later tab refresh writes a narrower summary',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final warmRepo = _PartialSummarySearchRepository();
      final warmContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
          searchRepositoryProvider.overrideWithValue(warmRepo),
          authStateProvider.overrideWith(_FakeAuthStateNotifier.new),
        ],
      );
      addTearDown(() async {
        warmContainer.dispose();
        await database.close();
      });

      await warmContainer.read(authStateProvider.future);
      final warmNotifier = warmContainer.read(searchOverlayProvider.notifier);
      await warmNotifier.submitSearch(
        query: 'savinay',
        tab: SearchResultsTab.people,
      );
      await warmNotifier.setActiveTab(SearchResultsTab.topics);

      final delayedRepo = _DelayedSearchRepository();
      final coldContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
          searchRepositoryProvider.overrideWithValue(delayedRepo),
          authStateProvider.overrideWith(_FakeAuthStateNotifier.new),
        ],
      );
      addTearDown(coldContainer.dispose);

      await coldContainer.read(authStateProvider.future);
      final coldNotifier = coldContainer.read(searchOverlayProvider.notifier);
      final future = coldNotifier.submitSearch(
        query: 'savinay',
        tab: SearchResultsTab.topics,
      );

      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final restored = coldContainer.read(searchOverlayProvider);
      expect(restored.tabCount(DiscoverTab.people), 34);
      expect(restored.tabCount(DiscoverTab.videos), 1200);
      expect(restored.tabCount(DiscoverTab.topics), 156);

      delayedRepo.completer.complete(
        SearchResult.success(
          const SearchPage<List<DiscoverResultItem>>(
            items: [
              DiscoverResultHashtag(
                HashtagSearchResult(
                  id: 'tag-1',
                  name: 'savinay',
                  useCount: 156,
                ),
              ),
            ],
            summary: SearchPageSummary(
              totalUsers: 0,
              totalContents: 0,
              totalHashtags: 156,
              totalResults: 156,
            ),
            page: 1,
            hasNext: false,
          ),
        ),
      );
      await future;
    },
  );

  test(
    'For You is the default tab and blends accounts + videos with no hydration',
    () async {
      final repo = _ForYouSearchRepository();
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          searchRepositoryProvider.overrideWithValue(repo),
          authStateProvider.overrideWith(_FakeAuthStateNotifier.new),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(authStateProvider.future);
      final notifier = container.read(searchOverlayProvider.notifier);
      // No explicit tab → must land on For You.
      await notifier.submitSearch(query: 'plumber');

      final state = container.read(searchOverlayProvider);
      expect(state.activeTab, SearchResultsTab.forYou);
      expect(state.forYouAccounts, isNotEmpty);

      final videos = state.forYouVideos.items;
      expect(videos, isNotEmpty);
      // distance_km + gig arrive directly on the result — no GetFeedItem fan-out
      // (the search N+1 is gone; feedRepository is never even read here).
      final video = (videos.first as DiscoverResultVideo).video;
      expect(video.distanceKm, 2.5);
      expect(video.gigType, 'onsite');

      // For You issues exactly one content + one users call (parallel), and the
      // content call drives analytics while the accounts fan-out skips it.
      expect(
        repo.calls.where((c) => c.$1 == SearchType.SEARCH_TYPE_CONTENT).length,
        1,
      );
      final userCalls =
          repo.calls.where((c) => c.$1 == SearchType.SEARCH_TYPE_USERS).toList();
      expect(userCalls.length, 1);
      expect(userCalls.single.$2, isTrue, reason: 'accounts call skips analytics');
    },
  );

  test('accounts-while-typing populates user suggestions without analytics',
      () async {
    final repo = _ForYouSearchRepository();
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        searchRepositoryProvider.overrideWithValue(repo),
        authStateProvider.overrideWith(_FakeAuthStateNotifier.new),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container.read(authStateProvider.future);
    final notifier = container.read(searchOverlayProvider.notifier);
    await notifier.fetchUserSuggestions('plu');

    final state = container.read(searchOverlayProvider);
    expect(state.userSuggestions, isNotEmpty);
    expect(state.userSuggestionsLoading, isFalse);
    // Typeahead must never pollute popular-search analytics.
    expect(repo.calls.single.$1, SearchType.SEARCH_TYPE_USERS);
    expect(repo.calls.single.$2, isTrue);
  });
}
