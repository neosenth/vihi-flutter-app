import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:url_launcher/url_launcher.dart';

import '../storage/app_update_preferences.dart';
import '../widgets/required_store_update_dialog.dart';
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

class StoreUpdateCheckResult {
  const StoreUpdateCheckResult({
    required this.updateAvailability,
    required this.immediateUpdateAllowed,
    required this.flexibleUpdateAllowed,
    required this.installStatus,
    required this.packageName,
    this.availableVersionCode,
    this.clientVersionStalenessDays,
    this.updatePriority,
    this.storeUrl = '',
  });

  final UpdateAvailability updateAvailability;
  final bool immediateUpdateAllowed;
  final bool flexibleUpdateAllowed;
  final InstallStatus installStatus;
  final String packageName;
  final int? availableVersionCode;
  final int? clientVersionStalenessDays;
  final int? updatePriority;

  /// Store listing URL discovered by the check (iOS App Store lookup). Empty on
  /// Android, where the package name drives the `market://` deep link instead.
  final String storeUrl;
}

abstract class StoreUpdateAdapter {
  Stream<InstallStatus> get installStatusStream;

  Future<StoreUpdateCheckResult> checkForUpdate();

  Future<AppUpdateResult> startImmediateUpdate();

  Future<AppUpdateResult> startFlexibleUpdate();

  Future<void> completeFlexibleUpdate();
}

class AndroidPlayStoreUpdateAdapter implements StoreUpdateAdapter {
  const AndroidPlayStoreUpdateAdapter();

  @override
  Stream<InstallStatus> get installStatusStream =>
      InAppUpdate.installUpdateListener;

  @override
  Future<StoreUpdateCheckResult> checkForUpdate() async {
    final info = await InAppUpdate.checkForUpdate();
    return StoreUpdateCheckResult(
      updateAvailability: info.updateAvailability,
      immediateUpdateAllowed: info.immediateUpdateAllowed,
      flexibleUpdateAllowed: info.flexibleUpdateAllowed,
      installStatus: info.installStatus,
      packageName: info.packageName,
      availableVersionCode: info.availableVersionCode,
      clientVersionStalenessDays: info.clientVersionStalenessDays,
      updatePriority: info.updatePriority,
    );
  }

  @override
  Future<void> completeFlexibleUpdate() {
    return InAppUpdate.completeFlexibleUpdate();
  }

  @override
  Future<AppUpdateResult> startFlexibleUpdate() {
    return InAppUpdate.startFlexibleUpdate();
  }

  @override
  Future<AppUpdateResult> startImmediateUpdate() {
    return InAppUpdate.performImmediateUpdate();
  }
}

/// Real iOS store check: there is no native in-app-update API on iOS, so this
/// queries Apple's public iTunes lookup endpoint for the App Store version and
/// compares it with the installed bundle. It depends only on Apple's CDN — not
/// on our backend — so it works as a fallback when `GetAppConfig` is unreachable.
class IosAppStoreUpdateAdapter implements StoreUpdateAdapter {
  IosAppStoreUpdateAdapter({
    http.Client? httpClient,
    AppPackageInfoAdapter packageInfo = const PackageInfoPlusAdapter(),
    String? countryCode,
  }) : _httpClient = httpClient ?? http.Client(),
       _packageInfo = packageInfo,
       _countryCode = countryCode;

  final http.Client _httpClient;
  final AppPackageInfoAdapter _packageInfo;
  final String? _countryCode;

  @override
  Stream<InstallStatus> get installStatusStream => const Stream.empty();

  @override
  Future<StoreUpdateCheckResult> checkForUpdate() async {
    final info = await _packageInfo.load();
    final bundleId = info.packageName.trim();
    if (bundleId.isEmpty) {
      return _noUpdate(bundleId);
    }

    final country =
        (_countryCode ?? ui.PlatformDispatcher.instance.locale.countryCode ?? '')
            .trim();
    final query = <String, String>{'bundleId': bundleId};
    if (country.isNotEmpty) {
      query['country'] = country;
    }
    final uri = Uri.https('itunes.apple.com', '/lookup', query);

    final response = await _httpClient.get(uri);
    if (response.statusCode != 200) {
      return _noUpdate(bundleId);
    }

    final body = jsonDecode(response.body);
    if (body is! Map<String, Object?>) {
      return _noUpdate(bundleId);
    }
    final results = body['results'];
    if (results is! List || results.isEmpty) {
      // Bundle id not found in this storefront — treat as "up to date" rather
      // than nagging users on a store the app isn't published in.
      return _noUpdate(bundleId);
    }
    final first = results.first;
    if (first is! Map<String, Object?>) {
      return _noUpdate(bundleId);
    }

    final storeVersion = (first['version'] as String?)?.trim() ?? '';
    final trackViewUrl = (first['trackViewUrl'] as String?)?.trim() ?? '';
    final updateAvailable = _isVersionNewer(storeVersion, info.version.trim());

    return StoreUpdateCheckResult(
      updateAvailability: updateAvailable
          ? UpdateAvailability.updateAvailable
          : UpdateAvailability.updateNotAvailable,
      immediateUpdateAllowed: false,
      flexibleUpdateAllowed: false,
      installStatus: InstallStatus.unknown,
      packageName: bundleId,
      storeUrl: trackViewUrl,
    );
  }

  StoreUpdateCheckResult _noUpdate(String bundleId) => StoreUpdateCheckResult(
    updateAvailability: UpdateAvailability.updateNotAvailable,
    immediateUpdateAllowed: false,
    flexibleUpdateAllowed: false,
    installStatus: InstallStatus.unknown,
    packageName: bundleId,
  );

  @override
  Future<void> completeFlexibleUpdate() async {}

  @override
  Future<AppUpdateResult> startFlexibleUpdate() async {
    return AppUpdateResult.inAppUpdateFailed;
  }

  @override
  Future<AppUpdateResult> startImmediateUpdate() async {
    return AppUpdateResult.inAppUpdateFailed;
  }
}

/// Returns true when [candidate] is a strictly newer dotted-numeric version than
/// [current] (e.g. "1.2.10" > "1.2.9"). Non-numeric noise is stripped per
/// segment; an empty/garbage candidate is treated as "not newer" (fail safe).
bool _isVersionNewer(String candidate, String current) {
  final a = _parseVersion(candidate);
  if (a.isEmpty) {
    return false;
  }
  final b = _parseVersion(current);
  final length = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < length; i++) {
    final ai = i < a.length ? a[i] : 0;
    final bi = i < b.length ? b[i] : 0;
    if (ai != bi) {
      return ai > bi;
    }
  }
  return false;
}

List<int> _parseVersion(String value) {
  final cleaned = value.trim();
  if (cleaned.isEmpty) {
    return const <int>[];
  }
  return cleaned
      .split('.')
      .map((part) {
        final digits = RegExp(r'\d+').firstMatch(part)?.group(0);
        return int.tryParse(digits ?? '') ?? 0;
      })
      .toList(growable: false);
}

abstract class ShorebirdUpdateAdapter {
  bool get isAvailable;

  Future<int?> readCurrentPatchNumber();

  Future<int?> readNextPatchNumber();

  Future<UpdateStatus> checkForUpdate({UpdateTrack? track});

  Future<void> downloadUpdate({UpdateTrack? track});
}

class ShorebirdCodePushAdapter implements ShorebirdUpdateAdapter {
  ShorebirdCodePushAdapter({ShorebirdUpdater? updater})
    : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;

  @override
  bool get isAvailable => _updater.isAvailable;

  @override
  Future<UpdateStatus> checkForUpdate({UpdateTrack? track}) {
    return _updater.checkForUpdate(track: track);
  }

  @override
  Future<void> downloadUpdate({UpdateTrack? track}) {
    return _updater.update(track: track);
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
  Future<RequiredStorePromptAction> showRequiredStorePrompt(
    BuildContext context, {
    required bool installReady,
  });

  Future<UpdateAvailablePromptAction> showOptionalUpdatePrompt(
    BuildContext context,
  );

  Future<PatchRestartPromptAction> showPatchRestartPrompt(
    BuildContext context, {
    required AppPatchRelaunchMode relaunchMode,
  });
}

class ModalBottomSheetAppUpdatePromptPresenter
    implements AppUpdatePromptPresenter {
  const ModalBottomSheetAppUpdatePromptPresenter();

  @override
  Future<PatchRestartPromptAction> showPatchRestartPrompt(
    BuildContext context, {
    required AppPatchRelaunchMode relaunchMode,
  }) {
    return showRestartUpdateBottomSheet(
      context,
      relaunchMode: relaunchMode,
      allowRemindLater: true,
    );
  }

  @override
  Future<RequiredStorePromptAction> showRequiredStorePrompt(
    BuildContext context, {
    required bool installReady,
  }) {
    return showRequiredStoreUpdateDialog(context, installReady: installReady);
  }

  @override
  Future<UpdateAvailablePromptAction> showOptionalUpdatePrompt(
    BuildContext context,
  ) {
    return showUpdateAvailableBottomSheet(context);
  }
}

abstract class ExternalStoreLauncher {
  Future<bool> openStore({
    required TargetPlatform platform,
    required String packageName,
    String? storeUrl,
  });
}

class UrlLauncherExternalStoreLauncher implements ExternalStoreLauncher {
  const UrlLauncherExternalStoreLauncher();

  @override
  Future<bool> openStore({
    required TargetPlatform platform,
    required String packageName,
    String? storeUrl,
  }) async {
    // Prefer the backend-provided store URL — this is what makes iOS work
    // without an embedded App Store id, and lets the server change the target.
    final url = storeUrl?.trim() ?? '';
    if (url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri != null &&
          await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    }
    switch (platform) {
      case TargetPlatform.android:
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
      case TargetPlatform.iOS:
        // No backend store URL available and no embedded App Store id — nothing
        // to open. The backend should always provide store_url for iOS.
        return false;
      default:
        return false;
    }
  }
}

abstract class AppRestartAdapter {
  AppPatchRelaunchMode get patchRelaunchMode;

  Future<bool> restartForDownloadedShorebirdPatch();

  Future<void> closeAppForDownloadedShorebirdPatch();
}

class PlatformAwareAppRestartAdapter implements AppRestartAdapter {
  PlatformAwareAppRestartAdapter({required TargetPlatform platform})
    : _platform = platform;

  static const MethodChannel _channel = MethodChannel(
    'com.neosenth.vihi/app_update_native',
  );

  final TargetPlatform _platform;

  @override
  AppPatchRelaunchMode get patchRelaunchMode =>
      _platform == TargetPlatform.android
      ? AppPatchRelaunchMode.automatic
      : AppPatchRelaunchMode.manual;

  @override
  Future<void> closeAppForDownloadedShorebirdPatch() async {
    await AppShutdownCoordinator.instance.requestAppExit();
  }

  @override
  Future<bool> restartForDownloadedShorebirdPatch() async {
    if (_platform != TargetPlatform.android) {
      // TODO(iOS-updates): Keep the patch flow in manual close-and-reopen mode
      // until a production-safe iOS relaunch strategy is introduced.
      return false;
    }

    try {
      final didSchedule = await _channel.invokeMethod<bool>(
        'scheduleAppRelaunch',
      );
      if (didSchedule != true) {
        return false;
      }
    } on PlatformException {
      return false;
    }

    await AppShutdownCoordinator.instance.requestAppExit();
    return true;
  }
}
