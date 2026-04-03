import 'dart:async';
import 'dart:io';

import 'package:video_player/video_player.dart';

import 'app_shutdown_coordinator.dart';

bool get isAppShuttingDown => AppShutdownCoordinator.instance.isShuttingDown;

VideoPlayerController createShutdownAwareFileVideoController(
  File file, {
  VideoPlayerOptions? videoPlayerOptions,
}) {
  return VideoPlayerController.file(
    file,
    videoPlayerOptions: videoPlayerOptions,
  );
}

VideoPlayerController createShutdownAwareNetworkVideoController(
  Uri uri, {
  VideoFormat? formatHint,
  VideoPlayerOptions? videoPlayerOptions,
}) {
  return VideoPlayerController.networkUrl(
    uri,
    formatHint: formatHint,
    videoPlayerOptions: videoPlayerOptions,
  );
}

Future<bool> initializeShutdownAwareVideoController(
  VideoPlayerController controller,
) async {
  if (AppShutdownCoordinator.instance.isShuttingDown) {
    return false;
  }
  await controller.initialize();
  return !AppShutdownCoordinator.instance.isShuttingDown;
}

Future<bool> configureShutdownAwareVideoController(
  VideoPlayerController controller, {
  bool looping = false,
  bool autoplay = false,
}) async {
  final initialized = await initializeShutdownAwareVideoController(controller);
  if (!initialized) {
    return false;
  }
  if (looping) {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return false;
    }
    await controller.setLooping(true);
  }
  if (autoplay) {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return false;
    }
    await controller.play();
  }
  return !AppShutdownCoordinator.instance.isShuttingDown;
}

Future<void> pauseShutdownAwareVideoController(
  VideoPlayerController? controller,
) async {
  if (controller == null) {
    return;
  }
  if (AppShutdownCoordinator.instance.isShuttingDown) {
    return;
  }
  try {
    await controller.pause();
  } catch (_) {}
}

Future<void> playShutdownAwareVideoController(
  VideoPlayerController? controller,
) async {
  if (controller == null) {
    return;
  }
  if (AppShutdownCoordinator.instance.isShuttingDown) {
    return;
  }
  try {
    await controller.play();
  } catch (_) {}
}

Future<void> disposeShutdownAwareVideoController(
  VideoPlayerController? controller, {
  bool pauseFirst = true,
}) async {
  if (controller == null) {
    return;
  }
  final coordinator = AppShutdownCoordinator.instance;
  if (pauseFirst && !coordinator.isDetached) {
    try {
      await controller.pause();
    } catch (_) {}
  }
  if (coordinator.isDetached) {
    return;
  }
  try {
    await controller.dispose();
  } catch (_) {}
}

void disposeShutdownAwareVideoControllerSoon(
  VideoPlayerController? controller, {
  bool pauseFirst = true,
}) {
  unawaited(
    disposeShutdownAwareVideoController(controller, pauseFirst: pauseFirst),
  );
}
