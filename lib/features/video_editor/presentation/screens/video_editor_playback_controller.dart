import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/services/shutdown_aware_video_controller.dart';
import '../../domain/video_editor_composition.dart';
import '../../domain/video_segment.dart';
import '../providers/video_editor_provider.dart';

/// Mixin that encapsulates all video-playback logic (controller management,
/// seeking, play/pause, segment switching, auto-advance).
///
/// The host [State] must provide:
///  - [controller] / [setController]
///  - [currentPosition] ValueNotifier
///  - [activePlaybackSegmentId] / [selectedTimelineSegmentId]
///  - [isSwitchingPlaybackSegment] / [pendingSeekDuringSwitch]
///  - [ref] from ConsumerState
mixin VideoEditorPlaybackMixin<T extends StatefulWidget> on State<T> {
  // ── Abstract getters the host must expose ──────────────────────────

  VideoPlayerController? get controller;
  set controller(VideoPlayerController? c);

  ValueNotifier<Duration> get currentPosition;

  String? get activePlaybackSegmentId;
  set activePlaybackSegmentId(String? id);

  String? get selectedTimelineSegmentId;
  set selectedTimelineSegmentId(String? id);

  bool get isSwitchingPlaybackSegment;
  set isSwitchingPlaybackSegment(bool v);

  int get playbackSwitchRequestId;
  set playbackSwitchRequestId(int v);

  Duration? get pendingSeekDuringSwitch;
  set pendingSeekDuringSwitch(Duration? d);

  /// Must return [ref] from ConsumerState.
  WidgetRef get ref;

  // ── Helpers ────────────────────────────────────────────────────────

  VideoSegment? segmentById(VideoEditorComposition c, String? id) {
    if (id == null) return null;
    for (final seg in c.segments) {
      if (seg.id == id) return seg;
    }
    return null;
  }

  Duration segmentTimelineStart(VideoEditorComposition c, String segmentId) {
    var cursor = Duration.zero;
    for (final seg in c.segments) {
      if (seg.id == segmentId) return cursor;
      cursor += seg.duration;
    }
    return Duration.zero;
  }

  String? activeSegmentId(VideoEditorComposition composition) {
    if (!composition.hasSegments) return null;
    final requested = selectedTimelineSegmentId;
    if (requested != null &&
        composition.segments.any((s) => s.id == requested)) {
      return requested;
    }
    return composition.primarySegment?.id;
  }

  // ── Controller update listener ─────────────────────────────────────

  void onControllerUpdate() {
    if (!mounted || controller == null || isSwitchingPlaybackSegment) return;
    final comp = ref.read(videoEditorProvider);
    final segment =
        segmentById(comp, activePlaybackSegmentId) ?? comp.primarySegment;
    if (segment == null) return;
    final local = controller!.value.position;
    final startOffset = segmentTimelineStart(comp, segment.id);
    final abs = startOffset + (local - segment.trimStart);
    final clampedAbs = abs < Duration.zero
        ? Duration.zero
        : (abs > comp.totalDuration ? comp.totalDuration : abs);
    currentPosition.value = clampedAbs;
    final trimEnd = segment.trimEnd;
    if (trimEnd > Duration.zero &&
        local >= trimEnd &&
        controller!.value.isPlaying) {
      advanceToNextSegment();
    }
  }

  // ── Play / Pause ───────────────────────────────────────────────────

  void togglePlayPause() {
    final c = controller;
    if (c == null || !c.value.isInitialized) return;
    if (isSwitchingPlaybackSegment) return;
    final comp = ref.read(videoEditorProvider);
    final segment =
        segmentById(comp, activePlaybackSegmentId) ?? comp.primarySegment;
    if (segment == null) return;
    if (c.value.isPlaying) {
      unawaited(pauseShutdownAwareVideoController(c));
    } else {
      final timelineEnd = comp.totalDuration;
      if (currentPosition.value >= timelineEnd && timelineEnd > Duration.zero) {
        onSeek(Duration.zero);
      } else if (c.value.position >= segment.trimEnd &&
          segment.trimEnd > Duration.zero) {
        c.seekTo(segment.trimStart);
        currentPosition.value = segmentTimelineStart(comp, segment.id);
      }
      unawaited(playShutdownAwareVideoController(c));
    }
    setState(() {});
  }

  // ── Seek ───────────────────────────────────────────────────────────

  void onSeek(Duration position) {
    final comp = ref.read(videoEditorProvider);
    if (!comp.hasSegments) return;
    final total = comp.totalDuration;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (position > total ? total : position);
    if (isSwitchingPlaybackSegment) {
      currentPosition.value = clamped;
      pendingSeekDuringSwitch = clamped;
      return;
    }
    final mapped = comp.mapAbsoluteToSegmentTime(clamped);
    if (mapped == null) return;
    currentPosition.value = clamped;
    final activeId = activePlaybackSegmentId;
    final shouldAutoplay = controller?.value.isPlaying ?? false;
    if (activeId == mapped.segment.id &&
        controller != null &&
        controller!.value.isInitialized) {
      controller!.seekTo(mapped.localTime);
      if (shouldAutoplay && !controller!.value.isPlaying) {
        unawaited(playShutdownAwareVideoController(controller));
      }
      setState(() {});
      return;
    }
    switchToSegment(
      mapped.segment,
      localPosition: mapped.localTime,
      autoplay: shouldAutoplay,
    );
  }

  // ── Segment switching ──────────────────────────────────────────────

  Future<void> switchToSegment(
    VideoSegment segment, {
    Duration? localPosition,
    bool autoplay = false,
  }) async {
    final requestId = ++playbackSwitchRequestId;
    isSwitchingPlaybackSegment = true;
    final composition = ref.read(videoEditorProvider);
    final active = segmentById(composition, activePlaybackSegmentId);
    final canReuseController =
        controller != null &&
        controller!.value.isInitialized &&
        active != null &&
        active.videoPath == segment.videoPath;
    VideoPlayerController? newController;
    try {
      final targetLocal = (localPosition ?? segment.trimStart);
      final safeLocal = targetLocal < segment.trimStart
          ? segment.trimStart
          : (targetLocal > segment.trimEnd ? segment.trimEnd : targetLocal);

      if (canReuseController) {
        final reused = controller!;
        await reused.seekTo(safeLocal);
        activePlaybackSegmentId = segment.id;
        selectedTimelineSegmentId ??= segment.id;
        if (autoplay) {
          if (!reused.value.isPlaying) {
            await playShutdownAwareVideoController(reused);
          }
        } else if (reused.value.isPlaying) {
          await pauseShutdownAwareVideoController(reused);
        }
        if (mounted) setState(() {});
        return;
      }

      newController = createShutdownAwareFileVideoController(
        File(segment.videoPath),
      );
      final initialized = await initializeShutdownAwareVideoController(
        newController,
      );
      if (!initialized) {
        await disposeShutdownAwareVideoController(
          newController,
          pauseFirst: false,
        );
        return;
      }
      if (!mounted || requestId != playbackSwitchRequestId) {
        newController.removeListener(onControllerUpdate);
        await disposeShutdownAwareVideoController(
          newController,
          pauseFirst: false,
        );
        return;
      }
      await newController.seekTo(safeLocal);
      newController.addListener(onControllerUpdate);
      final prev = controller;
      controller = newController;
      activePlaybackSegmentId = segment.id;
      selectedTimelineSegmentId ??= segment.id;
      if (prev != null) {
        prev.removeListener(onControllerUpdate);
        await disposeShutdownAwareVideoController(prev);
      }
      if (autoplay) {
        await playShutdownAwareVideoController(newController);
      }
      if (mounted) setState(() {});
    } catch (_) {
      if (newController != null) {
        newController.removeListener(onControllerUpdate);
        await disposeShutdownAwareVideoController(
          newController,
          pauseFirst: false,
        );
      }
    } finally {
      if (requestId == playbackSwitchRequestId) {
        isSwitchingPlaybackSegment = false;
        final pending = pendingSeekDuringSwitch;
        pendingSeekDuringSwitch = null;
        if (pending != null) {
          onSeek(pending);
        }
      }
    }
  }

  // ── Auto-advance to next segment ───────────────────────────────────

  Future<void> advanceToNextSegment() async {
    if (isSwitchingPlaybackSegment) return;
    final composition = ref.read(videoEditorProvider);
    final currentId = activePlaybackSegmentId;
    if (currentId == null || composition.segments.isEmpty) return;
    final currentIndex = composition.segments.indexWhere(
      (s) => s.id == currentId,
    );
    if (currentIndex < 0) return;
    if (currentIndex + 1 < composition.segments.length) {
      final next = composition.segments[currentIndex + 1];
      final timelineStart = segmentTimelineStart(composition, next.id);
      currentPosition.value = timelineStart;
      await switchToSegment(
        next,
        localPosition: next.trimStart,
        autoplay: true,
      );
      return;
    }
    // End of composition.
    final c = controller;
    if (c != null && c.value.isPlaying) {
      await pauseShutdownAwareVideoController(c);
    }
    currentPosition.value = composition.totalDuration;
    if (mounted) setState(() {});
  }

  // ── Probe video duration ───────────────────────────────────────────

  Future<Duration?> readVideoDuration(String path) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    final probe = createShutdownAwareFileVideoController(file);
    try {
      final initialized = await initializeShutdownAwareVideoController(probe);
      if (!initialized) {
        return null;
      }
      return probe.value.duration;
    } catch (_) {
      return null;
    } finally {
      await disposeShutdownAwareVideoController(probe, pauseFirst: false);
    }
  }
}
