import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../domain/video_editor_composition.dart';
import '../../domain/video_segment.dart';
import '../providers/video_editor_provider.dart';
import 'video_editor_playback_controller.dart';

/// Mixin that encapsulates segment-level operations (replace, delete, split,
/// edit-action dispatch) so they don't clutter the main screen state.
///
/// Requires the host to also use [VideoEditorPlaybackMixin].
mixin VideoEditorSegmentOps<T extends StatefulWidget> on State<T> {
  // ── Abstract surface the host must provide ─────────────────────────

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

  WidgetRef get ref;

  // ── Delegate to playback mixin ─────────────────────────────────────

  VideoSegment? segmentById(VideoEditorComposition c, String? id);
  Duration segmentTimelineStart(VideoEditorComposition c, String segmentId);
  String? activeSegmentId(VideoEditorComposition composition);
  void onControllerUpdate();
  Future<void> switchToSegment(
    VideoSegment segment, {
    Duration? localPosition,
    bool autoplay,
  });
  void onSeek(Duration position);
  Future<Duration?> readVideoDuration(String path);
  Future<void> onReplaceVideo();

  // ── Replace ────────────────────────────────────────────────────────

  Future<void> onReplaceSelectedSegment(
    VideoEditorComposition composition,
    String segmentId,
  ) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );
    if (!mounted || result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null || path.isEmpty) return;
    final duration = await readVideoDuration(path);
    if (duration == null || !mounted) return;
    ref
        .read(videoEditorProvider.notifier)
        .replaceSegment(segmentId, path, duration);
    final updated = ref.read(videoEditorProvider);
    final replaced = segmentById(updated, segmentId);
    if (replaced != null && activePlaybackSegmentId == segmentId) {
      final timelineStart = segmentTimelineStart(updated, segmentId);
      currentPosition.value = timelineStart;
      await switchToSegment(
        replaced,
        localPosition: replaced.trimStart,
        autoplay: false,
      );
    } else {
      if (mounted) setState(() {});
    }
  }

  // ── Delete ─────────────────────────────────────────────────────────

  Future<void> onDeleteSelectedSegment(
    VideoEditorComposition composition,
    String segmentId,
  ) async {
    final wasActive = activePlaybackSegmentId == segmentId;
    ref.read(videoEditorProvider.notifier).removeSegment(segmentId);
    final updated = ref.read(videoEditorProvider);
    if (!mounted) return;
    if (!updated.hasSegments) {
      playbackSwitchRequestId++;
      isSwitchingPlaybackSegment = false;
      pendingSeekDuringSwitch = null;
      selectedTimelineSegmentId = null;
      activePlaybackSegmentId = null;
      controller?.removeListener(onControllerUpdate);
      try {
        await controller?.pause();
      } catch (_) {}
      try {
        await controller?.dispose();
      } catch (_) {}
      controller = null;
      currentPosition.value = Duration.zero;
      setState(() {});
      return;
    }
    selectedTimelineSegmentId = activeSegmentId(updated);
    if (wasActive) {
      final fallback =
          segmentById(updated, selectedTimelineSegmentId) ??
          updated.primarySegment;
      if (fallback != null) {
        currentPosition.value = segmentTimelineStart(updated, fallback.id);
        await switchToSegment(
          fallback,
          localPosition: fallback.trimStart,
          autoplay: false,
        );
      }
    }
    setState(() {});
  }

  // ── Split ──────────────────────────────────────────────────────────

  void onSplitSelectedSegment(
    VideoEditorComposition composition,
    String segmentId,
  ) {
    final mapped = composition.mapAbsoluteToSegmentTime(currentPosition.value);
    if (mapped == null || mapped.segment.id != segmentId) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Move playhead inside selected segment to split.'),
          ),
        );
      }
      return;
    }
    ref
        .read(videoEditorProvider.notifier)
        .splitSegment(segmentId, mapped.localTime);
    final updated = ref.read(videoEditorProvider);
    final active = updated.mapAbsoluteToSegmentTime(currentPosition.value);
    selectedTimelineSegmentId = active?.segment.id;
    setState(() {});
  }
}
