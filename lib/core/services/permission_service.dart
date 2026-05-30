import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../app.dart';
import '../constants/app_colors.dart';
import '../../shared/widgets/dialogs/app_alert_dialog.dart';
import '../../shared/widgets/permission/permission_primer_dialog.dart';
import '../storage/permission_preferences.dart';
import 'notification_service.dart';

enum AppPermissionKind { notification, photos, camera, microphone, location }

enum PermissionAccessStatus { granted, limited, denied, blocked }

enum PermissionRequestOutcome {
  granted,
  deferred,
  denied,
  blocked,
  openedSettings,
}

enum PermissionRequestTrigger { userInitiated, proactive }

extension PermissionAccessStatusX on PermissionAccessStatus {
  bool get hasAccess =>
      this == PermissionAccessStatus.granted ||
      this == PermissionAccessStatus.limited;

  bool get isBlocked => this == PermissionAccessStatus.blocked;
}

extension PermissionRequestTriggerX on PermissionRequestTrigger {
  bool get respectsCooldown => this == PermissionRequestTrigger.proactive;
}

class PermissionService {
  PermissionService._();

  static const Duration _cooldown = Duration(hours: 24);
  static const PermissionRequestOption _photoPermissionOption =
      PermissionRequestOption();

  static String _storageKey(AppPermissionKind kind) {
    switch (kind) {
      case AppPermissionKind.notification:
        return 'notification';
      case AppPermissionKind.photos:
        return 'photos';
      case AppPermissionKind.camera:
        return 'camera';
      case AppPermissionKind.microphone:
        return 'microphone';
      case AppPermissionKind.location:
        return 'location';
    }
  }

  static Future<PermissionAccessStatus> getStatus(
    AppPermissionKind kind,
  ) async {
    switch (kind) {
      case AppPermissionKind.photos:
        return _photosStatus();
      case AppPermissionKind.notification:
        return _permissionHandlerStatus(await Permission.notification.status);
      case AppPermissionKind.camera:
        return _permissionHandlerStatus(await Permission.camera.status);
      case AppPermissionKind.microphone:
        return _permissionHandlerStatus(await Permission.microphone.status);
      case AppPermissionKind.location:
        return _permissionHandlerStatus(await Permission.location.status);
    }
  }

  static Future<bool> hasAccess(AppPermissionKind kind) async {
    return (await getStatus(kind)).hasAccess;
  }

  static Future<PermissionAccessStatus> presentLimitedPhotoLibrary({
    RequestType type = RequestType.common,
  }) async {
    final status = await getStatus(AppPermissionKind.photos);
    if (status != PermissionAccessStatus.limited) {
      return status;
    }
    await PhotoManager.presentLimited(type: type);
    return getStatus(AppPermissionKind.photos);
  }

  static Future<bool> canPrompt(AppPermissionKind kind) async {
    final status = await getStatus(kind);
    if (status.hasAccess) return false;
    return PermissionPreferences.canAskAgain(
      _storageKey(kind),
      cooldown: _cooldown,
    );
  }

  static Future<PermissionRequestOutcome> requestPermission(
    BuildContext context, {
    required AppPermissionKind kind,
    PermissionRequestTrigger trigger = PermissionRequestTrigger.userInitiated,
    VoidCallback? onGranted,
    VoidCallback? onDenied,
  }) async {
    if (!context.mounted) return PermissionRequestOutcome.denied;

    final storageKey = _storageKey(kind);
    final respectCooldown = trigger.respectsCooldown;
    final currentStatus = await getStatus(kind);
    if (!context.mounted) return PermissionRequestOutcome.denied;
    if (currentStatus.hasAccess) {
      if (kind == AppPermissionKind.notification) {
        await NotificationService().requestPermissionAndRefreshToken();
      }
      onGranted?.call();
      return PermissionRequestOutcome.granted;
    }

    if (respectCooldown) {
      final canAskAgain = await PermissionPreferences.canAskAgain(
        storageKey,
        cooldown: _cooldown,
      );
      if (!canAskAgain) {
        onDenied?.call();
        return PermissionRequestOutcome.deferred;
      }
    }

    if (!context.mounted) return PermissionRequestOutcome.denied;
    if (currentStatus.isBlocked) {
      final openedSettings = await showBlockedDialog(context, kind: kind);
      if (respectCooldown && !openedSettings) {
        await PermissionPreferences.setLastDeniedAt(storageKey);
      }
      onDenied?.call();
      return openedSettings
          ? PermissionRequestOutcome.openedSettings
          : PermissionRequestOutcome.blocked;
    }

    if (!context.mounted) return PermissionRequestOutcome.denied;
    await PermissionPrimerDialog.show(
      context,
      config: _primerConfig(context, kind),
      barrierDismissible: false,
    );
    if (!context.mounted) return PermissionRequestOutcome.denied;

    final granted = await _requestSystemPermission(kind);
    if (granted) {
      if (kind == AppPermissionKind.notification) {
        await NotificationService().requestPermissionAndRefreshToken();
      }
      onGranted?.call();
      return PermissionRequestOutcome.granted;
    }

    if (respectCooldown) {
      await PermissionPreferences.setLastDeniedAt(storageKey);
    }
    final newStatus = await getStatus(kind);
    if (context.mounted && newStatus.isBlocked) {
      final openedSettings = await showBlockedDialog(context, kind: kind);
      if (respectCooldown && !openedSettings) {
        await PermissionPreferences.setLastDeniedAt(storageKey);
      }
      onDenied?.call();
      return openedSettings
          ? PermissionRequestOutcome.openedSettings
          : PermissionRequestOutcome.blocked;
    }

    onDenied?.call();
    return PermissionRequestOutcome.denied;
  }

  static Future<bool> showBlockedDialog(
    BuildContext context, {
    required AppPermissionKind kind,
  }) async {
    if (!context.mounted) return false;
    final l10n = context.l10n;
    final openedSettings = await AppAlertDialog.show(
      context,
      title: _blockedTitle(context, kind),
      message: _blockedMessage(context, kind),
      confirmLabel: l10n.openSettings,
      cancelLabel: l10n.cancel,
      barrierDismissible: true,
    );
    if (!openedSettings) {
      return false;
    }
    return openAppSettings();
  }

  static PermissionPrimerDialogConfig _primerConfig(
    BuildContext context,
    AppPermissionKind kind,
  ) {
    final l10n = context.l10n;
    switch (kind) {
      case AppPermissionKind.notification:
        return PermissionPrimerDialogConfig(
          title: l10n.notificationPermission,
          message: l10n.permissionNotificationPrimerMessage,
          confirmLabel: l10n.continueButton,
          footer: l10n.permissionNotificationPrimerFooter,
          icon: primerIconForKind('notification'),
          variant: PermissionPrimerVariant.spotlight,
          accentColor: AppColors.primary,
        );
      case AppPermissionKind.microphone:
        return PermissionPrimerDialogConfig(
          title: l10n.microphonePermission,
          message: l10n.permissionMicrophonePrimerMessage,
          confirmLabel: l10n.continueButton,
          footer: l10n.permissionMicrophonePrimerFooter,
          icon: primerIconForKind('microphone'),
          variant: PermissionPrimerVariant.spotlight,
          accentColor: AppColors.primaryDark,
        );
      case AppPermissionKind.photos:
        return PermissionPrimerDialogConfig(
          title: l10n.photoLibraryAccess,
          message: l10n.permissionPhotosPrimerMessage,
          confirmLabel: l10n.continueButton,
          icon: primerIconForKind('photos'),
          accentColor: AppColors.primary,
        );
      case AppPermissionKind.camera:
        return PermissionPrimerDialogConfig(
          title: l10n.cameraAccess,
          message: l10n.permissionCameraPrimerMessage,
          confirmLabel: l10n.continueButton,
          icon: primerIconForKind('camera'),
          accentColor: AppColors.primary,
        );
      case AppPermissionKind.location:
        return PermissionPrimerDialogConfig(
          title: l10n.permissionLocationTitle,
          message: l10n.permissionLocationPrimerMessage,
          confirmLabel: l10n.continueButton,
          icon: primerIconForKind('location'),
          accentColor: AppColors.primary,
        );
    }
  }

  static String _blockedTitle(BuildContext context, AppPermissionKind kind) {
    final l10n = context.l10n;
    switch (kind) {
      case AppPermissionKind.notification:
        return l10n.notificationsDisabled;
      case AppPermissionKind.photos:
        return l10n.photosDisabled;
      case AppPermissionKind.camera:
        return l10n.cameraDisabled;
      case AppPermissionKind.microphone:
        return l10n.permissionMicrophoneBlockedTitle;
      case AppPermissionKind.location:
        return l10n.locationDisabled;
    }
  }

  static String _blockedMessage(BuildContext context, AppPermissionKind kind) {
    final l10n = context.l10n;
    switch (kind) {
      case AppPermissionKind.notification:
        return l10n.notificationsDisabledMessage;
      case AppPermissionKind.photos:
        return l10n.photosDisabledMessage;
      case AppPermissionKind.camera:
        return l10n.cameraDisabledMessage;
      case AppPermissionKind.microphone:
        return l10n.permissionMicrophoneBlockedMessage;
      case AppPermissionKind.location:
        return l10n.locationDisabledMessage;
    }
  }

  static Future<bool> _requestSystemPermission(AppPermissionKind kind) async {
    switch (kind) {
      case AppPermissionKind.photos:
        final result = await PhotoManager.requestPermissionExtend(
          requestOption: _photoPermissionOption,
        );
        return result.isAuth || result.hasAccess;
      case AppPermissionKind.notification:
        final status = await Permission.notification.request();
        return status.isGranted || status.isLimited;
      case AppPermissionKind.camera:
        final status = await Permission.camera.request();
        return status.isGranted || status.isLimited;
      case AppPermissionKind.microphone:
        final status = await Permission.microphone.request();
        return status.isGranted || status.isLimited;
      case AppPermissionKind.location:
        final status = await Permission.location.request();
        return status.isGranted || status.isLimited;
    }
  }

  static Future<PermissionAccessStatus> _photosStatus() async {
    final permissionState = await PhotoManager.getPermissionState(
      requestOption: _photoPermissionOption,
    );
    if (permissionState == PermissionState.authorized) {
      return PermissionAccessStatus.granted;
    }
    if (permissionState == PermissionState.limited) {
      return PermissionAccessStatus.limited;
    }
    if (permissionState == PermissionState.restricted) {
      return PermissionAccessStatus.blocked;
    }

    final statuses = await Future.wait<PermissionStatus>([
      Permission.photos.status,
      Permission.videos.status,
    ]);
    if (statuses.any(
      (status) => status.isPermanentlyDenied || status.isRestricted,
    )) {
      return PermissionAccessStatus.blocked;
    }
    return PermissionAccessStatus.denied;
  }

  static PermissionAccessStatus _permissionHandlerStatus(
    PermissionStatus status,
  ) {
    if (status.isGranted) return PermissionAccessStatus.granted;
    if (status.isLimited || status.isProvisional) {
      return PermissionAccessStatus.limited;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return PermissionAccessStatus.blocked;
    }
    return PermissionAccessStatus.denied;
  }
}
