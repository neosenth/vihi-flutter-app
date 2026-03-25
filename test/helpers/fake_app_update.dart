import 'dart:async';

import 'package:in_app_update/in_app_update.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:vihi/core/services/app_update_adapters.dart';
import 'package:vihi/core/services/app_update_models.dart';

class FakePackageInfoAdapter implements AppPackageInfoAdapter {
  FakePackageInfoAdapter({
    this.version = '1.0.11',
    this.buildNumber = '11',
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

class FakePlayStoreUpdateAdapter implements PlayStoreUpdateAdapter {
  FakePlayStoreUpdateAdapter({
    PlayStoreUpdateCheckResult? nextCheckResult,
    this.onCheck,
    this.onStartFlexibleUpdate,
    this.onCompleteFlexibleUpdate,
  }) : nextCheckResult =
           nextCheckResult ??
           const PlayStoreUpdateCheckResult(
             updateAvailability: UpdateAvailability.updateNotAvailable,
             flexibleUpdateAllowed: false,
             installStatus: InstallStatus.unknown,
             packageName: 'com.neosenth.vihi',
           );

  final StreamController<InstallStatus> installStatusController =
      StreamController<InstallStatus>.broadcast();
  final Future<PlayStoreUpdateCheckResult> Function()? onCheck;
  final Future<AppUpdateResult> Function()? onStartFlexibleUpdate;
  final Future<void> Function()? onCompleteFlexibleUpdate;

  PlayStoreUpdateCheckResult nextCheckResult;
  int checkCount = 0;
  int startFlexibleUpdateCount = 0;
  int completeFlexibleUpdateCount = 0;

  @override
  Stream<InstallStatus> get installStatusStream =>
      installStatusController.stream;

  @override
  Future<PlayStoreUpdateCheckResult> checkForUpdate() async {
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
  @override
  Future<UpdateStatus> checkForUpdate() async => nextStatus;

  int? currentPatchNumber;
  int? nextPatchNumber;
  UpdateStatus nextStatus;
  final Future<void> Function()? onDownload;
  int downloadCount = 0;

  @override
  Future<void> downloadUpdate() async {
    downloadCount += 1;
    if (onDownload != null) {
      return onDownload!();
    }
  }

  @override
  Future<int?> readCurrentPatchNumber() async => currentPatchNumber;

  @override
  Future<int?> readNextPatchNumber() async => nextPatchNumber;
}

class MemoryAppUpdatePromptStore implements AppUpdatePromptStore {
  MemoryAppUpdatePromptStore(this.clock);

  final DateTime Function() clock;
  final Map<String, DateTime> dismissedAt = <String, DateTime>{};

  @override
  Future<bool> canShowPromptAgain(String key, {Duration? cooldown}) async {
    final lastDismissedAt = dismissedAt[key];
    if (lastDismissedAt == null) return true;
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
    this.nextUpdateAvailableAction = UpdateAvailablePromptAction.dismissed,
    this.nextRestartAction = RestartPromptAction.dismissed,
  });

  UpdateAvailablePromptAction nextUpdateAvailableAction;
  RestartPromptAction nextRestartAction;
  int updatePromptCount = 0;
  int restartPromptCount = 0;

  @override
  Future<RestartPromptAction> showRestartPrompt(
    dynamic context, {
    required AppUpdateRestartType restartType,
  }) async {
    restartPromptCount += 1;
    return nextRestartAction;
  }

  @override
  Future<UpdateAvailablePromptAction> showUpdateAvailablePrompt(
    dynamic context,
  ) async {
    updatePromptCount += 1;
    return nextUpdateAvailableAction;
  }
}

class FakeExternalStoreLauncher implements ExternalStoreLauncher {
  bool didOpen = false;
  bool shouldSucceed = true;
  String? lastPackageName;

  @override
  Future<bool> openPlayStore({required String packageName}) async {
    lastPackageName = packageName;
    didOpen = true;
    return shouldSucceed;
  }
}

class FakeAppRestartAdapter implements AppRestartAdapter {
  int restartCount = 0;

  @override
  Future<void> restartForDownloadedShorebirdPatch() async {
    restartCount += 1;
  }
}
