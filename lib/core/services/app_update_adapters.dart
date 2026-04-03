import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:url_launcher/url_launcher.dart';

import '../storage/app_update_preferences.dart';
import '../widgets/restart_update_bottom_sheet.dart';
import '../widgets/update_available_bottom_sheet.dart';
import 'app_shutdown_coordinator.dart';
import 'app_update_models.dart';

class AppPackageInfoData {
  const AppPackageInfoData({
    required this.version,
    required this.buildNumber,
    required this.packageName,
  });

  final String version;
  final String buildNumber;
  final String packageName;
}

abstract class AppPackageInfoAdapter {
  Future<AppPackageInfoData> load();
}

class PackageInfoPlusAdapter implements AppPackageInfoAdapter {
  const PackageInfoPlusAdapter();

  @override
  Future<AppPackageInfoData> load() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return AppPackageInfoData(
      version: packageInfo.version.trim(),
      buildNumber: packageInfo.buildNumber.trim(),
      packageName: packageInfo.packageName.trim(),
    );
  }
}

class PlayStoreUpdateCheckResult {
  const PlayStoreUpdateCheckResult({
    required this.updateAvailability,
    required this.flexibleUpdateAllowed,
    required this.installStatus,
    required this.packageName,
    this.availableVersionCode,
    this.clientVersionStalenessDays,
    this.updatePriority,
  });

  final UpdateAvailability updateAvailability;
  final bool flexibleUpdateAllowed;
  final InstallStatus installStatus;
  final String packageName;
  final int? availableVersionCode;
  final int? clientVersionStalenessDays;
  final int? updatePriority;
}

abstract class PlayStoreUpdateAdapter {
  Stream<InstallStatus> get installStatusStream;

  Future<PlayStoreUpdateCheckResult> checkForUpdate();

  Future<AppUpdateResult> startFlexibleUpdate();

  Future<void> completeFlexibleUpdate();
}

class InAppPlayStoreUpdateAdapter implements PlayStoreUpdateAdapter {
  const InAppPlayStoreUpdateAdapter();

  @override
  Stream<InstallStatus> get installStatusStream =>
      InAppUpdate.installUpdateListener;

  @override
  Future<PlayStoreUpdateCheckResult> checkForUpdate() async {
    final info = await InAppUpdate.checkForUpdate();
    return PlayStoreUpdateCheckResult(
      updateAvailability: info.updateAvailability,
      flexibleUpdateAllowed: info.flexibleUpdateAllowed,
      installStatus: info.installStatus,
      packageName: info.packageName,
      availableVersionCode: info.availableVersionCode,
      clientVersionStalenessDays: info.clientVersionStalenessDays,
      updatePriority: info.updatePriority,
    );
  }

  @override
  Future<AppUpdateResult> startFlexibleUpdate() {
    return InAppUpdate.startFlexibleUpdate();
  }

  @override
  Future<void> completeFlexibleUpdate() {
    return InAppUpdate.completeFlexibleUpdate();
  }
}

abstract class ShorebirdUpdateAdapter {
  bool get isAvailable;

  Future<int?> readCurrentPatchNumber();

  Future<int?> readNextPatchNumber();

  Future<UpdateStatus> checkForUpdate();

  Future<void> downloadUpdate();
}

class ShorebirdCodePushAdapter implements ShorebirdUpdateAdapter {
  ShorebirdCodePushAdapter({ShorebirdUpdater? updater})
    : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;

  @override
  bool get isAvailable => _updater.isAvailable;

  @override
  Future<UpdateStatus> checkForUpdate() {
    return _updater.checkForUpdate();
  }

  @override
  Future<void> downloadUpdate() {
    return _updater.update();
  }

  @override
  Future<int?> readCurrentPatchNumber() async {
    final patch = await _updater.readCurrentPatch();
    return patch?.number;
  }

  @override
  Future<int?> readNextPatchNumber() async {
    final patch = await _updater.readNextPatch();
    return patch?.number;
  }
}

abstract class AppUpdatePromptStore {
  Future<bool> canShowPromptAgain(String key, {Duration? cooldown});

  Future<void> setDismissedNow(String key);
}

class PreferencesAppUpdatePromptStore implements AppUpdatePromptStore {
  const PreferencesAppUpdatePromptStore();

  @override
  Future<bool> canShowPromptAgain(String key, {Duration? cooldown}) {
    return AppUpdatePreferences.canShowPromptAgain(
      key,
      cooldown: cooldown ?? const Duration(minutes: 5),
    );
  }

  @override
  Future<void> setDismissedNow(String key) {
    return AppUpdatePreferences.setDismissedNow(key);
  }
}

abstract class AppUpdatePromptPresenter {
  Future<UpdateAvailablePromptAction> showUpdateAvailablePrompt(
    BuildContext context,
  );

  Future<RestartPromptAction> showRestartPrompt(
    BuildContext context, {
    required AppUpdateRestartType restartType,
  });
}

class ModalBottomSheetAppUpdatePromptPresenter
    implements AppUpdatePromptPresenter {
  const ModalBottomSheetAppUpdatePromptPresenter();

  @override
  Future<RestartPromptAction> showRestartPrompt(
    BuildContext context, {
    required AppUpdateRestartType restartType,
  }) {
    return showRestartUpdateBottomSheet(context, restartType: restartType);
  }

  @override
  Future<UpdateAvailablePromptAction> showUpdateAvailablePrompt(
    BuildContext context,
  ) {
    return showUpdateAvailableBottomSheet(context);
  }
}

abstract class ExternalStoreLauncher {
  Future<bool> openPlayStore({required String packageName});
}

class UrlLauncherExternalStoreLauncher implements ExternalStoreLauncher {
  const UrlLauncherExternalStoreLauncher();

  @override
  Future<bool> openPlayStore({required String packageName}) async {
    final marketUri = Uri.parse('market://details?id=$packageName');
    if (await launchUrl(
      marketUri,
      mode: LaunchMode.externalNonBrowserApplication,
    )) {
      return true;
    }

    final httpsUri = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );
    return launchUrl(httpsUri, mode: LaunchMode.externalApplication);
  }
}

abstract class AppRestartAdapter {
  Future<void> restartForDownloadedShorebirdPatch();
}

class ProcessExitAppRestartAdapter implements AppRestartAdapter {
  const ProcessExitAppRestartAdapter();

  @override
  Future<void> restartForDownloadedShorebirdPatch() async {
    await AppShutdownCoordinator.instance.requestAppExit();
  }
}
