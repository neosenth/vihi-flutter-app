import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import 'camera_cleanup_error_classifier.dart';
import 'telemetry_service.dart';

Future<void> disposeCameraControllerSafely(
  CameraController? controller, {
  required String reason,
}) async {
  if (controller == null) {
    return;
  }

  try {
    await controller.dispose();
  } catch (error, stackTrace) {
    if (isExpectedCameraXPreviewSurfaceDisposeError(error)) {
      if (kDebugMode) {
        debugPrint('Suppressed CameraX preview dispose race: $error');
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('Camera controller dispose error: $error');
    }
    unawaited(
      TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: reason,
      ),
    );
  }
}
