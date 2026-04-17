import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/camera_cleanup_error_classifier.dart';
import 'package:vihi/core/services/safe_camera_controller_disposal.dart';

const _cameraXPreviewDisposeMessage =
    'java.lang.IllegalStateException: '
    'releaseFlutterSurfaceTexture() cannot be called if the '
    'flutterSurfaceProducer for the camera preview has not yet been initialized.';

class _ThrowingCameraController extends CameraController {
  _ThrowingCameraController(this.error)
    : super(
        const CameraDescription(
          name: '0',
          lensDirection: CameraLensDirection.back,
          sensorOrientation: 90,
        ),
        ResolutionPreset.low,
      );

  final Object error;
  bool didDispose = false;

  @override
  // ignore: must_call_super, this fake simulates plugin disposal failing first.
  Future<void> dispose() async {
    didDispose = true;
    throw error;
  }
}

void main() {
  test('classifies expected CameraX preview surface dispose race', () {
    final error = PlatformException(
      code: 'IllegalStateException',
      message: _cameraXPreviewDisposeMessage,
    );

    expect(isExpectedCameraXPreviewSurfaceDisposeError(error), isTrue);
    expect(
      isExpectedCameraXPreviewSurfaceDisposeError(
        PlatformException(
          code: 'IllegalStateException',
          message: 'camera device failed during capture',
        ),
      ),
      isFalse,
    );
  });

  test('safe dispose consumes expected CameraX preview surface race', () async {
    final controller = _ThrowingCameraController(
      PlatformException(
        code: 'IllegalStateException',
        message: _cameraXPreviewDisposeMessage,
      ),
    );

    await disposeCameraControllerSafely(controller, reason: 'test_camera');

    expect(controller.didDispose, isTrue);
  });
}
