import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/storage/permission_preferences.dart';
import '../../../core/services/notification_service.dart';
import '../../../app.dart';
import '../dialogs/app_alert_dialog.dart';

/// Kind of permission to request; maps to l10n title/message.
enum PermissionKind {
  camera,
  photos,
  cameraAndGallery,
  notification,
  location,
  microphone,
}

/// Shared flow: show in-app explanation first, then request system permission;
/// if permanently denied, show "Open Settings" dialog.
/// Respects 24h cooldown and persistence (same as PermissionService).
class PermissionFlow {
  PermissionFlow._();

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
        return l10n.camera; // or a generic "Camera & Gallery"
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
        return l10n.cameraDisabled;
      case PermissionKind.photos:
        return l10n.photosDisabled;
      case PermissionKind.cameraAndGallery:
        return l10n.cameraDisabled;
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
        return l10n.cameraDisabledMessage;
      case PermissionKind.photos:
        return l10n.photosDisabledMessage;
      case PermissionKind.cameraAndGallery:
        return l10n.cameraDisabledMessage;
      case PermissionKind.notification:
        return l10n.notificationsDisabledMessage;
      case PermissionKind.location:
        return l10n.locationDisabledMessage;
      case PermissionKind.microphone:
        return l10n.microphonePermissionDesc;
    }
  }

  /// Runs the flow: check status/cooldown → explanation dialog → system request → optional "Open Settings" if permanently denied.
  static Future<bool> show(
    BuildContext context, {
    required PermissionKind kind,
    String? title,
    String? message,
    String? deniedTitle,
    String? deniedMessage,
    required void Function() onGranted,
    void Function()? onDenied,
  }) async {
    if (!context.mounted) return false;
    final status = await _statusForKind(kind);
    if (status != null && (status.isGranted || status.isLimited)) {
      if (kind == PermissionKind.notification) {
        await NotificationService().requestPermissionAndRefreshToken();
      }
      onGranted();
      return true;
    }
    final storageKey = _storageKey(kind);
    final canAsk = await PermissionPreferences.canAskAgain(
      storageKey,
      cooldown: _cooldown,
    );
    if (status != null && status.isDenied && !canAsk) {
      onDenied?.call();
      return false;
    }
    if (!context.mounted) return false;
    final effectiveTitle = title ?? _titleForKind(context, kind);
    final effectiveMessage = message ?? _messageForKind(context, kind);

    final shouldRequest = await AppAlertDialog.show(
      context,
      title: effectiveTitle,
      message: effectiveMessage,
      confirmLabel: context.l10n.allowAccess,
      cancelLabel: context.l10n.notNow,
      onConfirm: () {},
      onCancel: () {},
      barrierDismissible: false,
    );

    if (!shouldRequest) {
      onDenied?.call();
      return false;
    }
    if (!context.mounted) return false;

    final granted = await _requestSystemPermission(context, kind);
    if (granted) {
      if (kind == PermissionKind.notification) {
        await NotificationService().requestPermissionAndRefreshToken();
      }
      onGranted();
      return true;
    }

    await PermissionPreferences.setLastDeniedAt(storageKey);

    if (!context.mounted) return false;
    final ctx = context;
    final newStatus = await _statusForKind(kind);
    if (newStatus != null && newStatus.isPermanentlyDenied && ctx.mounted) {
      await AppAlertDialog.show(
        ctx,
        title: deniedTitle ?? _deniedTitleForKind(ctx, kind),
        message: deniedMessage ?? _deniedMessageForKind(ctx, kind),
        confirmLabel: ctx.l10n.openSettings,
        cancelLabel: ctx.l10n.cancel,
        onConfirm: () async {
          await openAppSettings();
        },
        onCancel: () {},
        barrierDismissible: true,
      );
    }
    onDenied?.call();
    return false;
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
}
