import 'package:connectrpc/connect.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/features/search/data/repositories/search_repository.dart';
import 'package:vihi/features/search/domain/entities/discover_home_data.dart';
import 'package:vihi/features/search/domain/entities/discover_result_item.dart';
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
      await notifier.submitSearch(query: 'savinay', tab: DiscoverTab.people);

      var state = container.read(searchOverlayProvider);
      expect(state.mode, DiscoverSearchMode.results);
      expect(state.activeTab, DiscoverTab.people);
      expect(state.tabCount(DiscoverTab.videos), 1200);
      expect(state.tabCount(DiscoverTab.people), 34);
      expect(state.tabCount(DiscoverTab.topics), 156);

      await notifier.setActiveTab(DiscoverTab.topics);

      state = container.read(searchOverlayProvider);
      expect(state.activeTab, DiscoverTab.topics);
      expect(state.tabCount(DiscoverTab.videos), 1200);
      expect(state.tabCount(DiscoverTab.people), 34);
      expect(state.tabCount(DiscoverTab.topics), 156);
      expect(repo.includeSummaryCalls, [true, false]);
    },
  );
}
