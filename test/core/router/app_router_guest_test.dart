import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/router/app_router.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/auth/presentation/screens/splash_screen.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi/features/location/presentation/providers/active_location_provider.dart';
import 'package:vihi/features/location/presentation/screens/select_city_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/main.dart' as app_main;
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

/// A guest who opted into "Browse without logging in".
class _GuestAuthNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async =>
      const AuthState(status: AuthStatus.guest);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUp(() {
    // NOTE: no active location is seeded — the guest must hit the city-pick gate.
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets(
    'a guest with no location is unlocked to browse and routed to select-city '
    '(not bounced to splash/login)',
    (tester) async {
      await tester.pumpWidget(_buildRouterHarness(database));
      await _pumpThroughSplash(tester);

      // The guest unlock worked: NOT redirected back to the splash, and the
      // guest branch's one-time city-pick gate landed them on select-city.
      expect(find.byType(SelectCityScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    },
  );
}

Future<void> _pumpThroughSplash(WidgetTester tester) async {
  await tester.pump(); // build splash, start auth bootstrap + guest warm
  await tester.pump(const Duration(milliseconds: 100)); // auth + warm resolve
  await tester.pump(const Duration(seconds: 3)); // min dwell elapses
  await tester.pump(const Duration(seconds: 1)); // exit dissolve completes
  await tester.pumpAndSettle(); // navigation + destination settle
}

Widget _buildRouterHarness(AppDatabase database) {
  return ProviderScope(
    overrides: [
      app_main.initialAuthStatusProvider.overrideWithValue(AuthStatus.guest),
      authStateProvider.overrideWith(_GuestAuthNotifier.new),
      appDatabaseProvider.overrideWithValue(database),
      // The splash warms Home for guests too — stub those reads so the warm
      // resolves instantly with no real network (else pending timers break the
      // post-splash pumpAndSettle).
      serviceCategoriesProvider.overrideWith(
        (ref) => const <bookingv1.ServiceCategory>[],
      ),
      topProsProvider.overrideWith((ref) => const <bookingv1.HomeProCard>[]),
      homeTakesProvider.overrideWith((ref) => const <feedv1.FeedItem>[]),
      homeBannersProvider.overrideWith(
        (ref) => bookingv1.ListHomeBannersResponse(),
      ),
      // Served-area city cards (select-city) — empty, no network.
      servedAreasProvider.overrideWith(
        (ref) async => const <userv1.ServedArea>[],
      ),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final router = ref.watch(appRouterProvider);
        return MaterialApp.router(
          theme: AppTheme.lightTheme(const Locale('en', 'IN')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        );
      },
    ),
  );
}
