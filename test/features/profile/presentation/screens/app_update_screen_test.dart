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
import 'package:vihi/core/services/app_update_models.dart';
import 'package:vihi/core/services/app_update_policy.dart';
import 'package:vihi/features/profile/presentation/providers/app_version_provider.dart';
import 'package:vihi/features/profile/presentation/screens/app_update_screen.dart';
import 'package:vihi/features/profile/presentation/screens/settings_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';

import '../../../../helpers/fake_app_update.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Android update screen shows Play Store first when store update exists',
    (tester) async {
      final storeAdapter = FakeStoreUpdateAdapter(
        nextCheckResult: const StoreUpdateCheckResult(
          updateAvailability: UpdateAvailability.updateAvailable,
          immediateUpdateAllowed: true,
          flexibleUpdateAllowed: false,
          installStatus: InstallStatus.unknown,
          packageName: 'com.neosenth.vihi',
        ),
      );
      addTearDown(storeAdapter.dispose);

      await tester.pumpWidget(
        _wrapWithProviders(
          storeAdapter: storeAdapter,
          shorebirdAdapter: FakeShorebirdUpdateAdapter(
            nextStatus: UpdateStatus.outdated,
            currentPatchNumber: 7,
          ),
          // Backend mandates the update (server-authoritative).
          policySource: FakeAppUpdatePolicySource(
            currentConfig: const UpdatePolicyConfig.defaults().copyWith(
              updateDirective: AppUpdateDirective.required,
            ),
          ),
          child: const AppUpdateScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Required from Play Store'), findsOneWidget);
      expect(find.text('Update available'), findsOneWidget);
      expect(
        find.textContaining('store releases always stay ahead of patches'),
        findsOneWidget,
      );
      expect(find.text('Current patch: 7'), findsOneWidget);
      expect(find.text('Patch available for current version'), findsNothing);
    },
  );

  testWidgets(
    'Android update screen shows patch path only when store build is current',
    (tester) async {
      final storeAdapter = FakeStoreUpdateAdapter(
        nextCheckResult: const StoreUpdateCheckResult(
          updateAvailability: UpdateAvailability.updateNotAvailable,
          immediateUpdateAllowed: false,
          flexibleUpdateAllowed: false,
          installStatus: InstallStatus.unknown,
          packageName: 'com.neosenth.vihi',
        ),
      );
      addTearDown(storeAdapter.dispose);

      await tester.pumpWidget(
        _wrapWithProviders(
          storeAdapter: storeAdapter,
          shorebirdAdapter: FakeShorebirdUpdateAdapter(
            nextStatus: UpdateStatus.outdated,
            currentPatchNumber: 7,
          ),
          child: const AppUpdateScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Patch for current version'), findsOneWidget);
      expect(find.text('Patch available'), findsOneWidget);
      expect(
        find.textContaining('version already installed on this device'),
        findsOneWidget,
      );
      expect(find.text('Required from Play Store'), findsNothing);
    },
  );

  testWidgets(
    'Android patch restart state shows manual close wording when auto relaunch is unavailable',
    (tester) async {
      final storeAdapter = FakeStoreUpdateAdapter(
        nextCheckResult: const StoreUpdateCheckResult(
          updateAvailability: UpdateAvailability.updateNotAvailable,
          immediateUpdateAllowed: false,
          flexibleUpdateAllowed: false,
          installStatus: InstallStatus.unknown,
          packageName: 'com.neosenth.vihi',
        ),
      );
      addTearDown(storeAdapter.dispose);

      await tester.pumpWidget(
        _wrapWithProviders(
          storeAdapter: storeAdapter,
          shorebirdAdapter: FakeShorebirdUpdateAdapter(
            currentPatchNumber: 7,
            nextPatchNumber: 8,
            nextStatus: UpdateStatus.restartRequired,
          ),
          restartAdapter: FakeAppRestartAdapter(
            patchRelaunchMode: AppPatchRelaunchMode.manual,
          ),
          child: const AppUpdateScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Patch for current version'), findsOneWidget);
      expect(find.text('Update ready'), findsOneWidget);
      expect(
        find.text('Update downloaded. Close and reopen the app to apply it.'),
        findsOneWidget,
      );
      expect(find.text('Close app to apply'), findsOneWidget);
      expect(find.text('Restart Now'), findsNothing);
    },
  );

  testWidgets('iOS update screen shows placeholder and no Play Store CTA', (
    tester,
  ) async {
    final storeAdapter = FakeStoreUpdateAdapter();
    addTearDown(storeAdapter.dispose);

    await tester.pumpWidget(
      _wrapWithProviders(
        platform: TargetPlatform.iOS,
        storeAdapter: storeAdapter,
        shorebirdAdapter: FakeShorebirdUpdateAdapter(isAvailable: false),
        child: const AppUpdateScreen(),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.textContaining('Install new versions from the App Store'),
      findsOneWidget,
    );
    expect(find.text('Open Play Store'), findsNothing);
    expect(find.text('Required from Play Store'), findsNothing);
  });

  testWidgets('development builds show a friendly Play Store install message', (
    tester,
  ) async {
    final storeAdapter = FakeStoreUpdateAdapter();
    addTearDown(storeAdapter.dispose);

    await tester.pumpWidget(
      _wrapWithProviders(
        supportsDirectPlayStoreChecks: false,
        storeAdapter: storeAdapter,
        shorebirdAdapter: FakeShorebirdUpdateAdapter(isAvailable: false),
        child: const AppUpdateScreen(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("Updates aren't available in this build"), findsOneWidget);
    expect(
      find.textContaining('Install the Play Store version'),
      findsOneWidget,
    );
    expect(find.text('Open Play Store'), findsOneWidget);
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
          currentLocaleProvider.overrideWith((ref) => const Locale('en', 'IN')),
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

Widget _wrapWithProviders({
  required FakeStoreUpdateAdapter storeAdapter,
  required FakeShorebirdUpdateAdapter shorebirdAdapter,
  required Widget child,
  TargetPlatform platform = TargetPlatform.android,
  bool supportsDirectPlayStoreChecks = true,
  FakeAppRestartAdapter? restartAdapter,
  FakeAppUpdatePolicySource? policySource,
}) {
  return ProviderScope(
    overrides: [
      appUpdatePlatformProvider.overrideWith((ref) => platform),
      appUpdateSupportsDirectPlayStoreChecksProvider.overrideWith(
        (ref) => supportsDirectPlayStoreChecks,
      ),
      appUpdateSuppressAutomaticPromptsProvider.overrideWith((ref) => true),
      appPackageInfoAdapterProvider.overrideWith(
        (ref) => FakePackageInfoAdapter(),
      ),
      storeUpdateAdapterProvider.overrideWith((ref) => storeAdapter),
      shorebirdUpdateAdapterProvider.overrideWith((ref) => shorebirdAdapter),
      appUpdatePolicySourceProvider.overrideWith(
        (ref) => policySource ?? FakeAppUpdatePolicySource(),
      ),
      appRestartAdapterProvider.overrideWith(
        (ref) => restartAdapter ?? FakeAppRestartAdapter(),
      ),
    ],
    child: MaterialApp(
      home: child,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}
