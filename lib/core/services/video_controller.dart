import 'dart:async';
import 'dart:io';

import 'package:video_player/video_player.dart';

import 'app_shutdown_coordinator.dart';
import 'video_playback_tracker.dart';

bool get isAppShuttingDown => AppShutdownCoordinator.instance.isShuttingDown;

VideoPlayerController createFileVideoController(
  File file, {
  VideoPlayerOptions? videoPlayerOptions,
}) {
  final controller = VideoPlayerController.file(
    file,
    videoPlayerOptions: videoPlayerOptions,
  );
  VideoPlaybackTracker.instance.register(controller);
  return controller;
}

VideoPlayerController createNetworkVideoController(
  Uri uri, {
  VideoFormat? formatHint,
  VideoPlayerOptions? videoPlayerOptions,
}) {
  final controller = VideoPlayerController.networkUrl(
    uri,
    formatHint: formatHint,
    videoPlayerOptions: videoPlayerOptions,
  );
  VideoPlaybackTracker.instance.register(controller);
  return controller;
}

Future<bool> initializeVideoController(VideoPlayerController controller) async {
  VideoPlaybackTracker.instance.register(controller);
  if (AppShutdownCoordinator.instance.isShuttingDown) {
    return false;
  }
  await controller.initialize();
  return !AppShutdownCoordinator.instance.isShuttingDown;
}

Future<bool> configureVideoController(
  VideoPlayerController controller, {
  bool looping = false,
  bool autoplay = false,
}) async {
  final initialized = await initializeVideoController(controller);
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
    await playVideoController(controller);
  }
  return !AppShutdownCoordinator.instance.isShuttingDown;
}

Future<void> pauseVideoController(VideoPlayerController? controller) async {
  if (controller == null) {
    return;
  }
  await VideoPlaybackTracker.instance.pause(controller);
}

Future<void> playVideoController(VideoPlayerController? controller) async {
  if (controller == null) {
    return;
  }
  await VideoPlaybackTracker.instance.play(controller);
}

Future<void> disposeVideoController(
  VideoPlayerController? controller, {
  bool pauseFirst = true,
}) async {
  if (controller == null) {
    return;
  }
  final coordinator = AppShutdownCoordinator.instance;
  if (pauseFirst && !coordinator.isDetached) {
    await pauseVideoController(controller);
  }
  VideoPlaybackTracker.instance.unregister(controller);
  if (coordinator.isDetached) {
    return;
  }
  try {
    await controller.dispose();
  } catch (_) {}
}

void disposeVideoControllerSoon(
  VideoPlayerController? controller, {
  bool pauseFirst = true,
}) {
  unawaited(disposeVideoController(controller, pauseFirst: pauseFirst));
}
