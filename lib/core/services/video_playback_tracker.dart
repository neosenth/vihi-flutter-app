import 'dart:async';
import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

import 'app_shutdown_coordinator.dart';
import 'app_wake_lock.dart';

bool isVideoBackgroundLifecycleState(AppLifecycleState state) {
  return state == AppLifecycleState.inactive ||
      state == AppLifecycleState.hidden ||
      state == AppLifecycleState.paused ||
      state == AppLifecycleState.detached;
}

class VideoPlaybackTracker with WidgetsBindingObserver {
  VideoPlaybackTracker._();

  static final VideoPlaybackTracker instance = VideoPlaybackTracker._();

  final Map<VideoPlayerController, _TrackedVideoController> _tracked =
      LinkedHashMap<VideoPlayerController, _TrackedVideoController>.identity();

  bool _isObservingLifecycle = false;
  bool _isForeground = true;

  void register(VideoPlayerController controller) {
    if (_tracked.containsKey(controller)) {
      _syncController(controller);
      return;
    }

    _syncInitialLifecycleState();

    late final VoidCallback listener;
    listener = () => _syncController(controller);
    _tracked[controller] = _TrackedVideoController(listener);
    controller.addListener(listener);
    _ensureObservingLifecycle();
    _syncController(controller);
  }

  Future<void> play(VideoPlayerController controller) async {
    register(controller);
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    try {
      await controller.play();
    } catch (_) {}
    _syncController(controller);
  }

  Future<void> pause(VideoPlayerController? controller) async {
    if (controller == null) {
      return;
    }
    register(controller);
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      _syncController(controller);
      return;
    }
    try {
      await controller.pause();
    } catch (_) {}
    _syncController(controller);
  }

  void unregister(VideoPlayerController? controller) {
    if (controller == null) {
      return;
    }
    final tracked = _tracked.remove(controller);
    if (tracked == null) {
      _maybeStopObservingLifecycle();
      return;
    }
    try {
      controller.removeListener(tracked.listener);
    } catch (_) {}
    _releaseWakeLock(tracked);
    _maybeStopObservingLifecycle();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    handleAppLifecycleStateChanged(state);
  }

  void handleAppLifecycleStateChanged(AppLifecycleState state) {
    if (isVideoBackgroundLifecycleState(state)) {
      _isForeground = false;
      unawaited(pauseAllForAppBackground());
      return;
    }
    if (state == AppLifecycleState.resumed) {
      _isForeground = true;
      _syncAllControllers();
    }
  }

  Future<void> pauseAllForAppBackground() async {
    final controllers = List<VideoPlayerController>.from(_tracked.keys);
    for (final controller in controllers) {
      final tracked = _tracked[controller];
      if (tracked == null) {
        continue;
      }
      _releaseWakeLock(tracked);
      final value = _safeValue(controller);
      if (value == null || !value.isPlaying) {
        continue;
      }
      try {
        await controller.pause();
      } catch (_) {}
      _syncController(controller);
    }
  }

  void _syncController(VideoPlayerController controller) {
    final tracked = _tracked[controller];
    if (tracked == null) {
      return;
    }
    if (_shouldHoldWakeLock(controller)) {
      _acquireWakeLock(controller, tracked);
    } else {
      _releaseWakeLock(tracked);
    }
  }

  bool _shouldHoldWakeLock(VideoPlayerController controller) {
    if (!_isForeground || AppShutdownCoordinator.instance.isShuttingDown) {
      return false;
    }
    final value = _safeValue(controller);
    if (value == null) {
      return false;
    }
    return value.isInitialized &&
        value.isPlaying &&
        !value.hasError &&
        !value.isCompleted;
  }

  VideoPlayerValue? _safeValue(VideoPlayerController controller) {
    try {
      return controller.value;
    } catch (_) {
      return null;
    }
  }

  void _acquireWakeLock(
    VideoPlayerController controller,
    _TrackedVideoController tracked,
  ) {
    if (tracked.wakeLockToken != null || tracked.pendingWakeLock != null) {
      return;
    }
    final pending = AppWakeLock.instance.acquire(reason: 'video_playback');
    tracked.pendingWakeLock = pending;
    unawaited(
      pending.then((token) {
        final current = _tracked[controller];
        if (!identical(current, tracked) ||
            !identical(tracked.pendingWakeLock, pending)) {
          unawaited(token.release());
          return;
        }
        tracked.pendingWakeLock = null;
        if (_shouldHoldWakeLock(controller)) {
          tracked.wakeLockToken = token;
        } else {
          unawaited(token.release());
        }
      }),
    );
  }

  void _releaseWakeLock(_TrackedVideoController tracked) {
    final token = tracked.wakeLockToken;
    if (token != null) {
      tracked.wakeLockToken = null;
      unawaited(token.release());
    }

    final pending = tracked.pendingWakeLock;
    if (pending != null) {
      tracked.pendingWakeLock = null;
      unawaited(pending.then((token) => token.release()));
    }
  }

  void _syncAllControllers() {
    final controllers = List<VideoPlayerController>.from(_tracked.keys);
    for (final controller in controllers) {
      _syncController(controller);
    }
  }

  void _syncInitialLifecycleState() {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null) {
      return;
    }
    _isForeground = state == AppLifecycleState.resumed;
  }

  void _ensureObservingLifecycle() {
    if (_isObservingLifecycle) {
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _isObservingLifecycle = true;
  }

  void _maybeStopObservingLifecycle() {
    if (!_isObservingLifecycle || _tracked.isNotEmpty) {
      return;
    }
    WidgetsBinding.instance.removeObserver(this);
    _isObservingLifecycle = false;
  }

  @visibleForTesting
  int get debugTrackedControllerCount => _tracked.length;

  @visibleForTesting
  Future<void> resetForTest() async {
    if (_isObservingLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
      _isObservingLifecycle = false;
    }
    final entries =
        List<MapEntry<VideoPlayerController, _TrackedVideoController>>.from(
          _tracked.entries,
        );
    _tracked.clear();
    for (final entry in entries) {
      try {
        entry.key.removeListener(entry.value.listener);
      } catch (_) {}
      _releaseWakeLock(entry.value);
    }
    _isForeground = true;
    await Future<void>.delayed(Duration.zero);
  }
}

class _TrackedVideoController {
  _TrackedVideoController(this.listener);

  final VoidCallback listener;
  AppWakeLockToken? wakeLockToken;
  Future<AppWakeLockToken>? pendingWakeLock;
}
