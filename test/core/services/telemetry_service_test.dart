import 'dart:io';

import 'package:connectrpc/connect.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/core/services/telemetry_service.dart';

void main() {
  final shutdownCoordinator = AppShutdownCoordinator.instance;
  final telemetry = TelemetryService.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  test('suppresses expected realtime cancellation during normal pause', () {
    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        ConnectException(Code.canceled, '[NotificationsRealtime] paused'),
      ),
      isTrue,
    );

    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        FlutterError('[canceled] [NotificationsRealtime] paused'),
      ),
      isTrue,
    );

    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        ConnectException(Code.canceled, '[NotificationsRealtime] restarted'),
      ),
      isTrue,
    );

    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        FlutterError('[canceled] [NotificationsRealtime] restarted'),
      ),
      isTrue,
    );

    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        ConnectException(Code.canceled, 'external request canceled'),
      ),
      isFalse,
    );

    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        StateError('A VideoPlayerController was used after being disposed.'),
      ),
      isFalse,
    );
  });

  test('suppresses expected CameraX preview dispose race outside shutdown', () {
    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        PlatformException(
          code: 'IllegalStateException',
          message:
              'java.lang.IllegalStateException: '
              'releaseFlutterSurfaceTexture() cannot be called if the '
              'flutterSurfaceProducer for the camera preview has not yet been initialized.',
        ),
      ),
      isTrue,
    );

    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        PlatformException(
          code: 'IllegalStateException',
          message: 'camera device failed during capture',
        ),
      ),
      isFalse,
    );
  });

  test('classifies transient network errors for non-fatal downgrade', () {
    // The avatar crash: a failed host lookup must be treated as transient so it
    // is recorded non-fatal instead of as a Flutter fatal error.
    expect(
      telemetry.isTransientNetworkErrorForTest(
        const SocketException('Failed host lookup: media.vihi.neosenth.com'),
      ),
      isTrue,
    );
    expect(
      telemetry.isTransientNetworkErrorForTest(
        ConnectException(Code.unavailable, 'stream closed'),
      ),
      isTrue,
    );
    // A genuine programming error must stay fatal.
    expect(
      telemetry.isTransientNetworkErrorForTest(
        StateError('Null check operator used on a null value'),
      ),
      isFalse,
    );
  });

  test('suppresses expected shutdown cleanup errors', () async {
    await shutdownCoordinator.beginExit(
      beforeExit: () async {},
      exitApp: () async {},
    );

    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        ConnectException(Code.canceled, 'ChatStream paused'),
      ),
      isTrue,
    );
    expect(
      telemetry.shouldSuppressExpectedGlobalErrorForTest(
        StateError('A VideoPlayerController was used after being disposed.'),
      ),
      isTrue,
    );
  });
}
