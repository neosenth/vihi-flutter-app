import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:vihi/core/services/app_update_adapters.dart';
import 'package:vihi/core/services/app_update_coordinator.dart';
import 'package:vihi/core/services/app_update_models.dart';
import 'package:vihi/core/services/app_update_policy.dart';

import '../../helpers/fake_app_update.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Backend REQUIRED directive forces a mandatory store update over a patch',
    () async {
      final storeAdapter = FakeStoreUpdateAdapter(
        nextCheckResult: const StoreUpdateCheckResult(
          updateAvailability: UpdateAvailability.updateAvailable,
          immediateUpdateAllowed: true,
          flexibleUpdateAllowed: false,
          installStatus: InstallStatus.unknown,
          packageName: 'com.neosenth.vihi',
        ),
      );
      final shorebirdAdapter = FakeShorebirdUpdateAdapter(
        nextStatus: UpdateStatus.outdated,
        currentPatchNumber: 2,
      );

      final container = _createContainer(
        storeAdapter: storeAdapter,
        shorebirdAdapter: shorebirdAdapter,
        policySource: FakeAppUpdatePolicySource(
          currentConfig: const UpdatePolicyConfig.defaults().copyWith(
            updateDirective: AppUpdateDirective.required,
          ),
        ),
      );
      addTearDown(container.dispose);
      addTearDown(storeAdapter.dispose);

      final notifier = container.read(appUpdateCoordinatorProvider.notifier);
      await notifier.refresh(source: UpdateCheckSource.manualScreen);

      final state = container.read(appUpdateCoordinatorProvider);
      expect(state.resolvedDecision, AppResolvedUpdateDecision.storeMandatory);
      expect(state.playStore.blocksShorebirdActions, isTrue);
      expect(state.shorebird.actionsBlockedByPlayStore, isTrue);
      expect(shorebirdAdapter.checkCount, 0);

      await notifier.startRequiredStoreUpdate();
      expect(storeAdapter.startImmediateUpdateCount, 1);
    },
  );

  test(
    'Play Store in-progress and downloaded states beat Shorebird restart-ready',
    () async {
      final storeAdapter = FakeStoreUpdateAdapter(
        nextCheckResult: const StoreUpdateCheckResult(
          updateAvailability:
              UpdateAvailability.developerTriggeredUpdateInProgress,
          immediateUpdateAllowed: true,
          flexibleUpdateAllowed: false,
          installStatus: InstallStatus.downloading,
          packageName: 'com.neosenth.vihi',
        ),
      );
      final shorebirdAdapter = FakeShorebirdUpdateAdapter(
        currentPatchNumber: 4,
        nextPatchNumber: 5,
      );

      final container = _createContainer(
        storeAdapter: storeAdapter,
        shorebirdAdapter: shorebirdAdapter,
      );
      addTearDown(container.dispose);
      addTearDown(storeAdapter.dispose);

      final notifier = container.read(appUpdateCoordinatorProvider.notifier);
      await notifier.refresh(source: UpdateCheckSource.backgroundPrompt);

      var state = container.read(appUpdateCoordinatorProvider);
      expect(state.resolvedDecision, AppResolvedUpdateDecision.storeInProgress);
      expect(state.shorebird.status, ShorebirdChannelStatus.restartRequired);
      expect(state.shorebird.actionsBlockedByPlayStore, isTrue);

      storeAdapter.nextCheckResult = const StoreUpdateCheckResult(
        updateAvailability: UpdateAvailability.updateAvailable,
        immediateUpdateAllowed: false,
        flexibleUpdateAllowed: true,
        installStatus: InstallStatus.downloaded,
        packageName: 'com.neosenth.vihi',
      );
      await notifier.refresh(source: UpdateCheckSource.backgroundPrompt);

      state = container.read(appUpdateCoordinatorProvider);
      expect(state.resolvedDecision, AppResolvedUpdateDecision.storeDownloaded);
      expect(state.shorebird.actionsBlockedByPlayStore, isTrue);
    },
  );

  test(
    'Shorebird patch is allowed only when Play Store is already up to date',
    () async {
      final storeAdapter = FakeStoreUpdateAdapter(
        nextCheckResult: const StoreUpdateCheckResult(
          updateAvailability: UpdateAvailability.updateNotAvailable,
          immediateUpdateAllowed: false,
          flexibleUpdateAllowed: false,
          installStatus: InstallStatus.unknown,
          packageName: 'com.neosenth.vihi',
        ),
      );
      final shorebirdAdapter = FakeShorebirdUpdateAdapter(
        nextStatus: UpdateStatus.outdated,
        currentPatchNumber: 7,
      );

      final container = _createContainer(
        storeAdapter: storeAdapter,
        shorebirdAdapter: shorebirdAdapter,
      );
      addTearDown(container.dispose);
      addTearDown(storeAdapter.dispose);

      final notifier = container.read(appUpdateCoordinatorProvider.notifier);
      await notifier.refresh(source: UpdateCheckSource.manualScreen);

      final state = container.read(appUpdateCoordinatorProvider);
      expect(state.resolvedDecision, AppResolvedUpdateDecision.patchAvailable);
      expect(state.shorebird.actionsBlockedByPlayStore, isFalse);
      expect(shorebirdAdapter.checkCount, 1);
    },
  );

  test(
    'Downloaded patch is suppressed once a newer Play Store build appears',
    () async {
      final storeAdapter = FakeStoreUpdateAdapter(
        nextCheckResult: const StoreUpdateCheckResult(
          updateAvailability: UpdateAvailability.updateNotAvailable,
          immediateUpdateAllowed: false,
          flexibleUpdateAllowed: false,
          installStatus: InstallStatus.unknown,
          packageName: 'com.neosenth.vihi',
        ),
      );
      final shorebirdAdapter = FakeShorebirdUpdateAdapter(
        currentPatchNumber: 9,
        nextPatchNumber: 10,
        nextStatus: UpdateStatus.restartRequired,
      );
      final policySource = FakeAppUpdatePolicySource();

      final container = _createContainer(
        storeAdapter: storeAdapter,
        shorebirdAdapter: shorebirdAdapter,
        policySource: policySource,
      );
      addTearDown(container.dispose);
      addTearDown(storeAdapter.dispose);

      final notifier = container.read(appUpdateCoordinatorProvider.notifier);
      await notifier.refresh(source: UpdateCheckSource.manualScreen);

      var state = container.read(appUpdateCoordinatorProvider);
      expect(
        state.resolvedDecision,
        AppResolvedUpdateDecision.patchRestartReady,
      );

      storeAdapter.nextCheckResult = const StoreUpdateCheckResult(
        updateAvailability: UpdateAvailability.updateAvailable,
        immediateUpdateAllowed: true,
        flexibleUpdateAllowed: false,
        installStatus: InstallStatus.unknown,
        packageName: 'com.neosenth.vihi',
      );
      // Backend now mandates the newer store build; it supersedes the patch.
      policySource.currentConfig = const UpdatePolicyConfig.defaults().copyWith(
        updateDirective: AppUpdateDirective.required,
      );
      await notifier.refresh(source: UpdateCheckSource.backgroundPrompt);

      state = container.read(appUpdateCoordinatorProvider);
      expect(state.resolvedDecision, AppResolvedUpdateDecision.storeMandatory);
      expect(state.shorebird.status, ShorebirdChannelStatus.restartRequired);
      expect(state.shorebird.actionsBlockedByPlayStore, isTrue);
    },
  );

  test(
    'Backend OPTIONAL directive surfaces a soft (storeOptional) update',
    () async {
      final storeAdapter = FakeStoreUpdateAdapter();
      final shorebirdAdapter = FakeShorebirdUpdateAdapter();
      final container = _createContainer(
        storeAdapter: storeAdapter,
        shorebirdAdapter: shorebirdAdapter,
        policySource: FakeAppUpdatePolicySource(
          currentConfig: const UpdatePolicyConfig.defaults().copyWith(
            updateDirective: AppUpdateDirective.optional,
            storeUrl: 'https://apps.apple.com/app/id123456789',
          ),
        ),
      );
      addTearDown(container.dispose);
      addTearDown(storeAdapter.dispose);

      final notifier = container.read(appUpdateCoordinatorProvider.notifier);
      await notifier.refresh(source: UpdateCheckSource.manualScreen);

      final state = container.read(appUpdateCoordinatorProvider);
      expect(state.resolvedDecision, AppResolvedUpdateDecision.storeOptional);
      expect(state.policy.storeUrl, 'https://apps.apple.com/app/id123456789');
    },
  );

  test(
    'Policy refresh failure falls back to the current directive (sticky/cached)',
    () async {
      final storeAdapter = FakeStoreUpdateAdapter();
      final shorebirdAdapter = FakeShorebirdUpdateAdapter(
        nextStatus: UpdateStatus.outdated,
      );
      final policySource = FakeAppUpdatePolicySource(
        throwOnRefresh: true,
        currentConfig: const UpdatePolicyConfig.defaults().copyWith(
          updateDirective: AppUpdateDirective.required,
        ),
      );

      final container = _createContainer(
        storeAdapter: storeAdapter,
        shorebirdAdapter: shorebirdAdapter,
        policySource: policySource,
      );
      addTearDown(container.dispose);
      addTearDown(storeAdapter.dispose);

      final notifier = container.read(appUpdateCoordinatorProvider.notifier);
      await notifier.refresh(source: UpdateCheckSource.manualScreen);

      final state = container.read(appUpdateCoordinatorProvider);
      expect(state.policy.updateDirective, AppUpdateDirective.required);
      expect(state.resolvedDecision, AppResolvedUpdateDecision.storeMandatory);
    },
  );
}

ProviderContainer _createContainer({
  required FakeStoreUpdateAdapter storeAdapter,
  required FakeShorebirdUpdateAdapter shorebirdAdapter,
  FakeAppUpdatePolicySource? policySource,
  FakeAppRestartAdapter? restartAdapter,
}) {
  return ProviderContainer(
    overrides: [
      appUpdateClockProvider.overrideWith((ref) => DateTime.now),
      appUpdatePlatformProvider.overrideWith((ref) => TargetPlatform.android),
      appUpdateSupportsDirectPlayStoreChecksProvider.overrideWith(
        (ref) => true,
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
  );
}
