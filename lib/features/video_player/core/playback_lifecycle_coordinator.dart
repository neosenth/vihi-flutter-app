import 'package:flutter/widgets.dart';
import 'package:flutter/scheduler.dart';

import '../presentation/controllers/video_player_pool.dart';

/// Shared lifecycle/visibility policy for pooled platform-video playback.
class PlaybackLifecycleCoordinator {
  const PlaybackLifecycleCoordinator();

  void _runPoolMutation(VoidCallback callback) {
    final phase = SchedulerBinding.instance.schedulerPhase;
    final canRunImmediately =
        phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks;
    if (canRunImmediately) {
      callback();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
    if (state == AppLifecycleState.paused) {
      if (!isCommentSheetOpen) {
        _runPoolMutation(() => pool.pauseAll(ownerId: ownerId));
      }
      return;
    }
    if (state == AppLifecycleState.resumed &&
        resumeOnForeground &&
        isOwnerVisible &&
        !isCommentSheetOpen) {
      _runPoolMutation(() => pool.playCurrent(ownerId: ownerId));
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
