import 'package:connectrpc/connect.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/core/cache/sqlite_api_cache_service.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/features/feed/presentation/widgets/quotes_icon_badge.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';
import 'package:vihi/features/quotes/presentation/screens/quotes_hub_screen.dart';
import 'package:vihi/features/quotes/presentation/screens/received_quote_gig_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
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
  _FakeGigRepository() : super(_NoopTransport());

  gigv1.ReceivedQuoteGigState? lastReceivedFilter;
  int myQuotesCalls = 0;
  final List<int> myQuotesPageSizes = [];
  List<gigv1.Quote> placedQuotes = const [];
  int placedQuotesTotalCount = 1200;
  Duration getGigDelay = Duration.zero;

  @override
  Future<GigResult<gigv1.GetMyQuoteQuotaResponse>> getMyQuoteQuota() async {
    return GigResult.success(
      gigv1.GetMyQuoteQuotaResponse(
        quota: gigv1.QuoteQuota(remaining: 6, dailyLimit: 10, usedToday: 4),
      ),
    );
  }

  @override
  Future<GigResult<gigv1.GetMyQuotesResponse>> getMyQuotes({
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    myQuotesCalls++;
    myQuotesPageSizes.add(pageSize);
    return GigResult.success(
      gigv1.GetMyQuotesResponse(
        quotes: placedQuotes,
        pagination: commonv1.PaginationResponse(
          hasNext: false,
          totalItems: Int64(placedQuotesTotalCount),
        ),
      ),
    );
  }

  @override
  Future<GigResult<gigv1.ListMyReceivedQuoteGigsResponse>>
  listMyReceivedQuoteGigs({
    gigv1.ReceivedQuoteGigState? stateFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    lastReceivedFilter = stateFilter;
    return GigResult.success(
      gigv1.ListMyReceivedQuoteGigsResponse(
        gigs: switch (stateFilter) {
          gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_ACCEPTED => [
            _acceptedSummary,
          ],
          gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_PENDING => [
            _pendingSummary,
          ],
          gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_REJECTED => [
            _rejectedSummary,
          ],
          _ => [_pendingSummary, _acceptedSummary, _rejectedSummary],
        },
        pagination: commonv1.PaginationResponse(hasNext: false),
        pendingGigCount: 1,
        totalGigCount: Int64(3),
      ),
    );
  }

  @override
  Future<GigResult<gigv1.GetGigResponse>> getGig(String gigId) async {
    if (getGigDelay > Duration.zero) {
      await Future<void>.delayed(getGigDelay);
    }
    return GigResult.success(
      gigv1.GetGigResponse(
        gig: gigv1.Gig(
          id: gigId,
          contentId: '',
          title: localizationv1.LocalizedText(
            sourceLocale: 'en-IN',
            displayLocale: 'en-IN',
            sourceText: 'Sink Repair Job',
            displayText: 'Sink Repair Job',
          ),
          description: localizationv1.LocalizedText(
            sourceLocale: 'en-IN',
            displayLocale: 'en-IN',
            sourceText:
                'Sink Repair Job Kitchen sink pipe is leaking from the joint.',
            displayText:
                'Sink Repair Job Kitchen sink pipe is leaking from the joint.',
          ),
          locationName: 'Green Park, New Delhi',
          urgency: gigv1.GigUrgency.GIG_URGENCY_URGENT,
          createdAt: Int64(1712732400),
        ),
      ),
    );
  }

  @override
  Future<GigResult<gigv1.GetGigQuotesResponse>> getGigQuotes(
    String gigId, {
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    return GigResult.success(
      gigv1.GetGigQuotesResponse(
        quotes: [
          gigv1.Quote(
            id: 'quote-1',
            gigId: gigId,
            quoterId: 'worker-1',
            amount: Int64(800),
            currency: 'INR',
            status: gigv1.QuoteStatus.QUOTE_STATUS_PENDING,
            createdAt: Int64(1712732400),
            quoter: gigv1.UserSummary(
              userId: 'worker-1',
              username: 'rahul.sharma',
              displayName: 'Rahul Sharma',
              avatarUrl: '',
              avgRating: 4.8,
              completedGigs: 120,
            ),
          ),
        ],
        pagination: commonv1.PaginationResponse(hasNext: false),
      ),
    );
  }
}

final _pendingSummary = gigv1.ReceivedQuoteGigSummary(
  gigId: 'gig-1',
  gigTitle: 'Switchboard Repair',
  gigMediaUrl: '',
  state: gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_PENDING,
  activeQuoteCount: 12,
  bestQuoteAmount: Int64(900),
  currency: 'INR',
  latestQuoteAt: Int64(1712732400),
);

final _acceptedSummary = gigv1.ReceivedQuoteGigSummary(
  gigId: 'gig-2',
  gigTitle: 'Fan Check',
  gigMediaUrl: '',
  state: gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_ACCEPTED,
  activeQuoteCount: 4,
  bestQuoteAmount: Int64(750),
  currency: 'INR',
  latestQuoteAt: Int64(1712646000),
);

final _rejectedSummary = gigv1.ReceivedQuoteGigSummary(
  gigId: 'gig-3',
  gigTitle: 'Pipe Painting',
  gigMediaUrl: '',
  state: gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_REJECTED,
  activeQuoteCount: 2,
  bestQuoteAmount: Int64(650),
  currency: 'INR',
  latestQuoteAt: Int64(1712559600),
);

Widget _appWithRouter({
  required _FakeGigRepository repo,
  required GoRouter router,
}) {
  final database = AppDatabase.forTesting(NativeDatabase.memory());
  final cacheService = SqliteApiCacheService(database: database);
  return ProviderScope(
    overrides: [
      gigRepositoryProvider.overrideWithValue(repo),
      authStateProvider.overrideWith(_StaticAuthNotifier.new),
      appDatabaseProvider.overrideWithValue(database),
      sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    ),
  );
}

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 2),
  Duration step = const Duration(milliseconds: 50),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
    await tester.pump(step);
  }
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 2),
  Duration step = const Duration(milliseconds: 50),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition() && DateTime.now().isBefore(deadline)) {
    await tester.pump(step);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('quotes hub defaults to received tab and switches filters', (
    tester,
  ) async {
    final repo = _FakeGigRepository();
    final router = GoRouter(
      initialLocation: AppRoutes.quotesHub,
      routes: [
        GoRoute(
          path: AppRoutes.quotesHub,
          builder: (context, state) => const QuotesHubScreen(),
        ),
      ],
    );

    await tester.pumpWidget(_appWithRouter(repo: repo, router: router));
    await _pumpUntilFound(tester, find.text('Switchboard Repair'));

    expect(find.text('Quotes received'), findsOneWidget);
    expect(find.text('Not selected'), findsOneWidget);
    expect(find.text('Switchboard Repair'), findsOneWidget);
    expect(find.text('View Quotes'), findsNWidgets(2));
    expect(
      repo.lastReceivedFilter,
      isNull,
      reason: 'received tab should load the all filter by default',
    );
    expect(
      repo.myQuotesPageSizes,
      contains(1),
      reason: 'placed badge count should fetch a lightweight total on open',
    );
    expect(
      repo.myQuotesPageSizes,
      isNot(contains(20)),
      reason: 'placed tab content should stay lazy until the tab is opened',
    );
    expect(
      find.text('6/10 Left'),
      findsNothing,
      reason: 'quota pill should stay hidden on the received tab',
    );
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1K+'), findsOneWidget);

    await tester.tap(find.text('Accepted').first);
    await _pumpUntil(tester, () {
      return repo.lastReceivedFilter ==
              gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_ACCEPTED &&
          find.text('Switchboard Repair').evaluate().isEmpty;
    });

    expect(
      repo.lastReceivedFilter,
      gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_ACCEPTED,
    );
    expect(find.text('Fan Check'), findsOneWidget);
    expect(find.text('Switchboard Repair'), findsNothing);

    await tester.tap(find.text('Not selected'));
    await _pumpUntil(tester, () {
      return repo.lastReceivedFilter ==
              gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_REJECTED &&
          find.text('Fan Check').evaluate().isEmpty;
    });

    expect(
      repo.lastReceivedFilter,
      gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_REJECTED,
    );
    expect(find.text('Pipe Painting'), findsOneWidget);
    expect(find.text('Fan Check'), findsNothing);
    expect(find.text('Switchboard Repair'), findsNothing);

    await tester.tap(find.text('Quotes placed'));
    await _pumpUntilFound(tester, find.text('6/10 Left'));

    expect(repo.myQuotesPageSizes, contains(20));
    expect(
      find.text('6/10 Left'),
      findsOneWidget,
      reason: 'quota pill should appear only on the placed tab',
    );
  });

  testWidgets('feed quotes icon opens the new quotes hub route', (
    tester,
  ) async {
    final repo = _FakeGigRepository();
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const Scaffold(body: Center(child: QuotesIconBadge())),
        ),
        GoRoute(
          path: AppRoutes.quotesHub,
          builder: (context, state) =>
              const Scaffold(body: Text('quotes hub route')),
        ),
      ],
    );

    await tester.pumpWidget(_appWithRouter(repo: repo, router: router));
    await tester.pump();

    await tester.tap(find.byIcon(Iconsax.briefcase_copy));
    await _pumpUntilFound(tester, find.text('quotes hub route'));

    expect(find.text('quotes hub route'), findsOneWidget);
  });

  testWidgets(
    'placed quotes use a skeleton instead of raw gig ids while details load',
    (tester) async {
      final repo = _FakeGigRepository()
        ..placedQuotes = [
          gigv1.Quote(
            id: 'quote-placed-1',
            gigId: 'gig-abcdef123456',
            amount: Int64(1000),
            currency: 'INR',
            status: gigv1.QuoteStatus.QUOTE_STATUS_PENDING,
            createdAt: Int64(1712732400),
          ),
        ]
        ..placedQuotesTotalCount = 1
        ..getGigDelay = const Duration(milliseconds: 250);
      final router = GoRouter(
        initialLocation: AppRoutes.quotesHub,
        routes: [
          GoRoute(
            path: AppRoutes.quotesHub,
            builder: (context, state) => const QuotesHubScreen(),
          ),
        ],
      );

      await tester.pumpWidget(_appWithRouter(repo: repo, router: router));
      await _pumpUntilFound(tester, find.text('Quotes received'));

      await tester.tap(find.text('Quotes placed'));
      await tester.pump();
      await _pumpUntilFound(
        tester,
        find.byKey(
          const ValueKey('placed-quote-card-skeleton-title-quote-placed-1'),
        ),
      );

      expect(
        find.textContaining('Gig gig-'),
        findsNothing,
        reason: 'raw ids should never flash into the card title',
      );

      await tester.pump(const Duration(milliseconds: 300));
      await _pumpUntilFound(tester, find.text('Sink Repair Job'));

      expect(find.text('Sink Repair Job'), findsOneWidget);
      expect(find.byIcon(Icons.open_in_new_rounded), findsOneWidget);
    },
  );

  testWidgets('received quotes flow opens gig screen and quote detail route', (
    tester,
  ) async {
    final repo = _FakeGigRepository();
    final router = GoRouter(
      initialLocation: AppRoutes.quotesHub,
      routes: [
        GoRoute(
          path: AppRoutes.quotesHub,
          builder: (context, state) => const QuotesHubScreen(),
        ),
        GoRoute(
          path: AppRoutes.receivedQuoteGigPath,
          builder: (context, state) => ReceivedQuoteGigScreen(
            gigId: state.pathParameters['gigId'] ?? '',
          ),
        ),
        GoRoute(
          path: AppRoutes.viewQuotePath,
          builder: (context, state) =>
              Scaffold(body: Text('quote:${state.pathParameters['quoteId']}')),
        ),
      ],
    );

    await tester.pumpWidget(_appWithRouter(repo: repo, router: router));
    await _pumpUntilFound(tester, find.text('Switchboard Repair'));

    await tester.tap(find.text('View Quotes').first);
    await _pumpUntilFound(tester, find.text('Sink Repair Job'));

    expect(find.text('Sink Repair Job'), findsOneWidget);
    expect(find.text('Rahul Sharma'), findsOneWidget);
    expect(find.text('View Quote'), findsOneWidget);

    final viewQuoteButton = find.widgetWithText(FilledButton, 'View Quote');
    await tester.ensureVisible(viewQuoteButton);
    tester.widget<FilledButton>(viewQuoteButton).onPressed?.call();
    await tester.pump();
    await _pumpUntilFound(tester, find.text('quote:quote-1'));

    expect(find.text('quote:quote-1'), findsOneWidget);
  });
}
