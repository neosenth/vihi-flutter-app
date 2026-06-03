import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../app.dart';
import '../../shared/widgets/dialogs/app_alert_dialog.dart';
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

class PermissionDeniedRationale {
  const PermissionDeniedRationale({
    required this.title,
    required this.message,
    this.allowOpenSettings = false,
  });

  final String title;
  final String message;
  final bool allowOpenSettings;
}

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
  static int _requestDepth = 0;

  static bool get isRequestInFlight => _requestDepth > 0;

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
    PermissionDeniedRationale? deniedRationale,
    VoidCallback? onGranted,
    VoidCallback? onDenied,
  }) async {
    if (!context.mounted) return PermissionRequestOutcome.denied;

    _requestDepth++;
    try {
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
        if (respectCooldown) {
          await PermissionPreferences.setLastDeniedAt(storageKey);
        }
        var openedSettings = false;
        if (context.mounted &&
            trigger == PermissionRequestTrigger.userInitiated &&
            deniedRationale != null) {
          openedSettings = await _showDeniedRationale(
            context,
            rationale: deniedRationale,
            includeSettingsAction: deniedRationale.allowOpenSettings,
          );
        }
        onDenied?.call();
        return openedSettings
            ? PermissionRequestOutcome.openedSettings
            : PermissionRequestOutcome.blocked;
      }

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
      onDenied?.call();
      return newStatus.isBlocked
          ? PermissionRequestOutcome.blocked
          : PermissionRequestOutcome.denied;
    } finally {
      _requestDepth--;
    }
  }

  static PermissionDeniedRationale defaultDeniedRationale(
    BuildContext context,
    AppPermissionKind kind, {
    bool allowOpenSettings = true,
  }) {
    final l10n = context.l10n;
    switch (kind) {
      case AppPermissionKind.notification:
        return PermissionDeniedRationale(
          title: l10n.notificationPermission,
          message: l10n.permissionNotificationPrimerMessage,
          allowOpenSettings: allowOpenSettings,
        );
      case AppPermissionKind.photos:
        return PermissionDeniedRationale(
          title: l10n.photoLibraryAccess,
          message: l10n.permissionPhotosPrimerMessage,
          allowOpenSettings: allowOpenSettings,
        );
      case AppPermissionKind.camera:
        return PermissionDeniedRationale(
          title: l10n.cameraAccess,
          message: l10n.permissionCameraPrimerMessage,
          allowOpenSettings: allowOpenSettings,
        );
      case AppPermissionKind.microphone:
        return PermissionDeniedRationale(
          title: l10n.microphonePermission,
          message: l10n.permissionMicrophonePrimerMessage,
          allowOpenSettings: allowOpenSettings,
        );
      case AppPermissionKind.location:
        return PermissionDeniedRationale(
          title: l10n.permissionLocationTitle,
          message: l10n.permissionLocationPrimerMessage,
          allowOpenSettings: allowOpenSettings,
        );
    }
  }

  static Future<bool> _showDeniedRationale(
    BuildContext context, {
    required PermissionDeniedRationale rationale,
    required bool includeSettingsAction,
  }) async {
    if (!context.mounted) return false;
    final l10n = context.l10n;
    final confirmed = await AppAlertDialog.show(
      context,
      title: rationale.title,
      message: rationale.message,
      confirmLabel: includeSettingsAction ? l10n.openSettings : l10n.ok,
      cancelLabel: includeSettingsAction ? l10n.cancel : null,
      barrierDismissible: true,
    );
    if (!includeSettingsAction || !confirmed) {
      return false;
    }
    return openAppSettings();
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

  static Future<bool> openSettings() {
    return openAppSettings();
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
