import 'package:connectrpc/connect.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/core/services/telemetry_service.dart';

void main() {
  final shutdownCoordinator = AppShutdownCoordinator.instance;
  final telemetry = TelemetryService.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  test('suppresses expected shutdown cancellation errors', () async {
    expect(
      telemetry.shouldSuppressExpectedShutdownErrorForTest(
        ConnectException(Code.canceled, 'ChatStream paused'),
      ),
      isFalse,
    );

    await shutdownCoordinator.beginExit(
      beforeExit: () async {},
      exitApp: () async {},
    );

    expect(
      telemetry.shouldSuppressExpectedShutdownErrorForTest(
        ConnectException(Code.canceled, 'ChatStream paused'),
      ),
      isTrue,
    );
    expect(
      telemetry.shouldSuppressExpectedShutdownErrorForTest(
        StateError('A VideoPlayerController was used after being disposed.'),
      ),
      isTrue,
    );
  });
}
