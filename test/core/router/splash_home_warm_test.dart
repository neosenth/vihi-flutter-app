import 'package:connectrpc/connect.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/auth/presentation/screens/splash_screen.dart';
import 'package:vihi/features/catalog/data/repositories/catalog_repository.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi/features/feed/data/repositories/feed_repository.dart';
import 'package:vihi/features/location/data/active_location_repository.dart';
import 'package:vihi/features/location/presentation/providers/active_location_provider.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/user/v1/user.pb.dart';

/// Verifies the splash's Home-provider warm-up (see [SplashScreen]): on the
/// authenticated branch the splash kicks off the Home data fetches during its
/// dwell and holds them alive so Home renders populated immediately after the
/// dissolve — proven here end-to-end with the REAL splash + REAL providers,
/// backed by counting fake repositories.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late _CountingCatalogRepo catalogRepo;
  late _CountingFeedRepo feedRepo;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    catalogRepo = _CountingCatalogRepo();
    feedRepo = _CountingFeedRepo();
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets(
    'authenticated splash warms Home providers: lands populated, single fetch, no leak',
    (tester) async {
      final router = _router();
      await tester.pumpWidget(
        _harness(router, database, catalogRepo, feedRepo),
      );

      // Drive past the opening Spotlight splash (min ~2.5s dwell + ~0.6s
      // dissolve), exactly like the first-use routing test does.
      await tester.pump(); // build splash, start auth bootstrap + warm
      await tester.pump(const Duration(milliseconds: 100)); // warm fetches land
      await tester.pump(const Duration(seconds: 3)); // min dwell elapses
      await tester.pump(const Duration(seconds: 1)); // exit dissolve completes
      await tester.pumpAndSettle(); // navigate to Home + settle

      // The splash has handed off; Home is on screen.
      expect(find.byType(SplashScreen), findsNothing);

      // Home shows REAL content right after the dissolve — every provider is in
      // a data state, not a loading skeleton.
      expect(find.text('categories:data'), findsOneWidget);
      expect(find.text('pros:data'), findsOneWidget);
      expect(find.text('takes:data'), findsOneWidget);
      expect(find.text('banners:data'), findsOneWidget);

      // The warmed state was reused across the splash→Home hand-off: the
      // location-independent providers each fetched EXACTLY once (no
      // double-fetch from warming then re-watching on Home).
      expect(catalogRepo.categories, 1);
      expect(catalogRepo.banners, 1);
      expect(feedRepo.takes, 1);
      // topPros watches the active location, which resolves async; it may
      // legitimately rebuild once when the location lands (same as on Home
      // today). It must never be more than that — warming adds no extra fetch.
      expect(catalogRepo.topPros, greaterThanOrEqualTo(1));
      expect(catalogRepo.topPros, lessThanOrEqualTo(2));

      // No leaked warm subscription: once Home stops watching, the autoDispose
      // providers tear down, so a fresh mount refetches. Were the splash's warm
      // subs leaked, the providers would stay alive and NOT refetch.
      router.go('/leak-probe');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50)); // let autoDispose run

      router.go(AppRoutes.home);
      await tester.pumpAndSettle();

      expect(find.text('categories:data'), findsOneWidget);
      expect(
        catalogRepo.categories,
        2,
        reason: 'refetch on re-mount ⇒ warmed state was disposed, not leaked',
      );
    },
  );
}

GoRouter _router() => GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, _) => const SplashScreen(),
    ),
    // Stand-in for Home: the real route the splash targets, but a lightweight
    // consumer that watches the same four providers (so this test stays focused
    // on the warm/hand-off, free of Home's heavy unrelated dependencies).
    GoRoute(
      path: AppRoutes.home,
      builder: (_, _) => const _FakeHome(),
    ),
    GoRoute(
      path: '/leak-probe',
      builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
    ),
  ],
);

Widget _harness(
  GoRouter router,
  AppDatabase database,
  CatalogRepository catalog,
  FeedRepository feed,
) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith(_AuthenticatedAuthStateNotifier.new),
      activeLocationProvider.overrideWith(_FixedLocationNotifier.new),
      catalogRepositoryProvider.overrideWithValue(catalog),
      feedRepositoryProvider.overrideWithValue(feed),
      appDatabaseProvider.overrideWithValue(database),
    ],
    child: MaterialApp.router(
      theme: AppTheme.lightTheme(const Locale('en', 'IN')),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

/// Watches the four warmed Home providers and renders a `name:state` marker for
/// each so the test can assert "data" (populated) vs "loading" (skeleton).
class _FakeHome extends ConsumerWidget {
  const _FakeHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String tag(String name, AsyncValue<Object?> v) => v.hasValue
        ? '$name:data'
        : (v.hasError ? '$name:error' : '$name:loading');
    return Scaffold(
      body: Column(
        children: [
          Text(tag('categories', ref.watch(serviceCategoriesProvider))),
          Text(tag('pros', ref.watch(topProsProvider))),
          Text(tag('takes', ref.watch(homeTakesProvider))),
          Text(tag('banners', ref.watch(homeBannersProvider))),
        ],
      ),
    );
  }
}

class _AuthenticatedAuthStateNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async => AuthState(
    status: AuthStatus.authenticated,
    onboardingCompleted: true,
    user: User(id: 'user-1', username: 'suresh', firstName: 'Suresh'),
    username: 'suresh',
    displayName: 'Suresh Paul',
  );
}

class _FixedLocationNotifier extends ActiveLocationNotifier {
  @override
  Future<ActiveLocationState> build() async => const ActiveLocationState(
    choiceSeen: true,
    active: ActiveLocation(
      city: 'Bengaluru',
      displayLabel: 'Bengaluru',
      lat: 12.9716,
      lng: 77.5946,
    ),
  );
}

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Catalog repository that records how many times each warmed read is invoked.
class _CountingCatalogRepo extends CatalogRepository {
  _CountingCatalogRepo() : super(_NoopTransport());

  int categories = 0;
  int topPros = 0;
  int banners = 0;

  @override
  Future<CatalogResult<List<bookingv1.ServiceCategory>>>
  listCategories() async {
    categories++;
    // Empty parent_id ⇒ survives serviceCategoriesProvider's top-level filter.
    return CatalogResult.success([bookingv1.ServiceCategory()]);
  }

  @override
  Future<CatalogResult<List<bookingv1.HomeProCard>>> listTopPros({
    double lat = 0,
    double lng = 0,
    int radiusKm = 0,
    int limit = 0,
  }) async {
    topPros++;
    return CatalogResult.success([bookingv1.HomeProCard()]);
  }

  @override
  Future<CatalogResult<bookingv1.ListHomeBannersResponse>>
  listHomeBanners() async {
    banners++;
    return CatalogResult.success(bookingv1.ListHomeBannersResponse());
  }
}

class _CountingFeedRepo extends FeedRepository {
  _CountingFeedRepo() : super(_NoopTransport());

  int takes = 0;

  @override
  Future<FeedResult<feedv1.GetWatchProsFeedResponse>> getWatchProsFeed({
    int page = 1,
    int pageSize = 12,
    feedv1.Location? userLocation,
  }) async {
    takes++;
    return FeedResult.success(feedv1.GetWatchProsFeedResponse());
  }
}
