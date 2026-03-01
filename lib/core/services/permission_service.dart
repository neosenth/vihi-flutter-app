import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:permission_handler/permission_handler.dart';

import '../storage/permission_preferences.dart';
import 'notification_service.dart';
import '../../app.dart';
import '../../shared/widgets/dialogs/app_alert_dialog.dart';
import '../../shared/widgets/permission/permission_flow.dart';

/// Single entry point for permission requests: check status, cooldown,
/// in-app explanation dialog, system request, and 24h re-ask persistence.
class PermissionService {
  PermissionService._();

  static const Duration _cooldown = Duration(hours: 24);

  static String _storageKey(PermissionKind kind) {
    switch (kind) {
      case PermissionKind.notification:
        return 'notification';
      case PermissionKind.location:
        return 'location';
      case PermissionKind.camera:
        return 'camera';
      case PermissionKind.photos:
        return 'photos';
      case PermissionKind.cameraAndGallery:
        return 'camera_and_gallery';
      case PermissionKind.microphone:
        return 'microphone';
    }
  }

  static String _titleForKind(BuildContext context, PermissionKind kind) {
    final l10n = context.l10n;
    switch (kind) {
      case PermissionKind.camera:
        return l10n.cameraAccess;
      case PermissionKind.photos:
        return l10n.photoLibraryAccess;
      case PermissionKind.cameraAndGallery:
        return l10n.camera;
      case PermissionKind.notification:
        return l10n.notificationPermission;
      case PermissionKind.location:
        return l10n.locationSettings;
      case PermissionKind.microphone:
        return l10n.microphonePermission;
    }
  }

  static String _messageForKind(BuildContext context, PermissionKind kind) {
    final l10n = context.l10n;
    switch (kind) {
      case PermissionKind.camera:
        return l10n.cameraAccessMessage;
      case PermissionKind.photos:
        return l10n.photoLibraryAccessMessage;
      case PermissionKind.cameraAndGallery:
        return l10n.allowVihiCameraGallery;
      case PermissionKind.notification:
        return l10n.notificationPermissionDesc;
      case PermissionKind.location:
        return l10n.locationSettings;
      case PermissionKind.microphone:
        return l10n.microphonePermissionDesc;
    }
  }

  static String _deniedTitleForKind(BuildContext context, PermissionKind kind) {
    final l10n = context.l10n;
    switch (kind) {
      case PermissionKind.camera:
      case PermissionKind.cameraAndGallery:
        return l10n.cameraDisabled;
      case PermissionKind.photos:
        return l10n.photosDisabled;
      case PermissionKind.notification:
        return l10n.notificationsDisabled;
      case PermissionKind.location:
        return l10n.locationDisabled;
      case PermissionKind.microphone:
        return l10n.microphonePermission;
    }
  }

  static String _deniedMessageForKind(
    BuildContext context,
    PermissionKind kind,
  ) {
    final l10n = context.l10n;
    switch (kind) {
      case PermissionKind.camera:
      case PermissionKind.cameraAndGallery:
        return l10n.cameraDisabledMessage;
      case PermissionKind.photos:
        return l10n.photosDisabledMessage;
      case PermissionKind.notification:
        return l10n.notificationsDisabledMessage;
      case PermissionKind.location:
        return l10n.locationDisabledMessage;
      case PermissionKind.microphone:
        return l10n.microphonePermissionDesc;
    }
  }

  static Future<PermissionStatus?> _statusForKind(PermissionKind kind) async {
    switch (kind) {
      case PermissionKind.camera:
      case PermissionKind.cameraAndGallery:
        return await Permission.camera.status;
      case PermissionKind.photos:
        return await Permission.photos.status;
      case PermissionKind.notification:
        return await Permission.notification.status;
      case PermissionKind.location:
        return await Permission.location.status;
      case PermissionKind.microphone:
        return await Permission.microphone.status;
    }
  }

  static Future<PermissionStatus> getStatus(PermissionKind kind) async {
    return await _statusForKind(kind) ?? PermissionStatus.denied;
  }

  static Future<bool> _requestSystemPermission(
    BuildContext context,
    PermissionKind kind,
  ) async {
    switch (kind) {
      case PermissionKind.camera:
        final result = await Permission.camera.request();
        return result.isGranted || result.isLimited;
      case PermissionKind.photos:
        final result = await Permission.photos.request();
        if (result.isGranted || result.isLimited) return true;
        final pm = await PhotoManager.requestPermissionExtend();
        return pm.isAuth;
      case PermissionKind.cameraAndGallery:
        await [
          Permission.camera,
          Permission.photos,
          Permission.videos,
          Permission.storage,
        ].request();
        final galleryPs = await PhotoManager.requestPermissionExtend();
        final isCameraGranted = await Permission.camera.isGranted;
        return galleryPs.isAuth || isCameraGranted;
      case PermissionKind.notification:
        final result = await Permission.notification.request();
        return result.isGranted || result.isLimited;
      case PermissionKind.location:
        final result = await Permission.location.request();
        return result.isGranted || result.isLimited;
      case PermissionKind.microphone:
        final result = await Permission.microphone.request();
        return result.isGranted || result.isLimited;
    }
  }

  /// Request permission with in-app explanation first, cooldown, and persistence.
  /// If already granted: calls [onGranted] and returns.
  /// If denied and in cooldown: calls [onDenied] without showing system dialog.
  /// Otherwise: shows in-app dialog; if user allows, requests system permission;
  /// on grant calls [onGranted] (and for notification, refreshes FCM token);
  /// on deny persists lastDeniedAt and calls [onDenied]; if permanently denied
  /// shows Open Settings dialog.
  static Future<void> requestPermission(
    BuildContext context, {
    required PermissionKind kind,
    VoidCallback? onGranted,
    VoidCallback? onDenied,
  }) async {
    if (!context.mounted) return;
    final status = await _statusForKind(kind);
    if (status == null) {
      onDenied?.call();
      return;
    }
    if (status.isGranted || status.isLimited) {
      if (kind == PermissionKind.notification) {
        await NotificationService().requestPermissionAndRefreshToken();
      }
      onGranted?.call();
      return;
    }

    final storageKey = _storageKey(kind);
    final canAsk = await PermissionPreferences.canAskAgain(
      storageKey,
      cooldown: _cooldown,
    );
    if (status.isDenied && !canAsk) {
      onDenied?.call();
      return;
    }

    if (!context.mounted) return;
    final title = _titleForKind(context, kind);
    final message = _messageForKind(context, kind);
    final shouldRequest = await AppAlertDialog.show(
      context,
      title: title,
      message: message,
      confirmLabel: context.l10n.allowAccess,
      cancelLabel: context.l10n.notNow,
      onConfirm: () {},
      onCancel: () {},
      barrierDismissible: false,
    );

    if (!shouldRequest) {
      onDenied?.call();
      return;
    }
    if (!context.mounted) return;

    final granted = await _requestSystemPermission(context, kind);
    if (granted) {
      if (kind == PermissionKind.notification) {
        await NotificationService().requestPermissionAndRefreshToken();
      }
      onGranted?.call();
      return;
    }

    await PermissionPreferences.setLastDeniedAt(storageKey);

    if (!context.mounted) return;
    final newStatus = await _statusForKind(kind);
    if (newStatus != null && newStatus.isPermanentlyDenied && context.mounted) {
      await AppAlertDialog.show(
        context,
        title: _deniedTitleForKind(context, kind),
        message: _deniedMessageForKind(context, kind),
        confirmLabel: context.l10n.openSettings,
        cancelLabel: context.l10n.cancel,
        onConfirm: () async {
          await openAppSettings();
        },
        onCancel: () {},
        barrierDismissible: true,
      );
    }
    onDenied?.call();
  }
}
