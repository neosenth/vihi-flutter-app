import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:drift/native.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/sqlite_api_cache_service.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';
import 'package:vihi/features/gig/presentation/providers/gig_providers.dart';
import 'package:vihi/features/quotes/data/quotes_cache.dart';
import 'package:vihi/features/quotes/presentation/providers/quotes_hub_providers.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as commonv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/user/v1/user.pb.dart';

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StaticAuthNotifier extends AuthStateNotifier {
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

class _FakeGigRepository extends GigRepository {
  _FakeGigRepository()
    : receivedCompleter =
          Completer<GigResult<gigv1.ListMyReceivedQuoteGigsResponse>>(),
      myQuotesCompleter = Completer<GigResult<gigv1.GetMyQuotesResponse>>(),
      super(_NoopTransport());

  final Completer<GigResult<gigv1.ListMyReceivedQuoteGigsResponse>>
  receivedCompleter;
  final Completer<GigResult<gigv1.GetMyQuotesResponse>> myQuotesCompleter;
  int receivedCalls = 0;
  int myQuotesCalls = 0;

  @override
  Future<GigResult<gigv1.ListMyReceivedQuoteGigsResponse>>
  listMyReceivedQuoteGigs({
    gigv1.ReceivedQuoteGigState? stateFilter,
    int page = 1,
    int pageSize = 20,
  }) {
    receivedCalls++;
    return receivedCompleter.future;
  }

  @override
  Future<GigResult<gigv1.GetMyQuotesResponse>> getMyQuotes({
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) {
    myQuotesCalls++;
    return myQuotesCompleter.future;
  }
}

Future<void> _drain() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(const Duration(milliseconds: 10));
}

Future<void> _waitUntil(bool Function() condition) async {
  for (var i = 0; i < 100; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('timed out waiting for condition');
}

void main() {
  test(
    'received quote gigs hydrate from cache and keep stale list visible while revalidating',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final repo = _FakeGigRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(_StaticAuthNotifier.new),
          gigRepositoryProvider.overrideWithValue(repo),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container
          .read(quotesCacheProvider)
          .putReceivedQuoteGigs(
            viewerId: 'viewer-1',
            filterKey: QuotesHubReceivedFilter.all.name,
            snapshot: ReceivedQuoteGigsCacheSnapshot(
              gigs: [
                gigv1.ReceivedQuoteGigSummary(
                  gigId: 'cached-gig',
                  gigTitle: 'Cached switchboard repair',
                  state: gigv1
                      .ReceivedQuoteGigState
                      .RECEIVED_QUOTE_GIG_STATE_PENDING,
                  latestQuoteAt: Int64(100),
                ),
              ],
              totalGigCount: 1,
              pendingGigCount: 1,
              page: 2,
              hasMore: true,
            ),
          );

      final sub = container.listen(receivedQuoteGigsProvider, (prev, next) {});
      addTearDown(sub.close);

      await _drain();

      var state = container.read(receivedQuoteGigsProvider);
      expect(state.gigs.single.gigId, 'cached-gig');
      expect(state.isRefreshing, isTrue);
      expect(state.isLoading, isFalse);

      repo.receivedCompleter.complete(
        GigResult.success(
          gigv1.ListMyReceivedQuoteGigsResponse(
            gigs: [
              gigv1.ReceivedQuoteGigSummary(
                gigId: 'fresh-gig',
                gigTitle: 'Fresh fan repair',
                state: gigv1
                    .ReceivedQuoteGigState
                    .RECEIVED_QUOTE_GIG_STATE_ACCEPTED,
                latestQuoteAt: Int64(200),
              ),
            ],
            pagination: commonv1.PaginationResponse(hasNext: false),
            totalGigCount: Int64(1),
            pendingGigCount: 0,
          ),
        ),
      );

      await _drain();

      state = container.read(receivedQuoteGigsProvider);
      expect(state.gigs.single.gigId, 'fresh-gig');
      expect(state.isRefreshing, isFalse);
      expect(state.totalGigCount, 1);
      expect(state.pendingGigCount, 0);
    },
  );

  test(
    'placed quotes hydrate from cache and revalidate without blanking the list',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final repo = _FakeGigRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(_StaticAuthNotifier.new),
          gigRepositoryProvider.overrideWithValue(repo),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container
          .read(quotesCacheProvider)
          .putPlacedQuotes(
            viewerId: 'viewer-1',
            snapshot: PlacedQuotesCacheSnapshot(
              quotes: [
                gigv1.Quote(
                  id: 'cached-quote',
                  gigId: 'gig-1',
                  createdAt: Int64(100),
                  status: gigv1.QuoteStatus.QUOTE_STATUS_PENDING,
                ),
              ],
              totalCount: 3,
              page: 2,
              hasMore: true,
            ),
          );

      final sub = container.listen(myQuotesProvider, (prev, next) {});
      addTearDown(sub.close);

      await _drain();

      var state = container.read(myQuotesProvider);
      expect(state.allQuotes.single.id, 'cached-quote');
      expect(state.totalCount, 3);
      expect(state.isRefreshing, isTrue);
      expect(state.isLoading, isFalse);

      repo.myQuotesCompleter.complete(
        GigResult.success(
          gigv1.GetMyQuotesResponse(
            quotes: [
              gigv1.Quote(
                id: 'fresh-quote',
                gigId: 'gig-2',
                createdAt: Int64(200),
                status: gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED,
              ),
            ],
            pagination: commonv1.PaginationResponse(
              hasNext: false,
              totalItems: Int64(4),
            ),
          ),
        ),
      );

      await _drain();

      state = container.read(myQuotesProvider);
      expect(state.allQuotes.single.id, 'fresh-quote');
      expect(state.totalCount, 4);
      expect(state.isRefreshing, isFalse);
    },
  );

  test(
    'received quote gigs overwrite stale cache when refresh returns empty',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final repo = _FakeGigRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(_StaticAuthNotifier.new),
          gigRepositoryProvider.overrideWithValue(repo),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container
          .read(quotesCacheProvider)
          .putReceivedQuoteGigs(
            viewerId: 'viewer-1',
            filterKey: QuotesHubReceivedFilter.all.name,
            snapshot: ReceivedQuoteGigsCacheSnapshot(
              gigs: [
                gigv1.ReceivedQuoteGigSummary(
                  gigId: 'cached-gig',
                  gigTitle: 'Cached gig',
                  latestQuoteAt: Int64(10),
                ),
              ],
              totalGigCount: 1,
              pendingGigCount: 1,
              page: 2,
              hasMore: false,
            ),
          );

      final sub = container.listen(receivedQuoteGigsProvider, (prev, next) {});
      addTearDown(sub.close);
      await _drain();

      repo.receivedCompleter.complete(
        GigResult.success(
          gigv1.ListMyReceivedQuoteGigsResponse(
            gigs: const [],
            pagination: commonv1.PaginationResponse(hasNext: false),
            totalGigCount: Int64(0),
            pendingGigCount: 0,
          ),
        ),
      );
      await _drain();

      final cached = await container
          .read(quotesCacheProvider)
          .getReceivedQuoteGigs(
            viewerId: 'viewer-1',
            filterKey: QuotesHubReceivedFilter.all.name,
          );
      expect(cached, isNotNull);
      expect(cached!.value.gigs, isEmpty);
      expect(cached.value.totalGigCount, 0);
    },
  );

  test(
    'placed quotes overwrite stale cache when refresh returns empty',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final repo = _FakeGigRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(_StaticAuthNotifier.new),
          gigRepositoryProvider.overrideWithValue(repo),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container
          .read(quotesCacheProvider)
          .putPlacedQuotes(
            viewerId: 'viewer-1',
            snapshot: PlacedQuotesCacheSnapshot(
              quotes: [
                gigv1.Quote(
                  id: 'cached-quote',
                  gigId: 'gig-1',
                  createdAt: Int64(100),
                  status: gigv1.QuoteStatus.QUOTE_STATUS_PENDING,
                ),
              ],
              totalCount: 1,
              page: 2,
              hasMore: false,
            ),
          );

      final sub = container.listen(myQuotesProvider, (prev, next) {});
      addTearDown(sub.close);
      await _drain();

      repo.myQuotesCompleter.complete(
        GigResult.success(
          gigv1.GetMyQuotesResponse(
            quotes: const [],
            pagination: commonv1.PaginationResponse(
              hasNext: false,
              totalItems: Int64(0),
            ),
          ),
        ),
      );
      await _drain();

      final cached = await container
          .read(quotesCacheProvider)
          .getPlacedQuotes(viewerId: 'viewer-1');
      expect(cached, isNotNull);
      expect(cached!.value.quotes, isEmpty);
      expect(cached.value.totalCount, 0);
    },
  );

  test(
    'received quote gigs ignores pending bootstrap load after provider disposal',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final repo = _FakeGigRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(_StaticAuthNotifier.new),
          gigRepositoryProvider.overrideWithValue(repo),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
        ],
      );

      final sub = container.listen(receivedQuoteGigsProvider, (prev, next) {});
      await _waitUntil(() => repo.receivedCalls == 1);

      sub.close();
      container.dispose();

      repo.receivedCompleter.complete(
        GigResult.success(
          gigv1.ListMyReceivedQuoteGigsResponse(
            gigs: [
              gigv1.ReceivedQuoteGigSummary(
                gigId: 'late-gig',
                latestQuoteAt: Int64(100),
              ),
            ],
            pagination: commonv1.PaginationResponse(hasNext: false),
            totalGigCount: Int64(1),
            pendingGigCount: 1,
          ),
        ),
      );

      await _drain();
      await database.close();
    },
  );
}
