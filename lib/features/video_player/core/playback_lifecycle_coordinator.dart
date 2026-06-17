import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter/scheduler.dart';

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
      if (Platform.isIOS) {
        // iOS kills the local HLS proxy socket while suspended. Flag it so the
        // next time this surface becomes active we revive the proxy first —
        // even if the app is resumed on a different screen (where the resume
        // branch below never fires).
        pool.markProxyMaybeStale();
      }
      _runPoolMutation(() => pool.pauseAll(ownerId: ownerId));
      return;
    }
    if (state == AppLifecycleState.resumed &&
        resumeOnForeground &&
        isOwnerVisible &&
        !isCommentSheetOpen) {
      if (Platform.isIOS) {
        // Resuming straight onto the owning surface: revive the proxy and
        // rebuild the window before playing (a plain playCurrent() would resume
        // a controller pointing at the now-dead port).
        _runPoolMutation(() {
          unawaited(pool.recoverPlayback(ownerId: ownerId));
        });
      } else {
        _runPoolMutation(() => pool.playCurrent(ownerId: ownerId));
      }
    }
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
        // Closes the "backgrounded while another surface was visible" gap: the
        // proxy was flagged stale on background but never revived (the resume
        // branch only fires for the visible owner). Revive it now.
        if (Platform.isIOS && pool.proxyMaybeStale) {
          unawaited(pool.recoverPlayback(ownerId: ownerId));
          return;
        }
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
        if (Platform.isIOS && pool.proxyMaybeStale) {
          unawaited(pool.recoverPlayback(ownerId: ownerId));
          return;
        }
        if (seekToStartOnOwnerResume) {
          pool.seekTo(Duration.zero, ownerId: ownerId);
        }
        pool.playCurrent(ownerId: ownerId);
      });
    }
  }
}
