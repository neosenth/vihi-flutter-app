import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:vihi/core/services/app_update_adapters.dart';
import 'package:vihi/core/services/app_update_coordinator.dart';
import 'package:vihi/core/services/app_update_models.dart';
import 'package:vihi/core/services/app_update_service.dart';
import 'package:vihi/core/storage/app_update_preferences.dart';

import '../../helpers/fake_app_update.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AppUpdateService.rootContextGetter = null;
  });

  testWidgets('manual refresh is single-flight and respects cooldown', (
    tester,
  ) async {
    var now = DateTime(2026, 3, 25, 10, 0, 0);
    final checkCompleter = Completer<PlayStoreUpdateCheckResult>();
    final playStoreAdapter = FakePlayStoreUpdateAdapter(
      onCheck: () => checkCompleter.future,
    );
    final shorebirdAdapter = FakeShorebirdUpdateAdapter(
      nextStatus: UpdateStatus.upToDate,
    );
    final promptStore = MemoryAppUpdatePromptStore(() => now);
    final promptPresenter = FakeAppUpdatePromptPresenter();
    final storeLauncher = FakeExternalStoreLauncher();
    final restartAdapter = FakeAppRestartAdapter();

    final container = _createContainer(
      now: () => now,
      playStoreAdapter: playStoreAdapter,
      shorebirdAdapter: shorebirdAdapter,
      promptStore: promptStore,
      promptPresenter: promptPresenter,
      storeLauncher: storeLauncher,
      restartAdapter: restartAdapter,
    );
    addTearDown(container.dispose);
    addTearDown(playStoreAdapter.dispose);

    final notifier = container.read(appUpdateCoordinatorProvider.notifier);
    await tester.pump();

    final firstRefresh = notifier.refresh(
      source: UpdateCheckSource.manualScreen,
    );
    final secondRefresh = notifier.refresh(
      source: UpdateCheckSource.manualScreen,
    );

    expect(playStoreAdapter.checkCount, 1);

    checkCompleter.complete(
      const PlayStoreUpdateCheckResult(
        updateAvailability: UpdateAvailability.updateNotAvailable,
        flexibleUpdateAllowed: false,
        installStatus: InstallStatus.unknown,
        packageName: 'com.neosenth.vihi',
      ),
    );

    await Future.wait([firstRefresh, secondRefresh]);

    final firstState = container.read(appUpdateCoordinatorProvider);
    expect(
      firstState.nextManualCheckAllowedAt,
      now.add(const Duration(seconds: 15)),
    );

    now = now.add(const Duration(seconds: 10));
    await notifier.refresh(source: UpdateCheckSource.manualScreen);
    expect(playStoreAdapter.checkCount, 1);

    now = now.add(const Duration(seconds: 6));
    await notifier.refresh(source: UpdateCheckSource.manualScreen);
    expect(playStoreAdapter.checkCount, 2);
  });

  testWidgets(
    'background prompt respects cooldown while manual check bypasses it',
    (tester) async {
      var now = DateTime(2026, 3, 25, 11, 0, 0);
      final playStoreAdapter = FakePlayStoreUpdateAdapter(
        nextCheckResult: const PlayStoreUpdateCheckResult(
          updateAvailability: UpdateAvailability.updateAvailable,
          flexibleUpdateAllowed: true,
          installStatus: InstallStatus.unknown,
          packageName: 'com.neosenth.vihi',
        ),
      );
      final shorebirdAdapter = FakeShorebirdUpdateAdapter(
        nextStatus: UpdateStatus.upToDate,
      );
      final promptStore = MemoryAppUpdatePromptStore(() => now);
      final promptPresenter = FakeAppUpdatePromptPresenter(
        nextUpdateAvailableAction: UpdateAvailablePromptAction.remindLater,
      );
      final storeLauncher = FakeExternalStoreLauncher();
      final restartAdapter = FakeAppRestartAdapter();

      final container = _createContainer(
        now: () => now,
        playStoreAdapter: playStoreAdapter,
        shorebirdAdapter: shorebirdAdapter,
        promptStore: promptStore,
        promptPresenter: promptPresenter,
        storeLauncher: storeLauncher,
        restartAdapter: restartAdapter,
      );
      addTearDown(container.dispose);
      addTearDown(playStoreAdapter.dispose);

      BuildContext? promptContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              promptContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(promptContext, isNotNull);

      final notifier = container.read(appUpdateCoordinatorProvider.notifier);
      await tester.pump();

      await notifier.refresh(
        source: UpdateCheckSource.backgroundPrompt,
        promptContext: promptContext,
      );
      expect(promptPresenter.updatePromptCount, 1);
      expect(
        promptStore.dismissedAt.containsKey(
          AppUpdatePreferences.keyPlayStoreUpdateAvailableDismissedAt,
        ),
        isTrue,
      );

      now = now.add(const Duration(minutes: 1));
      await notifier.refresh(
        source: UpdateCheckSource.backgroundPrompt,
        promptContext: promptContext,
      );
      expect(promptPresenter.updatePromptCount, 1);

      final checkCountBeforeManual = playStoreAdapter.checkCount;
      await notifier.refresh(source: UpdateCheckSource.manualScreen);
      expect(playStoreAdapter.checkCount, checkCountBeforeManual + 1);
    },
  );

  testWidgets(
    'manual refresh treats development builds as requiring the Play Store app',
    (tester) async {
      final playStoreAdapter = FakePlayStoreUpdateAdapter();
      final shorebirdAdapter = FakeShorebirdUpdateAdapter(isAvailable: false);
      final promptStore = MemoryAppUpdatePromptStore(DateTime.now);
      final promptPresenter = FakeAppUpdatePromptPresenter();
      final storeLauncher = FakeExternalStoreLauncher();
      final restartAdapter = FakeAppRestartAdapter();

      final container = _createContainer(
        now: DateTime.now,
        playStoreAdapter: playStoreAdapter,
        shorebirdAdapter: shorebirdAdapter,
        promptStore: promptStore,
        promptPresenter: promptPresenter,
        storeLauncher: storeLauncher,
        restartAdapter: restartAdapter,
        supportsDirectPlayStoreChecks: false,
      );
      addTearDown(container.dispose);
      addTearDown(playStoreAdapter.dispose);

      final notifier = container.read(appUpdateCoordinatorProvider.notifier);
      await tester.pump();
      await notifier.refresh(source: UpdateCheckSource.manualScreen);

      final state = container.read(appUpdateCoordinatorProvider);
      expect(playStoreAdapter.checkCount, 0);
      expect(state.playStore.status, PlayStoreChannelStatus.fallbackToStore);
      expect(state.playStore.requiresStoreOwnership, isTrue);
    },
  );
}

ProviderContainer _createContainer({
  required DateTime Function() now,
  required FakePlayStoreUpdateAdapter playStoreAdapter,
  required FakeShorebirdUpdateAdapter shorebirdAdapter,
  required MemoryAppUpdatePromptStore promptStore,
  required FakeAppUpdatePromptPresenter promptPresenter,
  required FakeExternalStoreLauncher storeLauncher,
  required FakeAppRestartAdapter restartAdapter,
  bool supportsDirectPlayStoreChecks = true,
}) {
  return ProviderContainer(
    overrides: [
      appUpdateClockProvider.overrideWith((ref) => now),
      appUpdatePlatformProvider.overrideWith((ref) => TargetPlatform.android),
      appUpdateSupportsDirectPlayStoreChecksProvider.overrideWith(
        (ref) => supportsDirectPlayStoreChecks,
      ),
      appUpdateSuppressAutomaticPromptsProvider.overrideWith((ref) => false),
      appPackageInfoAdapterProvider.overrideWith(
        (ref) => FakePackageInfoAdapter(),
      ),
      playStoreUpdateAdapterProvider.overrideWith((ref) => playStoreAdapter),
      shorebirdUpdateAdapterProvider.overrideWith((ref) => shorebirdAdapter),
      appUpdatePromptStoreProvider.overrideWith((ref) => promptStore),
      appUpdatePromptPresenterProvider.overrideWith((ref) => promptPresenter),
      externalStoreLauncherProvider.overrideWith((ref) => storeLauncher),
      appRestartAdapterProvider.overrideWith((ref) => restartAdapter),
    ],
  );
}
