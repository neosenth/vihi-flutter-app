import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'dart:ui' show Offset, Size;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/util/user_facing_error.dart';
import '../../domain/overlay_layer.dart';
import '../../domain/video_editor_callbacks.dart';
import '../../domain/video_editor_composition.dart';
import '../../domain/video_editor_config.dart';
import '../../domain/video_segment.dart';
import '../../data/video_export_native.dart';
import '../../data/video_export_service.dart';
import '../providers/video_editor_provider.dart';
import '../widgets/overlay_rasterizer.dart';
import '../widgets/video_editor_playback_bar.dart';
import '../widgets/video_editor_preview.dart';
import '../widgets/video_editor_timeline.dart';
import '../widgets/video_editor_tool_panels.dart';
import '../widgets/video_editor_tools_bar.dart'
    show VideoEditorEditAction, VideoEditorToolsBar;

/// Reusable video editor screen. Takes [config] and [callbacks]; no dependency on create_post or routes.
class VideoEditorScreen extends ConsumerStatefulWidget {
  final VideoEditorConfig config;
  final VideoEditorCallbacks callbacks;

  const VideoEditorScreen({
    super.key,
    required this.config,
    required this.callbacks,
  });

  @override
  ConsumerState<VideoEditorScreen> createState() => _VideoEditorScreenState();
}

class _VideoEditorScreenState extends ConsumerState<VideoEditorScreen>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  final ValueNotifier<Duration> _currentPosition = ValueNotifier(Duration.zero);
  String? _selectedLayerId;
  Size? _scaleStartSize;
  Offset? _lastLocalFocal;

  /// Preview-first (collapsible) mode only.
  String? _pendingMusicPath;
  String? _pendingVoiceoverPath;
  double _expansion = 0.0;
  double _dragStartExpansion = 0.0;
  double _dragStartDy = 0.0;
  bool _hasExpandedOnce = false;
  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;

  /// When true, tools bar shows edit row (Back, Delete, Reorder, Crop, Split, Replace).
  bool _isEditToolsExpanded = false;
  String? _selectedTimelineSegmentId;
  String? _activePlaybackSegmentId;
  bool _isSwitchingPlaybackSegment = false;
  int _playbackSwitchRequestId = 0;
  Duration? _pendingSeekDuringSwitch;
  bool _isTogglingPlayback = false;
  bool _isSeeking = false;
  Duration? _pendingSeek;

  String _newSegmentId() => 'seg_${DateTime.now().microsecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _snapController.addStatusListener(_onSnapStatus);
    _expansion = widget.config.showSwipeUpPreviewFirst ? 0.0 : 1.0;
    _hasExpandedOnce = !widget.config.showSwipeUpPreviewFirst;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final path = widget.config.initialVideoPath;
      if (path == null || path.isEmpty) return;
      if (!widget.config.showSwipeUpPreviewFirst) {
        ref.read(videoEditorProvider.notifier).reset();
      }
      _initVideo(path);
    });
  }

  Future<void> _initVideo(String path) async {
    final file = File(path);
    if (!file.existsSync()) return;
    final controller = VideoPlayerController.file(file);
    _controller = controller;
    controller.addListener(_onControllerUpdate);
    try {
      await controller.initialize();
      if (!mounted) return;
      final duration = controller.value.duration;
      final segment = VideoSegment(
        id: _newSegmentId(),
        videoPath: path,
        trimStart: Duration.zero,
        trimEnd: duration,
      );
      if (widget.config.showSwipeUpPreviewFirst) {
        ref.read(videoEditorProvider.notifier).reset();
        ref.read(videoEditorProvider.notifier).setSegments([segment]);
        _selectedTimelineSegmentId = segment.id;
        _activePlaybackSegmentId = segment.id;
        if (_pendingMusicPath != null) {
          ref
              .read(videoEditorProvider.notifier)
              .setMusicPath(_pendingMusicPath);
        }
        if (_pendingVoiceoverPath != null) {
          ref
              .read(videoEditorProvider.notifier)
              .setVoiceoverPath(_pendingVoiceoverPath);
        }
        controller.setLooping(false);
        await controller.pause();
      } else {
        ref.read(videoEditorProvider.notifier).setSegments([segment]);
        _selectedTimelineSegmentId = segment.id;
        _activePlaybackSegmentId = segment.id;
      }
      _currentPosition.value = controller.value.position;
      setState(() {});
    } catch (_) {
      if (mounted) setState(() {});
    }
  }

  void _onControllerUpdate() {
    if (!mounted || _controller == null || _isSwitchingPlaybackSegment) return;
    final comp = ref.read(videoEditorProvider);
    final segment =
        _segmentById(comp, _activePlaybackSegmentId) ?? comp.primarySegment;
    if (segment == null) return;
    final local = _controller!.value.position;
    final startOffset = _segmentTimelineStart(comp, segment.id);
    final abs = startOffset + (local - segment.trimStart);
    final clampedAbs = abs < Duration.zero
        ? Duration.zero
        : (abs > comp.totalDuration ? comp.totalDuration : abs);
    _currentPosition.value = clampedAbs;
    final trimEnd = segment.trimEnd;
    if (trimEnd > Duration.zero &&
        local >= trimEnd &&
        _controller!.value.isPlaying) {
      _advanceToNextSegment();
    }
  }

  @override
  void dispose() {
    _playbackSwitchRequestId++;
    _snapController.removeStatusListener(_onSnapStatus);
    if (_snapAnimation != null) {
      _snapAnimation!.removeListener(_onSnapTick);
    }
    _snapController.dispose();
    _controller?.removeListener(_onControllerUpdate);
    _controller?.dispose();
    _controller = null;
    _currentPosition.dispose();
    super.dispose();
  }

  void _onSnapTick() {
    if (_snapAnimation != null && mounted) {
      setState(() => _expansion = _snapAnimation!.value);
    }
  }

  void _onSnapStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _snapAnimation != null) {
      _snapAnimation!.removeListener(_onSnapTick);
      _snapAnimation = null;
    }
  }

  void _onVerticalDragStart(DragStartDetails details) {
    if (_snapController.isAnimating) {
      _snapController.stop();
      _snapController.reset();
      if (_snapAnimation != null) {
        _snapAnimation!.removeListener(_onSnapTick);
        _snapAnimation = null;
      }
    }
    _dragStartExpansion = _expansion;
    _dragStartDy = details.globalPosition.dy;
  }

  void _onVerticalDragUpdate(DragUpdateDetails details, double viewportHeight) {
    if (viewportHeight <= 0) return;
    final dy = details.globalPosition.dy;
    final delta = _dragStartDy - dy;
    final expansionDelta = delta / viewportHeight;
    setState(() {
      _expansion = (_dragStartExpansion + expansionDelta).clamp(0.0, 1.0);
      if (_expansion >= 0.5) _hasExpandedOnce = true;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details, double viewportHeight) {
    final vy = details.velocity.pixelsPerSecond.dy;
    const velocityThreshold = 50.0;
    final target = vy < -velocityThreshold
        ? 1.0
        : (vy > velocityThreshold ? 0.0 : (_expansion > 0.25 ? 1.0 : 0.0));
    if (target >= 0.5) _hasExpandedOnce = true;
    if ((target - _expansion).abs() < 0.001) return;
    if (_snapAnimation != null) {
      _snapAnimation!.removeListener(_onSnapTick);
    }
    _snapAnimation = Tween<double>(
      begin: _expansion,
      end: target,
    ).animate(CurvedAnimation(parent: _snapController, curve: Curves.easeOut));
    _snapAnimation!.addListener(_onSnapTick);
    _snapController.forward(from: 0);
  }

  void _onExploreAudio() {
    showExploreAudioSheet(
      context,
      audioProvider: widget.config.audioProvider,
      onMusicSelected: (path) {
        if (!mounted) return;
        _pendingMusicPath = path;
        ref.read(videoEditorProvider.notifier).setMusicPath(path);
        setState(() {});
      },
      onVoiceoverRecorded: (path) {
        if (!mounted) return;
        _pendingVoiceoverPath = path;
        ref.read(videoEditorProvider.notifier).setVoiceoverPath(path);
        setState(() {});
      },
    );
  }

  /// Expands to edit mode (used when Next is tapped in preview mode).
  void _expandToEditMode() {
    if (_expansion >= 1.0) return;
    setState(() => _hasExpandedOnce = true);
    if (_snapAnimation != null) {
      _snapAnimation!.removeListener(_onSnapTick);
      _snapAnimation = null;
    }
    _snapAnimation = Tween<double>(
      begin: _expansion,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _snapController, curve: Curves.easeOut));
    _snapAnimation!.addListener(_onSnapTick);
    _snapController.forward(from: 0);
  }

  String? _activeSegmentId(VideoEditorComposition composition) {
    if (!composition.hasSegments) return null;
    final requested = _selectedTimelineSegmentId;
    if (requested != null &&
        composition.segments.any((s) => s.id == requested)) {
      return requested;
    }
    return composition.primarySegment?.id;
  }

  VideoSegment? _segmentById(VideoEditorComposition composition, String? id) {
    if (id == null) return null;
    for (final seg in composition.segments) {
      if (seg.id == id) return seg;
    }
    return null;
  }

  Duration _segmentTimelineStart(
    VideoEditorComposition composition,
    String segmentId,
  ) {
    var cursor = Duration.zero;
    for (final seg in composition.segments) {
      if (seg.id == segmentId) return cursor;
      cursor += seg.duration;
    }
    return Duration.zero;
  }

  Future<void> _switchToSegment(
    VideoSegment segment, {
    Duration? localPosition,
    bool autoplay = false,
  }) async {
    final requestId = ++_playbackSwitchRequestId;
    _isSwitchingPlaybackSegment = true;
    _isSeeking = false;
    _pendingSeek = null;
    final composition = ref.read(videoEditorProvider);
    final active = _segmentById(composition, _activePlaybackSegmentId);
    final canReuseController =
        _controller != null &&
        _controller!.value.isInitialized &&
        active != null &&
        active.videoPath == segment.videoPath;
    VideoPlayerController? newController;
    try {
      final targetLocal = (localPosition ?? segment.trimStart);
      final safeLocal = targetLocal < segment.trimStart
          ? segment.trimStart
          : (targetLocal > segment.trimEnd ? segment.trimEnd : targetLocal);

      if (canReuseController) {
        final reused = _controller!;
        await reused.seekTo(safeLocal);
        _activePlaybackSegmentId = segment.id;
        _selectedTimelineSegmentId ??= segment.id;
        if (autoplay) {
          if (!reused.value.isPlaying) await reused.play();
        } else if (reused.value.isPlaying) {
          await reused.pause();
        }
        if (mounted) setState(() {});
        return;
      }

      newController = VideoPlayerController.file(File(segment.videoPath));
      await newController.initialize();
      if (!mounted || requestId != _playbackSwitchRequestId) {
        newController.removeListener(_onControllerUpdate);
        await newController.dispose();
        return;
      }
      await newController.seekTo(safeLocal);
      newController.addListener(_onControllerUpdate);
      final prev = _controller;
      _controller = newController;
      _activePlaybackSegmentId = segment.id;
      _selectedTimelineSegmentId ??= segment.id;
      if (prev != null) {
        try {
          if (prev.value.isPlaying) await prev.pause();
        } catch (_) {}
        prev.removeListener(_onControllerUpdate);
        try {
          await prev.dispose();
        } catch (_) {}
      }
      if (autoplay) await newController.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (newController != null) {
        newController.removeListener(_onControllerUpdate);
        try {
          await newController.dispose();
        } catch (_) {}
      }
    } finally {
      if (requestId == _playbackSwitchRequestId) {
        _isSwitchingPlaybackSegment = false;
        final pending = _pendingSeekDuringSwitch;
        _pendingSeekDuringSwitch = null;
        if (pending != null) {
          _onSeek(pending);
        }
      }
    }
  }

  Future<void> _advanceToNextSegment() async {
    if (_isSwitchingPlaybackSegment) return;
    final composition = ref.read(videoEditorProvider);
    final currentId = _activePlaybackSegmentId;
    if (currentId == null || composition.segments.isEmpty) return;
    final currentIndex = composition.segments.indexWhere(
      (s) => s.id == currentId,
    );
    if (currentIndex < 0) return;
    if (currentIndex + 1 < composition.segments.length) {
      final next = composition.segments[currentIndex + 1];
      final timelineStart = _segmentTimelineStart(composition, next.id);
      _currentPosition.value = timelineStart;
      await _switchToSegment(
        next,
        localPosition: next.trimStart,
        autoplay: true,
      );
      return;
    }
    // End of composition.
    final c = _controller;
    if (c != null && c.value.isPlaying) {
      await c.pause();
    }
    _currentPosition.value = composition.totalDuration;
    if (mounted) setState(() {});
  }

  Future<Duration?> _readVideoDuration(String path) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    final probe = VideoPlayerController.file(file);
    try {
      await probe.initialize();
      return probe.value.duration;
    } catch (_) {
      return null;
    } finally {
      await probe.dispose();
    }
  }

  Future<void> _onReplaceSelectedSegment(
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
    final duration = await _readVideoDuration(path);
    if (duration == null || !mounted) return;
    ref
        .read(videoEditorProvider.notifier)
        .replaceSegment(segmentId, path, duration);
    final updated = ref.read(videoEditorProvider);
    final replaced = _segmentById(updated, segmentId);
    if (replaced != null && _activePlaybackSegmentId == segmentId) {
      final timelineStart = _segmentTimelineStart(updated, segmentId);
      _currentPosition.value = timelineStart;
      await _switchToSegment(
        replaced,
        localPosition: replaced.trimStart,
        autoplay: false,
      );
    } else {
      if (mounted) setState(() {});
    }
  }

  Future<void> _onDeleteSelectedSegment(
    VideoEditorComposition composition,
    String segmentId,
  ) async {
    final wasActive = _activePlaybackSegmentId == segmentId;
    ref.read(videoEditorProvider.notifier).removeSegment(segmentId);
    final updated = ref.read(videoEditorProvider);
    if (!mounted) return;
    if (!updated.hasSegments) {
      _playbackSwitchRequestId++;
      _isSwitchingPlaybackSegment = false;
      _pendingSeekDuringSwitch = null;
      _selectedTimelineSegmentId = null;
      _activePlaybackSegmentId = null;
      _controller?.removeListener(_onControllerUpdate);
      try {
        await _controller?.pause();
      } catch (_) {}
      try {
        await _controller?.dispose();
      } catch (_) {}
      _controller = null;
      _currentPosition.value = Duration.zero;
      setState(() {});
      return;
    }
    _selectedTimelineSegmentId = _activeSegmentId(updated);
    if (wasActive) {
      final fallback =
          _segmentById(updated, _selectedTimelineSegmentId) ??
          updated.primarySegment;
      if (fallback != null) {
        _currentPosition.value = _segmentTimelineStart(updated, fallback.id);
        await _switchToSegment(
          fallback,
          localPosition: fallback.trimStart,
          autoplay: false,
        );
      }
    }
    setState(() {});
  }

  void _onSplitSelectedSegment(
    VideoEditorComposition composition,
    String segmentId,
  ) {
    final mapped = composition.mapAbsoluteToSegmentTime(_currentPosition.value);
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
    final active = updated.mapAbsoluteToSegmentTime(_currentPosition.value);
    _selectedTimelineSegmentId = active?.segment.id;
    setState(() {});
  }

  void _onEditAction(VideoEditorEditAction action) {
    final composition = ref.read(videoEditorProvider);
    final segmentId = _activeSegmentId(composition);
    switch (action) {
      case VideoEditorEditAction.replace:
        if (composition.hasSegments && segmentId != null) {
          _onReplaceSelectedSegment(composition, segmentId);
        } else {
          _onReplaceVideo();
        }
        break;
      case VideoEditorEditAction.delete:
        if (composition.hasSegments && segmentId != null) {
          _onDeleteSelectedSegment(composition, segmentId);
        } else {
          ref.read(videoEditorProvider.notifier).clearSegments();
          setState(() {});
        }
        break;
      case VideoEditorEditAction.crop:
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Use the white handles on the timeline to trim.'),
            ),
          );
        }
        break;
      case VideoEditorEditAction.reorder:
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Reorder is not available with a single clip. Coming in a future update.',
              ),
            ),
          );
        }
        break;
      case VideoEditorEditAction.split:
        if (composition.hasSegments && segmentId != null) {
          _onSplitSelectedSegment(composition, segmentId);
        } else if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Split coming soon')));
        }
        break;
    }
  }

  void _togglePlayPause() async {
    if (_isTogglingPlayback) return; // re-entrant guard
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    _isTogglingPlayback = true;
    try {
      final comp = ref.read(videoEditorProvider);
      final segment =
          _segmentById(comp, _activePlaybackSegmentId) ?? comp.primarySegment;
      if (segment == null) return;
      if (c.value.isPlaying) {
        await c.pause();
      } else {
        final timelineEnd = comp.totalDuration;
        if (_currentPosition.value >= timelineEnd &&
            timelineEnd > Duration.zero) {
          _onSeek(Duration.zero);
        } else if (c.value.position >= segment.trimEnd &&
            segment.trimEnd > Duration.zero) {
          await c.seekTo(segment.trimStart);
          _currentPosition.value = _segmentTimelineStart(comp, segment.id);
        }
        await c.play();
      }
      if (mounted) setState(() {});
    } finally {
      _isTogglingPlayback = false;
    }
  }

  void _onSeek(Duration position) {
    final comp = ref.read(videoEditorProvider);
    if (!comp.hasSegments) return;
    final total = comp.totalDuration;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (position > total ? total : position);
    if (_isSwitchingPlaybackSegment) {
      _currentPosition.value = clamped;
      _pendingSeekDuringSwitch = clamped;
      return;
    }
    final mapped = comp.mapAbsoluteToSegmentTime(clamped);
    if (mapped == null) return;
    _currentPosition.value = clamped;
    final activeId = _activePlaybackSegmentId;
    final shouldAutoplay = _controller?.value.isPlaying ?? false;
    if (activeId == mapped.segment.id &&
        _controller != null &&
        _controller!.value.isInitialized) {
      if (!_isSeeking) {
        _performSerializedSeek(mapped.localTime);
      } else {
        _pendingSeek = mapped.localTime;
      }
      if (shouldAutoplay && !_controller!.value.isPlaying) {
        _controller!.play();
      }
      setState(() {});
      return;
    }
    _switchToSegment(
      mapped.segment,
      localPosition: mapped.localTime,
      autoplay: shouldAutoplay,
    );
  }

  Future<void> _performSerializedSeek(Duration localTime) async {
    _isSeeking = true;
    try {
      if (_controller != null && _controller!.value.isInitialized) {
        await _controller!.seekTo(localTime);
      }
    } catch (_) {
      // ignore
    } finally {
      if (mounted) {
        if (_pendingSeek != null) {
          final next = _pendingSeek!;
          _pendingSeek = null;
          _performSerializedSeek(next);
        } else {
          _isSeeking = false;
        }
      }
    }
  }

  Future<void> _onReplaceVideo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );
    if (!mounted || result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null || path.isEmpty) return;
    _playbackSwitchRequestId++;
    _isSwitchingPlaybackSegment = false;
    _pendingSeekDuringSwitch = null;
    _controller?.removeListener(_onControllerUpdate);
    try {
      await _controller?.pause();
    } catch (_) {}
    try {
      await _controller?.dispose();
    } catch (_) {}
    _controller = null;
    setState(() {});
    await _initVideo(path);
  }

  Future<void> _onExport() async {
    final composition = ref.read(videoEditorProvider);
    if (composition.segments.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Add a video first')));
      }
      return;
    }

    if (!mounted) return;

    // Show preparing dialog
    bool dialogOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 20),
            Text('Preparing…'),
          ],
        ),
      ),
    ).then((_) {
      // If dialog is dismissed by user (back button), update flag
      dialogOpen = false;
    });

    String? overlayPath;
    try {
      final tempDir = await getTemporaryDirectory();
      final cacheDir = await getApplicationCacheDirectory();
      final sandboxRoots = [tempDir.path, cacheDir.path];
      if (composition.layers.isNotEmpty) {
        // Layer start/end times determine visibility at this instant via overlayLayerVisibleAt.
        // Export uses this single overlay frame for the full video; per-frame overlay would require native changes.
        final total = composition.totalDuration;
        Duration atTime = Duration.zero;
        if (total > Duration.zero) {
          final pos = _currentPosition.value;
          if (pos < Duration.zero) {
            atTime = Duration.zero;
          } else if (pos > total) {
            atTime = total;
          } else {
            atTime = pos;
          }
        }
        overlayPath = await rasterizeOverlayToPngAtTime(
          context,
          composition,
          atTime,
          sandboxRoots: sandboxRoots,
        );
      }
      if (!mounted) return;

      // Close the preparing dialog to proceed
      if (dialogOpen) {
        Navigator.of(context).pop(context);
        dialogOpen = false;
      }

      await widget.callbacks.onExportRequested(composition);
      if (!mounted) return;

      widget.callbacks.onExportStarted();
      final (file, nativeError) = await VideoExportService().export(
        composition,
        overlayPngPath: overlayPath,
        onSessionStarted: (sessionToken) =>
            widget.callbacks.onExportSessionStarted(sessionToken),
        onProgress: widget.callbacks.onExportProgress,
      );
      if (file != null) {
        widget.callbacks.onExport(file);
      } else {
        assert(() {
          debugPrint(
            'VideoEditor: export returned null (VideoExportService.export)',
          );
          return true;
        }());
        final msg = VideoExportNative.mapExportError(nativeError);
        widget.callbacks.onExportFailed(msg);

        // We do NOT show snackbar here if callbacks handled it, but VideoEditorScreen doesn't know.
        // However, standard behavior is to show snackbar.
        // Importantly, we do NOT pop anything here.
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
        }
      }
    } catch (e, st) {
      assert(() {
        debugPrint('VideoEditor: export error: $e');
        debugPrint('VideoEditor: $st');
        return true;
      }());
      if (mounted) {
        // Only pop if the dialog is still open.
        // If we are past the point where dialog was closed (e.g. during export),
        // we must NOT pop, as that would close the Export screen.
        if (dialogOpen) {
          Navigator.of(context).pop(context);
          dialogOpen = false;
        }

        final msg = userFacingErrorMessage(
          e,
          genericMessage: 'Export failed. Please try again.',
        );
        widget.callbacks.onExportFailed(msg);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (overlayPath != null) {
        try {
          File(overlayPath).deleteSync();
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final composition = ref.watch(videoEditorProvider);
    return _buildUnifiedLayout(context, composition);
  }

  Widget _buildUnifiedLayout(
    BuildContext context,
    VideoEditorComposition composition,
  ) {
    final media = MediaQuery.of(context);
    final statusBarHeight = media.padding.top;
    final bottomPadding = media.padding.bottom;
    final screenWidth = media.size.width;
    final safeHeight = media.size.height - statusBarHeight - bottomPadding;

    // Preview mode (expansion == 0): video is 9:16 at full width, flush to top.
    final preview916Height = (screenWidth * 16 / 9).clamp(0.0, safeHeight);

    // Edit mode (expansion == 1): bottom panel expands for tools.
    final minBottom = 80.0;
    final preferredMaxBottom = safeHeight * 0.6;
    final maxBottom = preferredMaxBottom < minBottom
        ? minBottom
        : preferredMaxBottom;
    final editTopHeight = (safeHeight - maxBottom).clamp(0.0, double.infinity);

    // Interpolate between preview and edit based on _expansion.
    final topHeight =
        preview916Height + _expansion * (editTopHeight - preview916Height);
    final bottomHeight = safeHeight - topHeight;

    // Opacity helpers for mode transitions.
    final previewOverlayOpacity = (1.0 - _expansion * 5).clamp(0.0, 1.0);
    final editOverlayOpacity = _expansion.clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: true,
        bottom: true,
        child: Column(
          children: [
            // ── Top: resizable video preview ───────────────────────────
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragStart: _onVerticalDragStart,
              onVerticalDragUpdate: (d) => _onVerticalDragUpdate(d, safeHeight),
              onVerticalDragEnd: (d) => _onVerticalDragEnd(d, safeHeight),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
                child: SizedBox(
                  height: topHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // ── Video preview (always VideoEditorPreview) ──
                      if (_controller != null &&
                          _controller!.value.isInitialized)
                        ValueListenableBuilder<Duration>(
                          valueListenable: _currentPosition,
                          builder: (context, position, _) {
                            return VideoEditorPreview(
                              controller: _controller,
                              composition: composition,
                              currentPosition: position,
                              selectedLayerId: _selectedLayerId,
                              onLayerTap: (id) =>
                                  setState(() => _selectedLayerId = id),
                              onLayerMove: (id, newRect) {
                                final found = composition.layers
                                    .where((l) => l.id == id)
                                    .toList();
                                if (found.isEmpty) return;
                                final layer = found.first;
                                ref
                                    .read(videoEditorProvider.notifier)
                                    .updateLayer(
                                      id,
                                      layer.copyWithPositionSize(
                                        newRect.topLeft,
                                        newRect.size,
                                      ),
                                    );
                              },
                              onLayerScaleStart: (id, details, context) {
                                final box =
                                    context.findRenderObject() as RenderBox?;
                                if (box == null) return;
                                final found = composition.layers
                                    .where((l) => l.id == id)
                                    .toList();
                                if (found.isEmpty) return;
                                final layer = found.first;
                                _scaleStartSize = layer.rect.size;
                                _lastLocalFocal = box.globalToLocal(
                                  details.focalPoint,
                                );
                              },
                              onLayerScaleUpdate:
                                  (id, details, context, canvasW, canvasH) {
                                    if (_scaleStartSize == null ||
                                        _lastLocalFocal == null) {
                                      return;
                                    }
                                    final box =
                                        context.findRenderObject()
                                            as RenderBox?;
                                    if (box == null) return;
                                    final currentLocal = box.globalToLocal(
                                      details.focalPoint,
                                    );
                                    final delta =
                                        currentLocal - _lastLocalFocal!;
                                    final found = composition.layers
                                        .where((l) => l.id == id)
                                        .toList();
                                    if (found.isEmpty) return;
                                    final layer = found.first;
                                    final newLeft = layer.rect.left + delta.dx;
                                    final newTop = layer.rect.top + delta.dy;
                                    final newPos = Offset(newLeft, newTop);
                                    final isPinch = details.pointerCount >= 2;
                                    final newW = isPinch
                                        ? (_scaleStartSize!.width *
                                                  details.scale)
                                              .clamp(24.0, canvasW)
                                        : _scaleStartSize!.width;
                                    final newH = isPinch
                                        ? (_scaleStartSize!.height *
                                                  details.scale)
                                              .clamp(24.0, canvasH)
                                        : _scaleStartSize!.height;
                                    final newRect = Rect.fromLTWH(
                                      newPos.dx,
                                      newPos.dy,
                                      newW,
                                      newH,
                                    );
                                    OverlayLayer updated;
                                    if (layer is TextLayer) {
                                      final tl = layer;
                                      updated = tl.copyWith(
                                        position: newPos,
                                        rect: newRect,
                                        fontSize: isPinch
                                            ? (tl.fontSize * details.scale)
                                                  .clamp(8.0, 200.0)
                                            : tl.fontSize,
                                      );
                                    } else {
                                      updated = layer.copyWithPositionSize(
                                        newPos,
                                        Size(newW, newH),
                                      );
                                    }
                                    _lastLocalFocal = currentLocal;
                                    ref
                                        .read(videoEditorProvider.notifier)
                                        .updateLayer(id, updated);
                                  },
                              onDeselect: () {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (!mounted) return;
                                  setState(() {
                                    _selectedLayerId = null;
                                    _scaleStartSize = null;
                                    _lastLocalFocal = null;
                                  });
                                });
                              },
                              onLayerDelete: (id) {
                                ref
                                    .read(videoEditorProvider.notifier)
                                    .removeLayer(id);
                                setState(() => _selectedLayerId = null);
                              },
                            );
                          },
                        )
                      else
                        const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white54,
                          ),
                        ),

                      // ── Preview-mode overlays (fade out as expansion increases) ──
                      if (previewOverlayOpacity > 0) ...[
                        Positioned(
                          top: 8,
                          left: 8,
                          child: IgnorePointer(
                            ignoring: _expansion >= 0.2,
                            child: Opacity(
                              opacity: previewOverlayOpacity,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                onPressed: () => widget.callbacks.onCancel(),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 56,
                          left: 24,
                          right: 24,
                          child: IgnorePointer(
                            ignoring: _expansion >= 0.2,
                            child: Opacity(
                              opacity: previewOverlayOpacity,
                              child: Center(
                                child: Material(
                                  color: const Color(0xFF2C2C2E),
                                  borderRadius: BorderRadius.circular(24),
                                  child: InkWell(
                                    onTap: _onExploreAudio,
                                    borderRadius: BorderRadius.circular(24),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: Colors.white12,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: const Icon(
                                              Icons.music_note,
                                              color: Colors.white70,
                                              size: 18,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          const Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Explore audio',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                'Tap to browse',
                                                style: TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.chevron_right,
                                            color: Colors.white54,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (!_hasExpandedOnce)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 48,
                            child: IgnorePointer(
                              child: Opacity(
                                opacity: previewOverlayOpacity,
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.keyboard_arrow_up,
                                        color: Colors.white70,
                                        size: 36,
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Swipe up to edit',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],

                      // ── Edit-mode overlays (fade in as expansion increases) ──
                      Positioned(
                        top: 8,
                        left: 8,
                        child: IgnorePointer(
                          ignoring: _expansion < 0.2,
                          child: Opacity(
                            opacity: editOverlayOpacity,
                            child: IconButton(
                              icon: const CircleAvatar(
                                radius: 18,
                                backgroundColor: Color(0xFF2C2C2E),
                                child: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Colors.white,
                                ),
                              ),
                              onPressed: () {
                                if (_snapAnimation != null) {
                                  _snapAnimation!.removeListener(_onSnapTick);
                                }
                                _snapAnimation =
                                    Tween<double>(
                                      begin: _expansion,
                                      end: 0.0,
                                    ).animate(
                                      CurvedAnimation(
                                        parent: _snapController,
                                        curve: Curves.easeOut,
                                      ),
                                    );
                                _snapAnimation!.addListener(_onSnapTick);
                                _snapController.forward(from: 0);
                              },
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IgnorePointer(
                          ignoring: _expansion < 0.2,
                          child: Opacity(
                            opacity: editOverlayOpacity,
                            child: IconButton(
                              onPressed: _onExport,
                              icon: const CircleAvatar(
                                radius: 18,
                                backgroundColor: Color(0xFF0A84FF),
                                child: Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Bottom: tools panel ───────────────────────────────────
            Container(
              height: bottomHeight,
              decoration: const BoxDecoration(color: Colors.black),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: _onVerticalDragStart,
                onVerticalDragUpdate: (d) =>
                    _onVerticalDragUpdate(d, safeHeight),
                onVerticalDragEnd: (d) => _onVerticalDragEnd(d, safeHeight),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      child: Opacity(
                        opacity: _expansion.clamp(0.0, 1.0),
                        child: IgnorePointer(
                          ignoring: _expansion < 0.3,
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              const SizedBox(height: 8),
                              VideoEditorPlaybackBar(
                                isInitialized:
                                    _controller?.value.isInitialized ?? false,
                                isPlaying:
                                    _controller?.value.isPlaying ?? false,
                                currentPositionNotifier: _currentPosition,
                                composition: composition,
                                onTogglePlayPause: _togglePlayPause,
                                canUndo: ref
                                    .read(videoEditorProvider.notifier)
                                    .canUndo,
                                canRedo: ref
                                    .read(videoEditorProvider.notifier)
                                    .canRedo,
                                onUndo: () => ref
                                    .read(videoEditorProvider.notifier)
                                    .undo(),
                                onRedo: () => ref
                                    .read(videoEditorProvider.notifier)
                                    .redo(),
                              ),
                              Expanded(
                                child: VideoEditorTimeline(
                                  currentPosition: _currentPosition.value,
                                  currentPositionNotifier: _currentPosition,
                                  composition: composition,
                                  selectedSegmentId: _activeSegmentId(
                                    composition,
                                  ),
                                  onSegmentSelected: (id) => setState(
                                    () => _selectedTimelineSegmentId = id,
                                  ),
                                  onSeek: _onSeek,
                                  onSegmentTrimChange:
                                      (segmentId, start, end) => ref
                                          .read(videoEditorProvider.notifier)
                                          .setSegmentTrim(
                                            segmentId,
                                            start,
                                            end,
                                          ),
                                  onReplaceVideo: _onReplaceVideo,
                                  onAddAudio: () =>
                                      _onToolTap(VideoEditorTool.audio),
                                  onAddText: () =>
                                      _onToolTap(VideoEditorTool.text),
                                  onMuteOriginal: (m) => ref
                                      .read(videoEditorProvider.notifier)
                                      .setMuteOriginal(m),
                                  onMuteMusic: (m) => ref
                                      .read(videoEditorProvider.notifier)
                                      .setMuteMusic(m),
                                  onMuteVoiceover: (m) => ref
                                      .read(videoEditorProvider.notifier)
                                      .setMuteVoiceover(m),
                                  onAudioTrackMuteToggle: (trackId, muted) =>
                                      ref
                                          .read(videoEditorProvider.notifier)
                                          .toggleAudioTrackMute(trackId),
                                  onOverlayTrackTap: (layerId) => setState(
                                    () => _selectedLayerId = layerId,
                                  ),
                                  isPlaying:
                                      _controller?.value.isPlaying ?? false,
                                  onUserScrollStart: () {
                                    if (_controller?.value.isPlaying == true) {
                                      _controller?.pause();
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      color: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: SizedBox(
                        height: 56,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Opacity(
                              opacity: (1 - _expansion).clamp(0.0, 1.0),
                              child: IgnorePointer(
                                ignoring: _expansion >= 0.5,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: FilledButton(
                                          onPressed: _expandToEditMode,
                                          style: FilledButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF0A84FF,
                                            ),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 12,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text('Next'),
                                              SizedBox(width: 4),
                                              Icon(
                                                Icons.arrow_forward,
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Opacity(
                              opacity: _expansion >= 0.8
                                  ? ((_expansion - 0.8) / 0.2).clamp(0.0, 1.0)
                                  : 0.0,
                              child: IgnorePointer(
                                ignoring: _expansion < 0.8,
                                child: VideoEditorToolsBar(
                                  config: widget.config,
                                  onToolTap: _onToolTap,
                                  isEditMode: _isEditToolsExpanded,
                                  onBack: () => setState(
                                    () => _isEditToolsExpanded = false,
                                  ),
                                  onEditAction: _onEditAction,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onToolTap(VideoEditorTool tool) {
    final notifier = ref.read(videoEditorProvider.notifier);
    switch (tool) {
      case VideoEditorTool.edit:
        setState(() => _isEditToolsExpanded = true);
        break;
      case VideoEditorTool.text:
        showTextToolSheet(
          context,
          onAddTextLayer: (layer) {
            final added = notifier.addLayer(layer);
            if (!added && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Maximum overlay limit reached')),
              );
            }
          },
        );
        break;
      case VideoEditorTool.sticker:
        showStickerPickerSheet(
          context,
          onAddStickerLayer: (layer) {
            final added = notifier.addLayer(layer);
            if (!added && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Maximum overlay limit reached')),
              );
            }
          },
        );
        break;
      case VideoEditorTool.reorder:
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Reorder is not available with a single clip. Coming in a future update.',
              ),
            ),
          );
        }
        break;
      case VideoEditorTool.filters:
        showFiltersSheet(
          context,
          currentFilterId: ref.read(videoEditorProvider).filterId,
          onFilterSelected: (id) => notifier.setFilterId(id),
        );
        break;
      case VideoEditorTool.drawing:
        showDrawingCanvas(
          context,
          onAddDrawingLayer: (layer) {
            final added = notifier.addLayer(layer);
            if (!added && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Maximum overlay limit reached')),
              );
            }
          },
        );
        break;
      case VideoEditorTool.audio:
        pickAudioFile(
          context,
          onMusicSelected: (path) => notifier.setMusicPath(path),
        );
        break;
      case VideoEditorTool.voice:
        showVoiceRecordSheet(
          context,
          onVoiceoverRecorded: (path) => notifier.setVoiceoverPath(path),
        );
        break;
      case VideoEditorTool.adj:
        showAdjSheet(
          context,
          initialBrightness: ref.read(videoEditorProvider).brightness,
          initialContrast: ref.read(videoEditorProvider).contrast == 0
              ? 1.0
              : ref.read(videoEditorProvider).contrast,
          onAdjChanged: (b, c) => notifier.setAdj(brightness: b, contrast: c),
        );
        break;
      case VideoEditorTool.links:
      case VideoEditorTool.captions:
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Coming soon')));
        }
        break;
    }
  }
}
