import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:vihi/core/services/app_update_adapters.dart';
import 'package:vihi/core/services/app_update_models.dart';
import 'package:vihi/core/services/app_update_policy.dart';

class FakePackageInfoAdapter implements AppPackageInfoAdapter {
  FakePackageInfoAdapter({
    this.version = '1.0.15',
    this.buildNumber = '15',
    this.packageName = 'com.neosenth.vihi',
  });

  final String version;
  final String buildNumber;
  final String packageName;

  @override
  Future<AppPackageInfoData> load() async {
    return AppPackageInfoData(
      version: version,
      buildNumber: buildNumber,
      packageName: packageName,
    );
  }
}

class FakeStoreUpdateAdapter implements StoreUpdateAdapter {
  FakeStoreUpdateAdapter({
    StoreUpdateCheckResult? nextCheckResult,
    this.onCheck,
    this.onStartImmediateUpdate,
    this.onStartFlexibleUpdate,
    this.onCompleteFlexibleUpdate,
  }) : nextCheckResult =
           nextCheckResult ??
           const StoreUpdateCheckResult(
             updateAvailability: UpdateAvailability.updateNotAvailable,
             immediateUpdateAllowed: false,
             flexibleUpdateAllowed: false,
             installStatus: InstallStatus.unknown,
             packageName: 'com.neosenth.vihi',
           );

  final StreamController<InstallStatus> installStatusController =
      StreamController<InstallStatus>.broadcast();
  final Future<StoreUpdateCheckResult> Function()? onCheck;
  final Future<AppUpdateResult> Function()? onStartImmediateUpdate;
  final Future<AppUpdateResult> Function()? onStartFlexibleUpdate;
  final Future<void> Function()? onCompleteFlexibleUpdate;

  StoreUpdateCheckResult nextCheckResult;
  int checkCount = 0;
  int startImmediateUpdateCount = 0;
  int startFlexibleUpdateCount = 0;
  int completeFlexibleUpdateCount = 0;

  @override
  Stream<InstallStatus> get installStatusStream =>
      installStatusController.stream;

  @override
  Future<StoreUpdateCheckResult> checkForUpdate() async {
    checkCount += 1;
    if (onCheck != null) {
      return onCheck!();
    }
    return nextCheckResult;
  }

  @override
  Future<void> completeFlexibleUpdate() async {
    completeFlexibleUpdateCount += 1;
    if (onCompleteFlexibleUpdate != null) {
      return onCompleteFlexibleUpdate!();
    }
  }

  @override
  Future<AppUpdateResult> startFlexibleUpdate() async {
    startFlexibleUpdateCount += 1;
    if (onStartFlexibleUpdate != null) {
      return onStartFlexibleUpdate!();
    }
    return AppUpdateResult.success;
  }

  @override
  Future<AppUpdateResult> startImmediateUpdate() async {
    startImmediateUpdateCount += 1;
    if (onStartImmediateUpdate != null) {
      return onStartImmediateUpdate!();
    }
    return AppUpdateResult.success;
  }

  void emitInstallStatus(InstallStatus status) {
    installStatusController.add(status);
  }

  Future<void> dispose() async {
    await installStatusController.close();
  }
}

class FakeShorebirdUpdateAdapter implements ShorebirdUpdateAdapter {
  FakeShorebirdUpdateAdapter({
    this.isAvailable = true,
    this.currentPatchNumber,
    this.nextPatchNumber,
    this.nextStatus = UpdateStatus.upToDate,
    this.onDownload,
  });

  @override
  bool isAvailable;

  int? currentPatchNumber;
  int? nextPatchNumber;
  UpdateStatus nextStatus;
  final Future<void> Function()? onDownload;
  int checkCount = 0;
  int downloadCount = 0;
  UpdateTrack? lastCheckedTrack;
  UpdateTrack? lastDownloadedTrack;

  @override
  Future<UpdateStatus> checkForUpdate({UpdateTrack? track}) async {
    checkCount += 1;
    lastCheckedTrack = track;
    return nextStatus;
  }

  @override
  Future<void> downloadUpdate({UpdateTrack? track}) async {
    downloadCount += 1;
    lastDownloadedTrack = track;
    nextPatchNumber ??= (currentPatchNumber ?? 0) + 1;
    if (onDownload != null) {
      return onDownload!();
    }
  }

  @override
  Future<int?> readCurrentPatchNumber() async => currentPatchNumber;

  @override
  Future<int?> readNextPatchNumber() async => nextPatchNumber;
}

class FakeAppUpdatePolicySource implements AppUpdatePolicySource {
  FakeAppUpdatePolicySource({
    this.currentConfig = const UpdatePolicyConfig.defaults(),
    this.throwOnPrime = false,
    this.throwOnRefresh = false,
  });

  @override
  UpdatePolicyConfig currentConfig;
  bool throwOnPrime;
  bool throwOnRefresh;
  int primeCount = 0;
  int refreshCount = 0;

  @override
  Future<UpdatePolicyConfig> prime() async {
    primeCount += 1;
    if (throwOnPrime) {
      throw StateError('prime failed');
    }
    return currentConfig;
  }

  @override
  Future<UpdatePolicyConfig> refreshInBackground() async {
    refreshCount += 1;
    if (throwOnRefresh) {
      throw StateError('refresh failed');
    }
    return currentConfig;
  }
}

class MemoryAppUpdatePromptStore implements AppUpdatePromptStore {
  MemoryAppUpdatePromptStore(this.clock);

  final DateTime Function() clock;
  final Map<String, DateTime> dismissedAt = <String, DateTime>{};

  @override
  Future<bool> canShowPromptAgain(String key, {Duration? cooldown}) async {
    final lastDismissedAt = dismissedAt[key];
    if (lastDismissedAt == null) {
      return true;
    }
    return clock().difference(lastDismissedAt) >=
        (cooldown ?? const Duration(minutes: 5));
  }

  @override
  Future<void> setDismissedNow(String key) async {
    dismissedAt[key] = clock();
  }
}

class FakeAppUpdatePromptPresenter implements AppUpdatePromptPresenter {
  FakeAppUpdatePromptPresenter({
    this.nextRequiredStoreAction = RequiredStorePromptAction.retry,
    this.nextPatchRestartAction = PatchRestartPromptAction.dismissed,
  });

  RequiredStorePromptAction nextRequiredStoreAction;
  PatchRestartPromptAction nextPatchRestartAction;
  int requiredStorePromptCount = 0;
  int patchRestartPromptCount = 0;

  UpdateAvailablePromptAction nextOptionalUpdateAction =
      UpdateAvailablePromptAction.dismissed;
  int optionalUpdatePromptCount = 0;

  @override
  Future<RequiredStorePromptAction> showRequiredStorePrompt(
    dynamic context, {
    required bool installReady,
  }) async {
    requiredStorePromptCount += 1;
    return nextRequiredStoreAction;
  }

  @override
  Future<UpdateAvailablePromptAction> showOptionalUpdatePrompt(
    dynamic context,
  ) async {
    optionalUpdatePromptCount += 1;
    return nextOptionalUpdateAction;
  }

  @override
  Future<PatchRestartPromptAction> showPatchRestartPrompt(
    dynamic context, {
    required AppPatchRelaunchMode relaunchMode,
  }) async {
    patchRestartPromptCount += 1;
    return nextPatchRestartAction;
  }
}

class FakeExternalStoreLauncher implements ExternalStoreLauncher {
  bool didOpen = false;
  bool shouldSucceed = true;
  String? lastPackageName;
  String? lastStoreUrl;
  TargetPlatform? lastPlatform;

  @override
  Future<bool> openStore({
    required TargetPlatform platform,
    required String packageName,
    String? storeUrl,
  }) async {
    lastPlatform = platform;
    lastPackageName = packageName;
    lastStoreUrl = storeUrl;
    didOpen = true;
    return shouldSucceed;
  }
}

class FakeAppRestartAdapter implements AppRestartAdapter {
  FakeAppRestartAdapter({
    this.patchRelaunchMode = AppPatchRelaunchMode.automatic,
    this.restartShouldSucceed = true,
  });

  @override
  AppPatchRelaunchMode patchRelaunchMode;
  bool restartShouldSucceed;
  int restartCount = 0;
  int closeCount = 0;

  @override
  Future<void> closeAppForDownloadedShorebirdPatch() async {
    closeCount += 1;
  }

  @override
  Future<bool> restartForDownloadedShorebirdPatch() async {
    restartCount += 1;
    return restartShouldSucceed;
  }
}
