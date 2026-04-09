import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:vihi/core/l10n/locale_provider.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/core/services/app_update_adapters.dart';
import 'package:vihi/core/services/app_update_coordinator.dart';
import 'package:vihi/features/profile/presentation/providers/app_version_provider.dart';
import 'package:vihi/features/profile/presentation/screens/app_update_screen.dart';
import 'package:vihi/features/profile/presentation/screens/settings_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';

import '../../../../helpers/fake_app_update.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android update screen shows manual cooldown and download CTA', (
    tester,
  ) async {
    final playStoreAdapter = FakePlayStoreUpdateAdapter(
      nextCheckResult: const PlayStoreUpdateCheckResult(
        updateAvailability: UpdateAvailability.updateAvailable,
        flexibleUpdateAllowed: true,
        installStatus: InstallStatus.unknown,
        packageName: 'com.neosenth.vihi',
      ),
    );
    addTearDown(playStoreAdapter.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appUpdatePlatformProvider.overrideWith(
            (ref) => TargetPlatform.android,
          ),
          appUpdateSupportsDirectPlayStoreChecksProvider.overrideWith(
            (ref) => true,
          ),
          appPackageInfoAdapterProvider.overrideWith(
            (ref) => FakePackageInfoAdapter(),
          ),
          playStoreUpdateAdapterProvider.overrideWith(
            (ref) => playStoreAdapter,
          ),
          shorebirdUpdateAdapterProvider.overrideWith(
            (ref) => FakeShorebirdUpdateAdapter(
              nextStatus: UpdateStatus.upToDate,
              currentPatchNumber: 7,
            ),
          ),
        ],
        child: MaterialApp(
          home: const AppUpdateScreen(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Update'), findsOneWidget);
    expect(find.text('Update available'), findsOneWidget);
    expect(
      find.textContaining('A newer version of the app is ready'),
      findsOneWidget,
    );
    expect(find.text('Current patch: 7'), findsOneWidget);
    expect(find.textContaining('Check again in'), findsOneWidget);
    expect(find.text('Play Store'), findsNothing);
    expect(find.text('Shorebird'), findsNothing);
    expect(find.text('com.neosenth.vihi'), findsNothing);
  });

  testWidgets('iOS update screen shows placeholder and no store CTA', (
    tester,
  ) async {
    final playStoreAdapter = FakePlayStoreUpdateAdapter();
    addTearDown(playStoreAdapter.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appUpdatePlatformProvider.overrideWith((ref) => TargetPlatform.iOS),
          appPackageInfoAdapterProvider.overrideWith(
            (ref) =>
                FakePackageInfoAdapter(packageName: 'com.neosenth.vihi.ios'),
          ),
          playStoreUpdateAdapterProvider.overrideWith(
            (ref) => playStoreAdapter,
          ),
          shorebirdUpdateAdapterProvider.overrideWith(
            (ref) => FakeShorebirdUpdateAdapter(isAvailable: false),
          ),
        ],
        child: MaterialApp(
          home: const AppUpdateScreen(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.textContaining('Install new versions from the App Store'),
      findsOneWidget,
    );
    expect(find.text('Open Play Store'), findsNothing);
    expect(find.text('Shorebird'), findsNothing);
  });

  testWidgets('development builds show a friendly store-install message', (
    tester,
  ) async {
    final playStoreAdapter = FakePlayStoreUpdateAdapter();
    addTearDown(playStoreAdapter.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appUpdatePlatformProvider.overrideWith(
            (ref) => TargetPlatform.android,
          ),
          appUpdateSupportsDirectPlayStoreChecksProvider.overrideWith(
            (ref) => false,
          ),
          appPackageInfoAdapterProvider.overrideWith(
            (ref) => FakePackageInfoAdapter(),
          ),
          playStoreUpdateAdapterProvider.overrideWith(
            (ref) => playStoreAdapter,
          ),
          shorebirdUpdateAdapterProvider.overrideWith(
            (ref) => FakeShorebirdUpdateAdapter(isAvailable: false),
          ),
        ],
        child: MaterialApp(
          home: const AppUpdateScreen(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("Updates aren't available in this build"), findsOneWidget);
    expect(
      find.textContaining('Install the Play Store version'),
      findsOneWidget,
    );
    expect(find.text('Open Play Store'), findsOneWidget);
    expect(find.textContaining('PlatformException'), findsNothing);
  });

  testWidgets('settings row navigates to app update screen', (tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.settings,
      routes: [
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.appUpdate,
          builder: (context, state) =>
              const Scaffold(body: Text('Update destination')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentLocaleProvider.overrideWith((ref) => const Locale('en')),
          appVersionProvider.overrideWith((ref) async => 'v1.2.3+4'),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('App update'), findsOneWidget);
    expect(find.text('v1.2.3'), findsOneWidget);
    expect(find.text('v1.2.3+4'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('App update'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('App update'));
    await tester.pumpAndSettle();

    expect(find.text('Update destination'), findsOneWidget);
  });
}
