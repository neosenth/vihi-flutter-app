import 'package:flutter/widgets.dart';

import '../presentation/controllers/video_player_pool.dart';

/// Shared lifecycle/visibility policy for pooled platform-video playback.
class PlaybackLifecycleCoordinator {
  const PlaybackLifecycleCoordinator();

  /// Handles app foreground/background transitions for a pool owner.
  void onAppLifecycleChanged({
    required AppLifecycleState state,
    required VideoPlayerPool pool,
    required bool resumeOnForeground,
    required bool isOwnerVisible,
    required bool isCommentSheetOpen,
  }) {
    if (state == AppLifecycleState.paused) {
      if (!isCommentSheetOpen) {
        pool.pauseAll();
      }
      return;
    }
    if (state == AppLifecycleState.resumed &&
        resumeOnForeground &&
        isOwnerVisible &&
        !isCommentSheetOpen) {
      pool.playCurrent();
    }
  }

  /// Handles owner surface visibility changes (e.g. tab visibility).
  void onSurfaceVisibilityChanged({
    required VideoPlayerPool pool,
    required bool wasVisible,
    required bool isVisible,
    required bool isCommentSheetOpen,
    bool seekToStartOnResume = true,
  }) {
    if (wasVisible == isVisible) return;
    if (wasVisible && !isVisible) {
      pool.pauseAll();
      return;
    }
    if (!wasVisible && isVisible && !isCommentSheetOpen) {
      if (seekToStartOnResume) {
        pool.seekTo(Duration.zero);
      }
      pool.playCurrent();
    }
  }

  /// Handles top-route changes where one path owns playback (feed shell).
  void onTopRouteChanged({
    required VideoPlayerPool pool,
    required String currentPath,
    required String ownerPath,
    String? previousPath,
    required bool isCommentSheetOpen,
    bool seekToStartOnOwnerResume = true,
  }) {
    if (currentPath != ownerPath) {
      if (!isCommentSheetOpen) {
        pool.pauseAll();
      }
      return;
    }
    if (previousPath != null &&
        previousPath != ownerPath &&
        !isCommentSheetOpen) {
      if (seekToStartOnOwnerResume) {
        pool.seekTo(Duration.zero);
      }
      pool.playCurrent();
    }
  }
}
