import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

import '../storage/app_update_preferences.dart';
import '../widgets/restart_update_bottom_sheet.dart';
import '../widgets/update_available_bottom_sheet.dart';

/// Type of restart: Shorebird patch or Play Store flexible update.
enum RestartType {
  shorebird,
  playStore,
}

/// Service for checking and prompting for app updates (Play Store + Shorebird).
/// Skips all checks when [kDebugMode] is true.
class AppUpdateService {
  AppUpdateService._();

  /// Optional getter for root context (e.g. from router). Set by app for install
  /// listener callbacks that fire after navigation.
  static BuildContext? Function()? rootContextGetter;

  /// Checks for Play Store update (Android only). If available, shows "Update available"
  /// bottom sheet. On Update tap, starts flexible download; when downloaded, shows
  /// restart prompt.
  static Future<void> checkAndPromptPlayStoreUpdate(BuildContext context) async {
    if (kDebugMode) return;
    if (!context.mounted) return;

    if (defaultTargetPlatform != TargetPlatform.android) return;

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) return;
      if (!context.mounted) return;

      final canShow = await AppUpdatePreferences.canShowPromptAgain(
        AppUpdatePreferences.keyPlayStoreUpdateAvailableDismissedAt,
      );
      if (!canShow) return;

      final ctx = (rootContextGetter != null ? rootContextGetter!() : null) ?? context;
      if (!ctx.mounted) return;

      final userWantsUpdate = await showUpdateAvailableBottomSheet(ctx);
      if (userWantsUpdate != true) return;

      final ctx2 = (rootContextGetter != null ? rootContextGetter!() : null) ?? context;
      if (!ctx2.mounted) return;

      StreamSubscription<InstallStatus>? subscription;
      subscription = InAppUpdate.installUpdateListener.listen((status) {
        if (status == InstallStatus.downloaded) {
          subscription?.cancel();
          final ctx3 = (rootContextGetter != null ? rootContextGetter!() : null) ?? context;
          if (ctx3.mounted) _showRestartPrompt(ctx3, RestartType.playStore);
        }
      });

      await InAppUpdate.startFlexibleUpdate();
    } on Exception {
      // Fail silently
    }
  }

  /// Checks if a Shorebird patch is ready and requires restart.
  static Future<void> checkShorebirdRestartRequired(BuildContext context) async {
    if (kDebugMode) return;
    if (!context.mounted) return;

    try {
      final status = await ShorebirdUpdater().checkForUpdate();
      if (status != UpdateStatus.restartRequired) return;

      final ctx = (rootContextGetter != null ? rootContextGetter!() : null) ?? context;
      if (!ctx.mounted) return;

      await _showRestartPrompt(ctx, RestartType.shorebird);
    } on Exception {
      // Fail silently
    }
  }

  static Future<void> _showRestartPrompt(
    BuildContext context,
    RestartType type,
  ) async {
    if (!context.mounted) return;
    await showRestartUpdateBottomSheet(context, restartType: type);
  }
}
