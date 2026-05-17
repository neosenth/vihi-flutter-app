import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/core/services/app_wake_lock.dart';
import 'package:vihi/core/services/video_controller.dart';
import 'package:vihi/core/services/video_playback_tracker.dart';

import '../../helpers/fake_video_player_controller.dart';

Future<void> _flushAsync() async {
  for (var i = 0; i < 4; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppWakeLock wakeLock;
  late int enableCalls;
  late int disableCalls;

  setUp(() async {
    enableCalls = 0;
    disableCalls = 0;
    wakeLock = AppWakeLock(
      enablePlatformWakeLock: () async {
        enableCalls++;
      },
      disablePlatformWakeLock: () async {
        disableCalls++;
      },
    );
    AppWakeLock.debugSetInstance(wakeLock);
    AppShutdownCoordinator.instance.resetForTest();
    await VideoPlaybackTracker.instance.resetForTest();
  });

  tearDown(() async {
    await VideoPlaybackTracker.instance.resetForTest();
    await wakeLock.releaseAllForTest();
    AppWakeLock.debugSetInstance(null);
    AppShutdownCoordinator.instance.resetForTest();
  });

  test('playing video acquires wake lock and pause releases it', () async {
    final controller = FakeVideoPlayerController(dataSource: 'file.mp4');

    expect(await initializeVideoController(controller), isTrue);
    await playVideoController(controller);
    await _flushAsync();

    expect(enableCalls, 1);
    expect(disableCalls, 0);
    expect(wakeLock.debugTokenCount, 1);

    await pauseVideoController(controller);
    await _flushAsync();

    expect(enableCalls, 1);
    expect(disableCalls, 1);
    expect(wakeLock.debugTokenCount, 0);

    await disposeVideoController(controller, pauseFirst: false);
  });

  test('completion and errors release video wake lock', () async {
    final completedController = FakeVideoPlayerController(
      dataSource: 'completed.mp4',
    );
    expect(await initializeVideoController(completedController), isTrue);
    await playVideoController(completedController);
    await _flushAsync();

    completedController.value = completedController.value.copyWith(
      isPlaying: false,
      isCompleted: true,
    );
    await _flushAsync();

    expect(wakeLock.debugTokenCount, 0);
    expect(disableCalls, 1);

    final errorController = FakeVideoPlayerController(dataSource: 'error.mp4');
    expect(await initializeVideoController(errorController), isTrue);
    await playVideoController(errorController);
    await _flushAsync();

    errorController.value = errorController.value.copyWith(
      errorDescription: 'playback failed',
    );
    await _flushAsync();

    expect(wakeLock.debugTokenCount, 0);
    expect(disableCalls, 2);

    await disposeVideoController(completedController, pauseFirst: false);
    await disposeVideoController(errorController, pauseFirst: false);
  });

  test('dispose releases wake lock and unregisters controller', () async {
    final controller = FakeVideoPlayerController(dataSource: 'dispose.mp4');

    expect(await initializeVideoController(controller), isTrue);
    await playVideoController(controller);
    await _flushAsync();

    await disposeVideoController(controller);
    await _flushAsync();

    expect(controller.pauseCalls, 1);
    expect(controller.disposeCalls, 1);
    expect(wakeLock.debugTokenCount, 0);
    expect(disableCalls, 1);
    expect(VideoPlaybackTracker.instance.debugTrackedControllerCount, 0);
  });

  test(
    'background lifecycle pauses playing video and releases wake lock',
    () async {
      final controller = FakeVideoPlayerController(
        dataSource: 'background.mp4',
      );

      expect(await initializeVideoController(controller), isTrue);
      await playVideoController(controller);
      await _flushAsync();

      VideoPlaybackTracker.instance.handleAppLifecycleStateChanged(
        AppLifecycleState.inactive,
      );
      await _flushAsync();

      expect(controller.pauseCalls, 1);
      expect(controller.value.isPlaying, isFalse);
      expect(wakeLock.debugTokenCount, 0);
      expect(disableCalls, 1);

      await disposeVideoController(controller, pauseFirst: false);
    },
  );
}
