import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/cache/hls_proxy_cache.dart';
import '../../../core/services/app_shutdown_coordinator.dart';
import '../../../core/services/video_playback_tracker.dart';
import '../presentation/controllers/video_player_pool.dart';

/// Shared lifecycle/visibility policy for pooled platform-video playback.
class PlaybackLifecycleCoordinator {
  const PlaybackLifecycleCoordinator();

  void _runPoolMutation(VoidCallback callback) {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    final phase = SchedulerBinding.instance.schedulerPhase;
    final canRunImmediately =
        phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks;
    if (canRunImmediately) {
      if (AppShutdownCoordinator.instance.isShuttingDown) {
        return;
      }
      callback();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppShutdownCoordinator.instance.isShuttingDown) {
        return;
      }
      callback();
    });
  }

  /// Handles app foreground/background transitions for a pool owner.
  void onAppLifecycleChanged({
    required AppLifecycleState state,
    required VideoPlayerPool pool,
    required String ownerId,
    required bool resumeOnForeground,
    required bool isOwnerVisible,
    required bool isCommentSheetOpen,
  }) {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    if (isVideoBackgroundLifecycleState(state)) {
      _runPoolMutation(() => pool.pauseAll(ownerId: ownerId));
      return;
    }
    if (state == AppLifecycleState.resumed &&
        resumeOnForeground &&
        isOwnerVisible &&
        !isCommentSheetOpen) {
      if (Platform.isIOS) {
        // iOS kills the local HLS proxy socket while the app is suspended, so a
        // plain playCurrent() resumes a controller pointing at a dead port.
        // Revive the proxy and rebuild the window first.
        _runPoolMutation(() {
          unawaited(_recoverPlaybackAfterIosResume(pool, ownerId));
        });
      } else {
        _runPoolMutation(() => pool.playCurrent(ownerId: ownerId));
      }
    }
  }

  /// Restarts the local HLS proxy (new port, disk cache preserved) and rebuilds
  /// the pool's controllers so playback recovers after an iOS background→
  /// foreground cycle. See [VideoPlayerPool.rebuildForResume].
  Future<void> _recoverPlaybackAfterIosResume(
    VideoPlayerPool pool,
    String ownerId,
  ) async {
    final before = kDebugMode ? HlsProxyCache.instance.debugStats() : '';
    await HlsProxyCache.instance.restart();
    if (kDebugMode) {
      debugPrint(
        '[PlaybackLifecycle] iOS resume proxy restart '
        'before=$before after=${HlsProxyCache.instance.debugStats()}',
      );
    }
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    await pool.rebuildForResume(ownerId: ownerId);
  }

  /// Handles owner surface visibility changes (e.g. tab visibility).
  void onSurfaceVisibilityChanged({
    required VideoPlayerPool pool,
    required String ownerId,
    required bool wasVisible,
    required bool isVisible,
    required bool isCommentSheetOpen,
    bool seekToStartOnResume = true,
  }) {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    if (wasVisible == isVisible) return;
    if (wasVisible && !isVisible) {
      _runPoolMutation(() => pool.pauseAll(ownerId: ownerId));
      return;
    }
    if (!wasVisible && isVisible && !isCommentSheetOpen) {
      _runPoolMutation(() {
        if (seekToStartOnResume) {
          pool.seekTo(Duration.zero, ownerId: ownerId);
        }
        pool.playCurrent(ownerId: ownerId);
      });
    }
  }

  /// Handles top-route changes where one path owns playback (feed shell).
  void onTopRouteChanged({
    required VideoPlayerPool pool,
    required String ownerId,
    required String currentPath,
    required String ownerPath,
    String? previousPath,
    required bool isCommentSheetOpen,
    bool seekToStartOnOwnerResume = true,
  }) {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    if (currentPath != ownerPath) {
      if (!isCommentSheetOpen) {
        _runPoolMutation(() => pool.pauseAll(ownerId: ownerId));
      }
      return;
    }
    if (previousPath != null &&
        previousPath != ownerPath &&
        !isCommentSheetOpen) {
      _runPoolMutation(() {
        if (seekToStartOnOwnerResume) {
          pool.seekTo(Duration.zero, ownerId: ownerId);
        }
        pool.playCurrent(ownerId: ownerId);
      });
    }
  }
}
