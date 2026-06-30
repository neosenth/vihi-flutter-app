import 'dart:async';
import 'dart:io';

import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../app.dart';
import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../../core/services/video_controller.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/user_facing_error.dart';
import '../../../create_post/domain/entities/create_post_flow.dart';
import '../../domain/audio_track.dart';
import '../../domain/overlay_layer.dart';
import '../../domain/video_editor_callbacks.dart';
import '../../domain/video_editor_composition.dart';
import '../../domain/video_editor_config.dart';
import '../../domain/video_duration_limit.dart';
import '../../domain/video_segment.dart';
import '../../data/video_export_native.dart';
import '../../data/video_source_materializer.dart';
import '../providers/video_editor_provider.dart';
import '../widgets/editor_floating_icon_button.dart';
import '../widgets/overlay_rasterizer.dart';
import '../widgets/video_editor_playback_bar.dart';
import '../widgets/video_editor_preview.dart';
import '../widgets/video_editor_timeline.dart';
import '../widgets/video_editor_tool_panels.dart';
import '../widgets/video_editor_tools_bar.dart'
    show VideoEditorEditAction, VideoEditorToolsBar;
import '../../../../core/router/app_router.dart';
import 'reorder_segments_screen.dart';
import '../utils/composition_thumbnails.dart';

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
  static const Duration _timelineDragSeekInterval = Duration(milliseconds: 33);
  static const double _editorResizeAxisLockSlop = 10.0;

  VideoPlayerController? _controller;
  String? _controllerVideoPath;
  final ValueNotifier<Duration> _currentPosition = ValueNotifier(Duration.zero);
  String? _selectedLayerId;
  String? _overlayGestureLayerId;
  OverlayLayer? _overlayGestureStartLayer;
  OverlayLayer? _overlayGestureLiveLayer;
  Offset? _overlayGestureStartLocalFocal;
  bool _isEditorResizeGestureActive = false;
  int? _editorResizePointerId;
  Offset? _editorResizePointerStart;
  Offset? _editorResizeLastPointerPosition;
  DateTime? _editorResizeLastPointerTime;
  double _editorResizeVelocityDy = 0.0;
  bool _editorResizePointerIgnored = false;
  final Set<int> _overlayPointerIds = <int>{};

  /// Preview-first (collapsible) mode only.
  String? _pendingMusicPath;
  String? _pendingVoiceoverPath;
  double _expansion = 0.0;
  double _dragStartExpansion = 0.0;
  double _dragStartDy = 0.0;
  bool _hasExpandedOnce = false;
  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;
  String? _filterPreviewThumbnailPath;
  List<String> _timelineThumbPaths = [];

  /// When true, tools bar shows edit row (Back, Delete, Reorder, Crop, Split, Replace).
  bool _isEditToolsExpanded = false;
  bool _isOverlayActive = false;
  String? _selectedTimelineSegmentId;
  String? _activePlaybackSegmentId;
  bool _isSwitchingPlaybackSegment = false;
  int _playbackSwitchRequestId = 0;
  Duration? _pendingSeekDuringSwitch;
  bool _isTogglingPlayback = false;
  bool _isSeeking = false;
  Duration? _pendingSeek;
  Timer? _timelineDragSeekTimer;
  Duration? _pendingTimelineDragSeek;
  Duration? _latestTimelineDragSeekRequest;
  bool _isTimelineDragging = false;
  bool _didPushImmediateTimelineSeekInDrag = false;
  ({String segmentId, Duration start, Duration end})? _activeTrimPreview;
  bool _isBoundaryCorrectingSeek =
      false; // prevents infinite loop in _onControllerUpdate
  bool _isExportFlowBusy = false;
  bool _isPreparingDialogVisible = false;
  bool _allowExitPop = false;
  bool _exitFlowActive = false;
  bool _intentionalExitInProgress = false;
  Object? _activeExportSessionToken;
  bool _isAudioSyncing = false;

  final Map<String, AudioPlayer> _audioPlayers = {};
  AudioPlayer? _musicPlayer;
  AudioPlayer? _voiceoverPlayer;
  DateTime _lastAudioSyncTime = DateTime.now();
  final Object _shutdownHookToken = Object();

  String _newSegmentId() => 'seg_${DateTime.now().microsecondsSinceEpoch}';

  bool get _shouldBlockEditorResizeGesture =>
      _isOverlayActive ||
      _overlayGestureLayerId != null ||
      _overlayPointerIds.isNotEmpty;

  Map<String, OverlayLayer> get _liveLayerOverrides {
    final live = _overlayGestureLiveLayer;
    if (live == null) return const {};
    return {live.id: live};
  }

  @override
  void initState() {
    super.initState();
    AppShutdownCoordinator.instance.registerShutdownHook(
      _shutdownHookToken,
      _shutdownEditorPlayer,
    );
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

  Future<void> _initVideo(String path, {String? assetId}) async {
    final materializedPath =
        await VideoSourceMaterializer.materializeForEditing(
          path,
          assetId: assetId ?? widget.config.initialAssetId,
        );
    if (materializedPath == null || materializedPath.isEmpty) return;
    path = materializedPath;
    final file = File(path);
    if (!file.existsSync()) return;
    final controller = createFileVideoController(file);
    _controller = controller;
    _controllerVideoPath = path;
    controller.addListener(_onControllerUpdate);
    try {
      final initialized = await initializeVideoController(controller);
      if (!initialized) {
        controller.removeListener(_onControllerUpdate);
        await disposeVideoController(controller, pauseFirst: false);
        if (identical(_controller, controller)) {
          _controller = null;
        }
        return;
      }
      if (!mounted) return;
      final duration = controller.value.duration;
      final segment = VideoSegment(
        id: _newSegmentId(),
        videoPath: path,
        assetId: assetId ?? widget.config.initialAssetId,
        trimStart: Duration.zero,
        trimEnd: duration,
        originalDuration: duration,
      );
      if (widget.config.showSwipeUpPreviewFirst) {
        ref.read(videoEditorProvider.notifier).setInitialSegments([segment]);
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
        await pauseVideoController(controller);
      } else {
        ref.read(videoEditorProvider.notifier).setInitialSegments([segment]);
        _selectedTimelineSegmentId = segment.id;
        _activePlaybackSegmentId = segment.id;
      }
      _currentPosition.value = controller.value.position;
      _syncAudioPositions(ref.read(videoEditorProvider));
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

    // ── Enforce trim boundaries every tick ──────────────────────────────
    // When trimStart is snapped forward (e.g. 0.2s → 1s), the player is
    // briefly at a position before trimStart. Without correction the timeline
    // position goes negative and freezes at 0.
    // Guard with _isBoundaryCorrectingSeek so we don't loop on every tick.
    if (!_isBoundaryCorrectingSeek &&
        !_isSeeking &&
        local < segment.trimStart) {
      _isBoundaryCorrectingSeek = true;
      _controller!
          .seekTo(segment.trimStart)
          .then((_) {
            _isBoundaryCorrectingSeek = false;
          })
          .catchError((_) {
            _isBoundaryCorrectingSeek = false;
          });
      return;
    }

    final startOffset = _segmentTimelineStart(comp, segment.id);
    final abs = startOffset + (local - segment.trimStart);
    final clampedAbs = abs < Duration.zero
        ? Duration.zero
        : (abs > comp.totalDuration ? comp.totalDuration : abs);
    _currentPosition.value = clampedAbs;
    _syncAudioPositions(comp);
    final trimEnd = segment.trimEnd;
    if (trimEnd > Duration.zero &&
        local >= trimEnd &&
        _controller!.value.isPlaying) {
      _advanceToNextSegment();
    }
  }

  @override
  void dispose() {
    AppShutdownCoordinator.instance.unregisterShutdownHook(_shutdownHookToken);
    _playbackSwitchRequestId++;
    _snapController.removeStatusListener(_onSnapStatus);
    if (_snapAnimation != null) {
      _snapAnimation!.removeListener(_onSnapTick);
    }
    _snapController.dispose();
    unawaited(_shutdownEditorPlayer(notifyUi: false));
    _timelineDragSeekTimer?.cancel();
    _timelineDragSeekTimer = null;
    _currentPosition.dispose();
    _disposeAudioPlayers();
    if (_filterPreviewThumbnailPath != null) {
      try {
        File(_filterPreviewThumbnailPath!).deleteSync();
      } catch (_) {}
    }
    super.dispose();
  }

  Future<void> _shutdownEditorPlayer({bool notifyUi = true}) async {
    final controller = _controller;
    if (controller == null) {
      _controllerVideoPath = null;
      return;
    }
    controller.removeListener(_onControllerUpdate);
    _controller = null;
    _controllerVideoPath = null;
    if (notifyUi && mounted) {
      setState(() {});
    }
    await disposeVideoController(controller, pauseFirst: !isAppShuttingDown);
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

  void _stopSnapAnimation() {
    if (_snapController.isAnimating) {
      _snapController.stop();
      _snapController.reset();
      if (_snapAnimation != null) {
        _snapAnimation!.removeListener(_onSnapTick);
        _snapAnimation = null;
      }
    }
  }

  void _onEditorResizePointerDown(PointerDownEvent event) {
    if (_editorResizePointerId != null) return;
    _editorResizePointerId = event.pointer;
    _editorResizePointerStart = event.position;
    _editorResizeLastPointerPosition = event.position;
    _editorResizeLastPointerTime = DateTime.now();
    _editorResizeVelocityDy = 0.0;
    _editorResizePointerIgnored = _shouldBlockEditorResizeGesture;
    _isEditorResizeGestureActive = false;
  }

  void _onEditorResizePointerMove(
    PointerMoveEvent event,
    double viewportHeight,
  ) {
    if (event.pointer != _editorResizePointerId ||
        _editorResizePointerIgnored) {
      return;
    }
    if (_shouldBlockEditorResizeGesture) {
      _editorResizePointerIgnored = true;
      _isEditorResizeGestureActive = false;
      return;
    }
    final start = _editorResizePointerStart;
    if (start == null) return;
    final totalPointerDelta = event.position - start;
    if (!_isEditorResizeGestureActive) {
      if (totalPointerDelta.distance < _editorResizeAxisLockSlop) return;
      if (totalPointerDelta.dy.abs() <= totalPointerDelta.dx.abs()) {
        _editorResizePointerIgnored = true;
        return;
      }
      _stopSnapAnimation();
      _isEditorResizeGestureActive = true;
      _dragStartExpansion = _expansion;
      _dragStartDy = start.dy;
    }
    _recordEditorResizeVelocity(event.position);
    if (viewportHeight <= 0) return;
    final dy = event.position.dy;
    final resizeDeltaDy = _dragStartDy - dy;
    final expansionDelta = resizeDeltaDy / viewportHeight;
    setState(() {
      _expansion = (_dragStartExpansion + expansionDelta).clamp(0.0, 1.0);
      if (_expansion >= 0.5) _hasExpandedOnce = true;
    });
  }

  void _recordEditorResizeVelocity(Offset position) {
    final lastPosition = _editorResizeLastPointerPosition;
    final lastTime = _editorResizeLastPointerTime;
    final now = DateTime.now();
    if (lastPosition != null && lastTime != null) {
      final seconds = now.difference(lastTime).inMicroseconds / 1000000.0;
      if (seconds > 0) {
        _editorResizeVelocityDy = (position.dy - lastPosition.dy) / seconds;
      }
    }
    _editorResizeLastPointerPosition = position;
    _editorResizeLastPointerTime = now;
  }

  void _onEditorResizePointerUp(PointerUpEvent event, double viewportHeight) {
    _finishEditorResizePointer(event.pointer, viewportHeight);
  }

  void _onEditorResizePointerCancel(PointerCancelEvent event) {
    if (event.pointer != _editorResizePointerId) return;
    _clearEditorResizePointer();
  }

  void _finishEditorResizePointer(int pointerId, double viewportHeight) {
    if (pointerId != _editorResizePointerId) return;
    final wasActive = _isEditorResizeGestureActive;
    final velocityDy = _editorResizeVelocityDy;
    _clearEditorResizePointer();
    if (!wasActive) return;
    const velocityThreshold = 50.0;
    final target = velocityDy < -velocityThreshold
        ? 1.0
        : (velocityDy > velocityThreshold
              ? 0.0
              : (_expansion > 0.25 ? 1.0 : 0.0));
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

  void _clearEditorResizePointer() {
    _editorResizePointerId = null;
    _editorResizePointerStart = null;
    _editorResizeLastPointerPosition = null;
    _editorResizeLastPointerTime = null;
    _editorResizeVelocityDy = 0.0;
    _editorResizePointerIgnored = false;
    _isEditorResizeGestureActive = false;
  }

  /*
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
      onVoiceoverRecorded: (path, duration) {
        if (!mounted) return;
        _pendingVoiceoverPath = path;
        final notifier = ref.read(videoEditorProvider.notifier);
        notifier.setVoiceoverPath(path);
        if (path != null && duration != null) {
          notifier.addAudioTrack(AudioTrack(
            id: 'vo_${DateTime.now().microsecondsSinceEpoch}',
            path: path,
            startTime: _currentPosition.value,
            endTime: _currentPosition.value + duration,
            type: AudioTrackType.voiceover,
            label: context.l10n.voiceoverTool,
          ));
        }
        setState(() {});
      },
    );
  }
  */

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

  /// Collapses to preview mode (hides timeline when entering full-screen tools like Text).
  void _collapseToPreviewMode() {
    if (_expansion <= 0.0) return;
    if (_snapAnimation != null) {
      _snapAnimation!.removeListener(_onSnapTick);
      _snapAnimation = null;
    }
    _snapAnimation = Tween<double>(
      begin: _expansion,
      end: 0.0,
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
    final canReuseController =
        _controller != null &&
        _controller!.value.isInitialized &&
        _controllerVideoPath == segment.videoPath;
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
          if (!reused.value.isPlaying) {
            await playVideoController(reused);
          }
        } else if (reused.value.isPlaying) {
          await pauseVideoController(reused);
        }
        if (mounted) setState(() {});
        return;
      }

      newController = createFileVideoController(File(segment.videoPath));
      final initialized = await initializeVideoController(newController);
      if (!initialized) {
        await disposeVideoController(newController, pauseFirst: false);
        return;
      }
      if (!mounted || requestId != _playbackSwitchRequestId) {
        newController.removeListener(_onControllerUpdate);
        await disposeVideoController(newController, pauseFirst: false);
        return;
      }
      await newController.seekTo(safeLocal);
      newController.addListener(_onControllerUpdate);
      final prev = _controller;
      _controller = newController;
      _controllerVideoPath = segment.videoPath;
      _activePlaybackSegmentId = segment.id;
      _selectedTimelineSegmentId ??= segment.id;
      if (prev != null) {
        prev.removeListener(_onControllerUpdate);
        await disposeVideoController(prev);
      }
      if (autoplay) {
        await playVideoController(newController);
      }
      if (mounted) setState(() {});
    } catch (_) {
      if (newController != null) {
        newController.removeListener(_onControllerUpdate);
        await disposeVideoController(newController, pauseFirst: false);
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
      await pauseVideoController(c);
    }
    _currentPosition.value = composition.totalDuration;
    if (mounted) setState(() {});
  }

  Future<Duration?> _readVideoDuration(String path) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    final probe = createFileVideoController(file);
    try {
      final initialized = await initializeVideoController(probe);
      if (!initialized) {
        return null;
      }
      return probe.value.duration;
    } catch (_) {
      return null;
    } finally {
      await disposeVideoController(probe, pauseFirst: false);
    }
  }

  Future<void> _onReplaceSelectedSegment(
    VideoEditorComposition composition,
    String segmentId,
  ) async {
    if (!mounted) return;
    final AssetEntity? asset = await context.push<AssetEntity>(
      AppRoutes.addPost,
      extra: AddPostRouteArgs(isPicker: true, title: context.l10n.replaceVideo),
    );
    if (!mounted || asset == null) return;
    final file = await asset.file;
    if (!mounted || file == null) return;
    final rawPath = file.path;
    if (rawPath.isEmpty) return;
    final path = await VideoSourceMaterializer.materializeForEditing(
      rawPath,
      assetId: asset.id,
    );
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
      await _shutdownEditorPlayer();
      _currentPosition.value = Duration.zero;
      if (mounted) {
        Navigator.of(context).pop();
      }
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
          SnackBar(content: Text(context.l10n.splitPlayheadInsideSegment)),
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
            SnackBar(content: Text(context.l10n.trimWithTimelineHandles)),
          );
        }
        break;
      case VideoEditorEditAction.reorder:
        _onReorderClip();
        break;
      case VideoEditorEditAction.split:
        if (composition.hasSegments && segmentId != null) {
          _onSplitSelectedSegment(composition, segmentId);
        } else if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.splitComingSoon)));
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
        await pauseVideoController(c);
        _pauseAudio();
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
        await _syncAudioPositions(comp);
        await playVideoController(c);
        _playAudio(comp);
      }
      if (mounted) setState(() {});
    } finally {
      _isTogglingPlayback = false;
    }
  }

  VideoEditorComposition _compositionWithActiveTrimPreview(
    VideoEditorComposition composition,
  ) {
    final preview = _activeTrimPreview;
    if (preview == null) return composition;
    return composition.copyWith(
      segments: composition.segments
          .map(
            (segment) => segment.id == preview.segmentId
                ? segment.copyWith(
                    trimStart: preview.start,
                    trimEnd: preview.end,
                  )
                : segment,
          )
          .toList(growable: false),
    );
  }

  void _onSeek(Duration position) {
    final comp = _compositionWithActiveTrimPreview(
      ref.read(videoEditorProvider),
    );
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
    _syncAudioPositions(comp);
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
        unawaited(playVideoController(_controller));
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

  void _scheduleTimelineDragSeekFlush() {
    if (_timelineDragSeekTimer?.isActive ?? false) return;
    _timelineDragSeekTimer = Timer(_timelineDragSeekInterval, () {
      _timelineDragSeekTimer = null;
      final target = _pendingTimelineDragSeek;
      _pendingTimelineDragSeek = null;
      if (target != null) {
        _onSeek(target);
      }
      if (_isTimelineDragging && _pendingTimelineDragSeek != null) {
        _scheduleTimelineDragSeekFlush();
      }
    });
  }

  void _onTimelineSeek(Duration position) {
    _latestTimelineDragSeekRequest = position;
    if (!_isTimelineDragging) {
      _onSeek(position);
      return;
    }
    if (!_didPushImmediateTimelineSeekInDrag) {
      _didPushImmediateTimelineSeekInDrag = true;
      _onSeek(position);
      return;
    }
    _pendingTimelineDragSeek = position;
    _scheduleTimelineDragSeekFlush();
  }

  void _onTimelineTrimPreview(String segmentId, Duration start, Duration end) {
    _activeTrimPreview = (segmentId: segmentId, start: start, end: end);
  }

  void _clearTimelineTrimPreview() {
    _activeTrimPreview = null;
  }

  void _onTimelineTrimCommitted(
    String segmentId,
    Duration start,
    Duration end,
  ) {
    ref
        .read(videoEditorProvider.notifier)
        .setSegmentTrim(segmentId, start, end);
    _clearTimelineTrimPreview();
  }

  void _onTimelineScrollStart() {
    _isTimelineDragging = true;
    _didPushImmediateTimelineSeekInDrag = false;
    _latestTimelineDragSeekRequest = null;
    _pendingTimelineDragSeek = null;
    _timelineDragSeekTimer?.cancel();
    _timelineDragSeekTimer = null;
    if (_controller?.value.isPlaying == true) {
      unawaited(pauseVideoController(_controller));
    }
  }

  void _onTimelineScrollEnd() {
    _isTimelineDragging = false;
    _timelineDragSeekTimer?.cancel();
    _timelineDragSeekTimer = null;
    _pendingTimelineDragSeek = null;
    final target = _latestTimelineDragSeekRequest;
    _latestTimelineDragSeekRequest = null;
    _didPushImmediateTimelineSeekInDrag = false;
    if (target != null) {
      _onSeek(target);
    }
  }

  OverlayLayer _copyLayerWithRect(
    OverlayLayer layer,
    Rect rect, {
    double? textFontSize,
  }) {
    if (layer is TextLayer) {
      return layer.copyWith(
        position: rect.topLeft,
        rect: rect,
        fontSize: textFontSize ?? layer.fontSize,
      );
    }
    return layer.copyWithPositionSize(rect.topLeft, rect.size);
  }

  void _clearOverlayGestureState() {
    _overlayGestureLayerId = null;
    _overlayGestureStartLayer = null;
    _overlayGestureLiveLayer = null;
    _overlayGestureStartLocalFocal = null;
  }

  void _onOverlayPointerDown(int pointerId, String layerId) {
    _overlayPointerIds.add(pointerId);
  }

  void _onOverlayPointerUp(int pointerId) {
    _overlayPointerIds.remove(pointerId);
  }

  void _commitOverlayGestureIfNeeded({bool clearSelection = false}) {
    final liveLayer = _overlayGestureLiveLayer;
    if (liveLayer == null) {
      setState(() {
        if (clearSelection) _selectedLayerId = null;
        _clearOverlayGestureState();
      });
      return;
    }
    ref
        .read(videoEditorProvider.notifier)
        .commitLayerUpdate(liveLayer.id, liveLayer);
    if (mounted) {
      setState(() {
        if (clearSelection) _selectedLayerId = null;
        _clearOverlayGestureState();
      });
    }
  }

  /// Re-initializes the video controller if it was disposed (e.g. during export).
  /// Restores the controller for the active segment at the current timeline position.
  Future<void> _reinitControllerIfNeeded() async {
    if (_controller != null || _isSwitchingPlaybackSegment || !mounted) return;
    final composition = ref.read(videoEditorProvider);
    if (!composition.hasSegments) return;

    final segment =
        _segmentById(composition, _activePlaybackSegmentId) ??
        composition.primarySegment;
    if (segment == null) return;

    final timelineStart = _segmentTimelineStart(composition, segment.id);
    final diff = _currentPosition.value - timelineStart;
    final relativePos = diff < Duration.zero
        ? Duration.zero
        : (diff > segment.duration ? segment.duration : diff);

    await _switchToSegment(
      segment,
      localPosition: segment.trimStart + relativePos,
      autoplay: false,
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
    if (!mounted) return;
    // Open the in-app video gallery picker
    final AssetEntity? asset = await context.push<AssetEntity>(
      AppRoutes.addPost,
      extra: AddPostRouteArgs(isPicker: true, title: context.l10n.replaceVideo),
    );
    if (!mounted || asset == null) return;

    final file = await asset.file;
    if (!mounted || file == null) return;
    final path = file.path;
    if (path.isEmpty) return;

    _playbackSwitchRequestId++;
    _isSwitchingPlaybackSegment = false;
    _pendingSeekDuringSwitch = null;
    await _shutdownEditorPlayer();
    setState(() {});
    await _initVideo(path, assetId: asset.id);
  }

  Future<void> _onAddClip() async {
    if (!mounted) return;

    final composition = ref.read(videoEditorProvider);
    final durationLimit = _durationLimitFor(composition);
    if (durationLimit != null &&
        durationLimit.remainingDuration <= Duration.zero) {
      _showDurationLimitSnackBar(
        durationLimit.isOverLimit
            ? context.l10n.trimBeforeAddingClip
            : context.l10n.videoLimitReachedAddClip,
      );
      return;
    }
    final existingAssetIds = composition.segments
        .map((s) => s.assetId)
        .where((id) => id != null)
        .cast<String>()
        .toList();

    // Open the in-app video gallery picker with multi-select allowing us to add or remove clips
    final List<AssetEntity>? assets = await context.push<List<AssetEntity>>(
      AppRoutes.addPost,
      extra: AddPostRouteArgs(
        isPicker: true,
        title: context.l10n.editClips,
        allowMultiSelect: true,
        initialSelectedIds: existingAssetIds,
      ),
    );
    if (!mounted || assets == null) return;

    final updatedSegments = <VideoSegment>[];
    String? newActivatedSegmentId;
    bool needsPlaybackRestart = false;

    // Process returned list: if an asset is already in editor, keep it exactly as is.
    // Otherwise, load its file and append it as a new segment.
    for (final asset in assets) {
      final existingIndex = composition.segments.indexWhere(
        (s) => s.assetId == asset.id,
      );
      if (existingIndex != -1) {
        updatedSegments.add(composition.segments[existingIndex]);
      } else {
        final file = await asset.file;
        if (file == null || file.path.isEmpty) continue;
        final videoPath = await VideoSourceMaterializer.materializeForEditing(
          file.path,
          assetId: asset.id,
        );
        if (videoPath == null || videoPath.isEmpty) continue;

        final duration = Duration(seconds: asset.duration);
        final segment = VideoSegment(
          id: _newSegmentId(),
          assetId: asset.id,
          videoPath: videoPath,
          trimStart: Duration.zero,
          trimEnd: duration,
          originalDuration: duration,
        );
        updatedSegments.add(segment);
        newActivatedSegmentId ??= segment.id;
      }
    }

    if (updatedSegments.isEmpty) {
      ref.read(videoEditorProvider.notifier).clearSegments();
      _selectedTimelineSegmentId = null;
      _activePlaybackSegmentId = null;
      unawaited(pauseVideoController(_controller));
      setState(() {});
      return;
    }

    // Check if our current playback segment was deleted
    if (_activePlaybackSegmentId != null) {
      final stillExists = updatedSegments.any(
        (s) => s.id == _activePlaybackSegmentId,
      );
      if (!stillExists) {
        _activePlaybackSegmentId = updatedSegments.first.id;
        needsPlaybackRestart = true;
      }
    } else {
      _activePlaybackSegmentId = updatedSegments.first.id;
      needsPlaybackRestart = true;
    }

    if (_selectedTimelineSegmentId != null) {
      final stillExists = updatedSegments.any(
        (s) => s.id == _selectedTimelineSegmentId,
      );
      if (!stillExists) {
        _selectedTimelineSegmentId = null;
      }
    }

    ref.read(videoEditorProvider.notifier).setSegments(updatedSegments);

    if (newActivatedSegmentId != null) {
      _selectedTimelineSegmentId = newActivatedSegmentId;
    }

    setState(() {});

    if (needsPlaybackRestart) {
      final seg = updatedSegments.firstWhere(
        (s) => s.id == _activePlaybackSegmentId,
      );

      await _switchToSegment(seg, localPosition: seg.trimStart);
    }
  }

  Future<void> _onReorderClip() async {
    if (!mounted) return;
    final composition = ref.read(videoEditorProvider);
    if (composition.segments.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.reorderSingleClipUnavailable)),
      );
      return;
    }

    final reorderedSegments = await Navigator.push<List<VideoSegment>>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ReorderSegmentsScreen(segments: composition.segments),
      ),
    );

    if (reorderedSegments != null && mounted) {
      ref.read(videoEditorProvider.notifier).setSegments(reorderedSegments);

      // Update UI and potentially reset controller to the newly first clip if needed
      if (_activePlaybackSegmentId != reorderedSegments.first.id) {
        _activePlaybackSegmentId = reorderedSegments.first.id;
        final seg = reorderedSegments.first;

        await _switchToSegment(seg, localPosition: seg.trimStart);
      } else {
        setState(() {});
      }
    }
  }

  Future<void> _onExport() async {
    if (_isExportFlowBusy) return;
    final composition = ref.read(videoEditorProvider);
    if (composition.segments.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.addVideoFirst)));
      }
      return;
    }
    final durationLimit = _durationLimitFor(composition);
    if (durationLimit != null && durationLimit.isOverLimit) {
      await _showDurationLimitDialog();
      return;
    }

    String? overlayPath;
    try {
      if (!mounted) return;
      setState(() => _isExportFlowBusy = true);

      final canContinue = await widget.callbacks.onBeforeExportRequested(
        composition,
      );
      if (!mounted || !canContinue) {
        return;
      }

      // Show preparing dialog
      _showPreparingDialog();

      final tempDir = await getTemporaryDirectory();
      final cacheDir = await getApplicationCacheDirectory();
      final sandboxRoots = [tempDir.path, cacheDir.path];
      if (composition.layers.isNotEmpty) {
        if (!mounted) return;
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
      _dismissPreparingDialog();

      await widget.callbacks.onExportRequested(
        composition,
        overlayPngPath: overlayPath,
      );
      // Yield a frame so navigation scheduled in onExportRequested (e.g.
      // context.go) can process and unmount this widget.
      await Future<void>.delayed(Duration.zero);
      if (!mounted) return;

      // If still mounted (e.g. host didn't navigate away), release the player
      // and notify that export was requested but no internal export runs.
      await _shutdownEditorPlayer();
    } catch (e, st) {
      if (_intentionalExitInProgress) return;
      assert(() {
        debugPrint('VideoEditor: export error: $e');
        debugPrint('VideoEditor: $st');
        return true;
      }());
      if (mounted) {
        _dismissPreparingDialog();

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
      if (mounted) {
        setState(() => _isExportFlowBusy = false);
      } else {
        _isExportFlowBusy = false;
      }
      // Only clean up the overlay if the editor is still alive (it handled
      // its own export). When the host navigated away (unmounted this screen)
      // during onExportRequested, the overlay ownership transferred to the
      // draft and the host is responsible for cleanup.
      if (overlayPath != null && mounted) {
        try {
          File(overlayPath).deleteSync();
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final composition = ref.watch(videoEditorProvider);
    ref.listen(videoEditorProvider, (prev, next) {
      _syncAudioPositions(next);
    });

    // If controller was disposed (e.g. for export) and we are back on this screen, re-init.
    if (_controller == null &&
        !_isSwitchingPlaybackSegment &&
        composition.hasSegments) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reinitControllerIfNeeded();
      });
    }

    return PopScope(
      canPop: _allowExitPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        unawaited(_requestExitEditor());
      },
      child: _buildUnifiedLayout(context, composition),
    );
  }

  void _showPreparingDialog() {
    if (!mounted || _isPreparingDialogVisible) return;
    _isPreparingDialogVisible = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 20),
            Text(context.l10n.preparing),
          ],
        ),
      ),
    ).then((_) {
      _isPreparingDialogVisible = false;
    });
  }

  void _dismissPreparingDialog() {
    if (!mounted || !_isPreparingDialogVisible) return;
    Navigator.of(context, rootNavigator: true).pop();
    _isPreparingDialogVisible = false;
  }

  Future<bool> _showExitConfirmationDialog() async {
    if (!mounted) return false;
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.exitEditorTitle),
        content: Text(
          _isExportFlowBusy
              ? context.l10n.exitEditorProcessingMessage
              : context.l10n.exitEditorDiscardMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.stay),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(context.l10n.exit),
          ),
        ],
      ),
    );
    return shouldExit == true;
  }

  Future<void> _requestExitEditor() async {
    if (_exitFlowActive) return;
    final shouldExit = await _showExitConfirmationDialog();
    if (!shouldExit) return;
    await _cleanupAndExitEditor();
  }

  Future<void> _cleanupAndExitEditor() async {
    if (_exitFlowActive) return;
    _exitFlowActive = true;
    _intentionalExitInProgress = true;
    try {
      _dismissPreparingDialog();
      final token = _activeExportSessionToken;
      if (token != null) {
        await VideoExportNative.cancelExport(token);
      }
      _activeExportSessionToken = null;
      await _shutdownEditorPlayer();
      ref.read(videoEditorProvider.notifier).reset();
      unawaited(VideoExportNative.clearStaleExportTempFiles());
      if (!mounted) return;
      setState(() {
        _allowExitPop = true;
        _isExportFlowBusy = false;
      });
      widget.callbacks.onCancel();
    } finally {
      _exitFlowActive = false;
    }
  }

  VideoDurationLimit? _durationLimitFor(VideoEditorComposition composition) {
    final maxDuration = widget.config.maxDuration;
    if (maxDuration == null) return null;
    return VideoDurationLimit.fromComposition(
      composition,
      maxDuration: maxDuration,
    );
  }

  void _showDurationLimitSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showDurationLimitDialog() async {
    if (!mounted) return;
    final maxDurationSeconds = widget.config.maxDuration?.inSeconds ?? 60;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.videoTooLongTitle),
        content: Text(context.l10n.videoTooLongMessage(maxDurationSeconds)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
  }

  Widget _buildUnifiedLayout(
    BuildContext context,
    VideoEditorComposition composition,
  ) {
    final durationLimit = _durationLimitFor(composition);
    final canAddClip =
        durationLimit == null ||
        durationLimit.remainingDuration > Duration.zero;
    final isExportAllowed =
        !_isExportFlowBusy &&
        (durationLimit == null || durationLimit.isWithinLimit);
    final canTapExport = !_isExportFlowBusy;
    final media = MediaQuery.of(context);
    final statusBarHeight = media.viewPadding.top;
    final bottomPadding = media.viewPadding.bottom;
    final screenWidth = media.size.width;
    final safeHeight = media.size.height - statusBarHeight - bottomPadding;

    // Ensure there is always a minimum space for the bottom tools in both modes.
    final minBottom = 140.0;

    // Preview mode (expansion == 0): video is 9:16 at full width, flush to top.
    // Clamp to (safeHeight - minBottom) so the "Next" button area never overflows.
    final preview916Height = (screenWidth * 16 / 9).clamp(
      0.0,
      safeHeight - minBottom,
    );

    // Edit mode (expansion == 1): bottom panel expands for tools.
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
    final previewOverlayOpacity = _isOverlayActive
        ? 0.0
        : (1.0 - _expansion * 5).clamp(0.0, 1.0);
    final editOverlayOpacity = _isOverlayActive
        ? 0.0
        : _expansion.clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsets.only(top: statusBarHeight, bottom: bottomPadding),
        child: Column(
          children: [
            // ── Top: resizable video preview ───────────────────────────
            Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _onEditorResizePointerDown,
              onPointerMove: (event) =>
                  _onEditorResizePointerMove(event, safeHeight),
              onPointerUp: (event) =>
                  _onEditorResizePointerUp(event, safeHeight),
              onPointerCancel: _onEditorResizePointerCancel,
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
                              hiddenLayerId: _isOverlayActive
                                  ? _selectedLayerId
                                  : null,
                              liveLayerOverrides: _liveLayerOverrides,
                              onLayerPointerDown: _onOverlayPointerDown,
                              onLayerPointerUp: _onOverlayPointerUp,
                              onLayerTap: (id) {
                                if (_selectedLayerId == id) {
                                  final found = composition.layers
                                      .where((l) => l.id == id)
                                      .toList();
                                  if (found.isNotEmpty &&
                                      found.first is TextLayer) {
                                    _collapseToPreviewMode();
                                    setState(() => _isOverlayActive = true);
                                    showTextToolSheet(
                                      context,
                                      initialLayer: found.first as TextLayer,
                                      onAddTextLayer: (layer) {
                                        ref
                                            .read(videoEditorProvider.notifier)
                                            .commitLayerUpdate(id, layer);
                                      },
                                    ).then((_) {
                                      if (mounted) {
                                        setState(
                                          () => _isOverlayActive = false,
                                        );
                                      }
                                    });
                                  }
                                } else {
                                  setState(() => _selectedLayerId = id);
                                }
                              },
                              onLayerMove: (id, newRect) {
                                final layer =
                                    _overlayGestureStartLayer ??
                                    composition.layers
                                        .where((l) => l.id == id)
                                        .firstOrNull;
                                if (layer == null) return;
                                setState(() {
                                  _overlayGestureLayerId = id;
                                  _overlayGestureStartLayer = layer;
                                  _overlayGestureLiveLayer = _copyLayerWithRect(
                                    layer,
                                    newRect,
                                  );
                                });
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
                                setState(() {
                                  _selectedLayerId = id;
                                  _overlayGestureLayerId = id;
                                  _overlayGestureStartLayer = layer;
                                  _overlayGestureLiveLayer = layer;
                                  _overlayGestureStartLocalFocal = box
                                      .globalToLocal(details.focalPoint);
                                });
                              },
                              onLayerScaleUpdate:
                                  (id, details, context, canvasW, canvasH) {
                                    final startLayer =
                                        _overlayGestureStartLayer;
                                    final startFocal =
                                        _overlayGestureStartLocalFocal;
                                    if (startLayer == null ||
                                        startFocal == null ||
                                        _overlayGestureLayerId != id) {
                                      return;
                                    }
                                    final box =
                                        context.findRenderObject()
                                            as RenderBox?;
                                    if (box == null) return;
                                    final currentLocal = box.globalToLocal(
                                      details.focalPoint,
                                    );
                                    final totalDelta =
                                        currentLocal - startFocal;
                                    final startRect = startLayer.rect;
                                    final newLeft =
                                        startRect.left + totalDelta.dx;
                                    final newTop =
                                        startRect.top + totalDelta.dy;
                                    final newPos = Offset(newLeft, newTop);
                                    final isPinch = details.pointerCount >= 2;
                                    final newW = isPinch
                                        ? (startRect.width * details.scale)
                                              .clamp(24.0, canvasW)
                                        : startRect.width;
                                    final newH = isPinch
                                        ? (startRect.height * details.scale)
                                              .clamp(24.0, canvasH)
                                        : startRect.height;
                                    final newRect = Rect.fromLTWH(
                                      newPos.dx,
                                      newPos.dy,
                                      newW,
                                      newH,
                                    );
                                    final textFontSize =
                                        startLayer is TextLayer && isPinch
                                        ? (startLayer.fontSize * details.scale)
                                              .clamp(8.0, 200.0)
                                        : null;
                                    setState(() {
                                      _overlayGestureLiveLayer =
                                          _copyLayerWithRect(
                                            startLayer,
                                            newRect,
                                            textFontSize: textFontSize,
                                          );
                                    });
                                  },
                              onLayerScaleEnd: (_) =>
                                  _commitOverlayGestureIfNeeded(
                                    clearSelection: true,
                                  ),
                              onDeselect: () {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (!mounted) return;
                                  if (_overlayGestureLayerId != null) return;
                                  setState(() {
                                    _selectedLayerId = null;
                                    _clearOverlayGestureState();
                                  });
                                });
                              },
                              onLayerDelete: (id) {
                                ref
                                    .read(videoEditorProvider.notifier)
                                    .removeLayer(id);
                                setState(() {
                                  _selectedLayerId = null;
                                  _clearOverlayGestureState();
                                });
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
                          top: 24,
                          left: 16,
                          child: IgnorePointer(
                            ignoring: _expansion >= 0.2,
                            child: Opacity(
                              opacity: previewOverlayOpacity,
                              child: EditorFloatingIconButton(
                                icon: Icons.close,
                                iconSize: 28,
                                tooltip: context.l10n.editorTooltipClose,
                                onPressed: () =>
                                    unawaited(_requestExitEditor()),
                              ),
                            ),
                          ),
                        ),
                        /*
                        Positioned(
                          top: 56,
                          left: 24,
                          right: 24,
                          child: IgnorePointer(
                            ignoring: _expansion >= 0.2,
                            child: Opacity(
                              opacity: previewOverlayOpacity,
                              child: Center(
                                child: VihiPressable(
                                  color: const Color(0xFF2C2C2E),
                                  borderRadius: BorderRadius.circular(24),
                                  onTap: _onExploreAudio,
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
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                context.l10n.exploreAudio,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                context.l10n.tapToBrowse,
                                                style: const TextStyle(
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
                        */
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
                                      Text(
                                        context.l10n.swipeUpToEdit,
                                        style: const TextStyle(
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
                        top: 24,
                        left: 16,
                        child: IgnorePointer(
                          ignoring: _expansion < 0.2,
                          child: Opacity(
                            opacity: editOverlayOpacity,
                            child: EditorFloatingIconButton(
                              icon: Icons.keyboard_arrow_down,
                              tooltip: context.l10n.editorTooltipCollapse,
                              onPressed: _collapseToPreviewMode,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 24,
                        right: 16,
                        child: IgnorePointer(
                          ignoring: _expansion < 0.2,
                          child: Opacity(
                            opacity: editOverlayOpacity,
                            child: _isExportFlowBusy
                                ? Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: context.colors.primary,
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black45,
                                          blurRadius: 10,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                : EditorFloatingIconButton(
                                    key: const ValueKey(
                                      'video_editor_export_button',
                                    ),
                                    icon: Icons.arrow_forward,
                                    backgroundColor: isExportAllowed
                                        ? context.colors.primary
                                        : const Color(0xFF5B5B5F),
                                    foregroundColor: isExportAllowed
                                        ? Colors.white
                                        : Colors.white54,
                                    tooltip: context.l10n.editorTooltipExport,
                                    onPressed: canTapExport ? _onExport : null,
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
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _onEditorResizePointerDown,
                onPointerMove: (event) =>
                    _onEditorResizePointerMove(event, safeHeight),
                onPointerUp: (event) =>
                    _onEditorResizePointerUp(event, safeHeight),
                onPointerCancel: _onEditorResizePointerCancel,
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      child: ClipRect(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return OverflowBox(
                              alignment: Alignment.topCenter,
                              minHeight: 0,
                              maxHeight: constraints.maxHeight < 400
                                  ? 400
                                  : constraints.maxHeight,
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
                                            _controller?.value.isInitialized ??
                                            false,
                                        isPlaying:
                                            _controller?.value.isPlaying ??
                                            false,
                                        currentPositionNotifier:
                                            _currentPosition,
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
                                      Flexible(
                                        fit: FlexFit.loose,
                                        child: VideoEditorTimeline(
                                          currentPosition:
                                              _currentPosition.value,
                                          currentPositionNotifier:
                                              _currentPosition,
                                          composition: composition,
                                          selectedSegmentId: _activeSegmentId(
                                            composition,
                                          ),
                                          onSegmentSelected: (id) {
                                            setState(() {
                                              _selectedTimelineSegmentId = id;
                                              _isEditToolsExpanded = true;
                                            });
                                          },
                                          onSeek: _onTimelineSeek,
                                          onSegmentTrimPreview:
                                              _onTimelineTrimPreview,
                                          onSegmentTrimPreviewEnd:
                                              _clearTimelineTrimPreview,
                                          onSegmentTrimChange:
                                              _onTimelineTrimCommitted,
                                          onReplaceVideo: _onReplaceVideo,
                                          onAddAudio: () =>
                                              _onToolTap(VideoEditorTool.voice),
                                          onAddText: () =>
                                              _onToolTap(VideoEditorTool.text),
                                          onAddClip: canAddClip
                                              ? _onAddClip
                                              : null,
                                          onMuteOriginal: (m) => ref
                                              .read(
                                                videoEditorProvider.notifier,
                                              )
                                              .setMuteOriginal(m),
                                          onMuteMusic: (m) => ref
                                              .read(
                                                videoEditorProvider.notifier,
                                              )
                                              .setMuteMusic(m),
                                          onMuteVoiceover: (m) => ref
                                              .read(
                                                videoEditorProvider.notifier,
                                              )
                                              .setMuteVoiceover(m),
                                          onAudioTrackMuteToggle:
                                              (trackId, muted) => ref
                                                  .read(
                                                    videoEditorProvider
                                                        .notifier,
                                                  )
                                                  .toggleAudioTrackMute(
                                                    trackId,
                                                  ),
                                          onOverlayTrackTap: (layerId) =>
                                              setState(
                                                () =>
                                                    _selectedLayerId = layerId,
                                              ),
                                          isPlaying:
                                              _controller?.value.isPlaying ??
                                              false,
                                          isVideoTrackSelected:
                                              _isEditToolsExpanded,
                                          maxTimelineHeightFactor: 0.5,
                                          onUserScrollStart:
                                              _onTimelineScrollStart,
                                          onUserScrollEnd: _onTimelineScrollEnd,
                                          onThumbnailsGenerated: (paths) {
                                            _timelineThumbPaths = paths;
                                            if (_filterPreviewThumbnailPath ==
                                                    null &&
                                                paths.isNotEmpty) {
                                              _filterPreviewThumbnailPath =
                                                  paths.first;
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Container(
                      color: Colors.black,
                      padding: const EdgeInsets.only(top: 4, bottom: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ── Hint text for timeline editing ──
                          Opacity(
                            opacity: _isOverlayActive
                                ? 0.0
                                : (_expansion >= 0.8
                                      ? ((_expansion - 0.8) / 0.2).clamp(
                                          0.0,
                                          1.0,
                                        )
                                      : 0.0),
                            child: IgnorePointer(
                              ignoring: _expansion < 0.8 || _isOverlayActive,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  context.l10n.timelineTrimHint,
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 96,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Opacity(
                                    opacity: _isOverlayActive
                                        ? 0.0
                                        : (1 - _expansion).clamp(0.0, 1.0),
                                    child: IgnorePointer(
                                      ignoring:
                                          _expansion >= 0.5 || _isOverlayActive,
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
                                                  backgroundColor:
                                                      context.colors.primary,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 12,
                                                      ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          24,
                                                        ),
                                                    side: BorderSide.none,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(context.l10n.next),
                                                    const SizedBox(width: 4),
                                                    const Icon(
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
                                ),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Opacity(
                                    opacity: _expansion >= 0.8
                                        ? ((_expansion - 0.8) / 0.2).clamp(
                                            0.0,
                                            1.0,
                                          )
                                        : 0.0,
                                    child: IgnorePointer(
                                      ignoring: _expansion < 0.8,
                                      child: VideoEditorToolsBar(
                                        config: widget.config,
                                        onToolTap: _onToolTap,
                                        isEditMode: _isEditToolsExpanded,
                                        onBack: () {
                                          setState(() {
                                            _isEditToolsExpanded = false;
                                            _selectedTimelineSegmentId = null;
                                          });
                                        },
                                        onEditAction: _onEditAction,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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

  void _onToolTap(VideoEditorTool tool) async {
    final notifier = ref.read(videoEditorProvider.notifier);
    switch (tool) {
      case VideoEditorTool.edit:
        setState(() {
          _isEditToolsExpanded = true;
          _selectedTimelineSegmentId ??=
              _activePlaybackSegmentId ??
              ref.read(videoEditorProvider).primarySegment?.id;
        });
        break;
      case VideoEditorTool.addClip:
        final durationLimit = _durationLimitFor(ref.read(videoEditorProvider));
        if (durationLimit != null &&
            durationLimit.remainingDuration <= Duration.zero) {
          _showDurationLimitSnackBar(
            durationLimit.isOverLimit
                ? 'Trim to 60s before adding another clip.'
                : 'You have reached the 60s limit. Trim or delete to add another clip.',
          );
          break;
        }
        _onAddClip();
        break;
      case VideoEditorTool.text:
        _collapseToPreviewMode();
        setState(() => _isOverlayActive = true);
        showTextToolSheet(
          context,
          onAddTextLayer: (layer) {
            final added = notifier.addLayer(layer);
            if (!added && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.maximumOverlayLimitReached),
                ),
              );
            }
          },
        ).then((_) {
          if (mounted) setState(() => _isOverlayActive = false);
        });
        break;
      case VideoEditorTool.sticker:
        _collapseToPreviewMode();
        setState(() => _isOverlayActive = true);
        showStickerPickerSheet(
          context,
          onAddStickerLayer: (layer) {
            final added = notifier.addLayer(layer);
            if (!added && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.maximumOverlayLimitReached),
                ),
              );
            }
          },
        ).then((_) {
          if (mounted) setState(() => _isOverlayActive = false);
        });
        break;
      case VideoEditorTool.reorder:
        _onReorderClip();
        break;
      case VideoEditorTool.filters:
        _collapseToPreviewMode();
        setState(() => _isOverlayActive = true);

        // Try to reuse timeline thumbnails if available
        if (_filterPreviewThumbnailPath == null &&
            _timelineThumbPaths.isNotEmpty) {
          _filterPreviewThumbnailPath = _timelineThumbPaths.first;
        }

        // Generate a preview thumbnail only if none exist in timeline yet
        if (_filterPreviewThumbnailPath == null) {
          try {
            final comp = ref.read(videoEditorProvider);
            final thumbs = await getThumbnailsFromComposition(
              context,
              comp,
              count: 1,
            );
            if (mounted && thumbs.isNotEmpty) {
              _filterPreviewThumbnailPath = thumbs.first.path;
            }
          } catch (_) {
            // fallback to grey boxes if generation fails
          }
        }

        if (!mounted) return;
        showFiltersSheet(
          context,
          currentFilterId: ref.read(videoEditorProvider).filterId,
          thumbnailPath: _filterPreviewThumbnailPath,
          onFilterSelected: (id) => notifier.commitFilterId(id),
        ).then((_) {
          if (mounted) setState(() => _isOverlayActive = false);
        });
        break;
      case VideoEditorTool.drawing:
        _collapseToPreviewMode();
        setState(() => _isOverlayActive = true);
        showDrawingCanvas(
          context,
          onAddDrawingLayer: (layer) {
            final added = notifier.addLayer(layer);
            if (!added && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.maximumOverlayLimitReached),
                ),
              );
            }
          },
        ).then((_) {
          if (mounted) setState(() => _isOverlayActive = false);
        });
        break;

      /*
      case VideoEditorTool.audio:
        pickAudioFile(
          context,
          onMusicSelected: (path) => notifier.setMusicPath(path),
        );
        break;
      */
      case VideoEditorTool.voice:
        final startPos = _currentPosition.value;
        showVoiceRecordSheet(
          context,
          onVoiceoverRecorded: (path, duration) {
            if (path != null && duration != null) {
              notifier.setVoiceoverPath(path);
              notifier.addAudioTrack(
                AudioTrack(
                  id: 'vo_${DateTime.now().microsecondsSinceEpoch}',
                  path: path,
                  startTime: startPos,
                  endTime: startPos + duration,
                  type: AudioTrackType.voiceover,
                  label: context.l10n.voiceoverTool,
                ),
              );
            }
          },
        );
        break;
      case VideoEditorTool.adj:
        showAdjSheet(
          context,
          initialBrightness: ref.read(videoEditorProvider).brightness,
          initialContrast: ref.read(videoEditorProvider).contrast == 0
              ? 1.0
              : ref.read(videoEditorProvider).contrast,
          onAdjPreviewChanged: (b, c) =>
              notifier.previewAdj(brightness: b, contrast: c),
          onAdjCommitted: (b, c) =>
              notifier.commitAdj(brightness: b, contrast: c),
          onAdjCancelled: (_, _) => notifier.cancelPreviewMutation(),
        );
        break;
      /*
      case VideoEditorTool.links:
      case VideoEditorTool.captions:
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Coming soon')));
        }
        break;
      */
      default:
        break;
    }
  }

  Future<void> _syncAudioPositions(VideoEditorComposition comp) async {
    if (_isAudioSyncing) return;

    final pos = _currentPosition.value;
    final isPlaying = _controller?.value.isPlaying ?? false;

    // Throttle sync during active playback to 10Hz to save CPU/Disk IO
    if (isPlaying) {
      final now = DateTime.now();
      if (now.difference(_lastAudioSyncTime).inMilliseconds < 100) return;
      _lastAudioSyncTime = now;
    }

    _isAudioSyncing = true;
    try {
      _controller?.setVolume(comp.muteOriginal ? 0.0 : 1.0);

      // 1. Legacy musicPath
      if (comp.musicPath != null) {
        if (_musicPlayer == null) {
          _musicPlayer = AudioPlayer();
          await _musicPlayer!.setFilePath(comp.musicPath!);
          await _musicPlayer!.setLoopMode(LoopMode.one);
        }
        _musicPlayer!.setVolume(comp.muteMusic ? 0 : 1.0);
        // Only seek if we are far out of sync (more than 250ms) or if we are not playing
        final currentAudioPos = _musicPlayer!.position;
        final diff = (currentAudioPos - pos).inMilliseconds.abs();
        if (!isPlaying || diff > 250) {
          await _musicPlayer!.seek(pos);
        }
      } else if (_musicPlayer != null) {
        final p = _musicPlayer!;
        _musicPlayer = null;
        await p.stop();
        await p.dispose();
      }

      // 2. Legacy voiceoverPath
      if (comp.voiceoverPath != null) {
        if (_voiceoverPlayer == null) {
          _voiceoverPlayer = AudioPlayer();
          await _voiceoverPlayer!.setFilePath(comp.voiceoverPath!);
        }
        _voiceoverPlayer!.setVolume(comp.muteVoiceover ? 0 : 1.0);
        final currentAudioPos = _voiceoverPlayer!.position;
        final diff = (currentAudioPos - pos).inMilliseconds.abs();
        if (!isPlaying || diff > 250) {
          await _voiceoverPlayer!.seek(pos);
        }
      } else if (_voiceoverPlayer != null) {
        final p = _voiceoverPlayer!;
        _voiceoverPlayer = null;
        await p.stop();
        await p.dispose();
      }

      // 3. AudioTracks
      final activeIds = comp.audioTracks.map((t) => t.id).toSet();
      _audioPlayers.removeWhere((id, player) {
        if (!activeIds.contains(id)) {
          player.dispose();
          return true;
        }
        return false;
      });

      for (final track in comp.audioTracks) {
        var p = _audioPlayers[track.id];
        if (p == null) {
          p = AudioPlayer();
          await p.setFilePath(track.path);
          _audioPlayers[track.id] = p;
        }
        p.setVolume(track.muted ? 0 : 1.0);
        if (pos >= track.startTime && pos < track.endTime) {
          final trackLocalPos = pos - track.startTime;
          final currentAudioPos = p.position;
          final diff = (currentAudioPos - trackLocalPos).inMilliseconds.abs();
          if (!isPlaying || diff > 250) {
            await p.seek(trackLocalPos);
          }
          if (isPlaying && !track.muted && !p.playing) {
            p.play();
          }
        } else {
          if (p.playing) p.pause();
          await p.seek(Duration.zero);
        }
      }
    } finally {
      _isAudioSyncing = false;
    }
  }

  void _playAudio(VideoEditorComposition comp) {
    final pos = _currentPosition.value;
    if (comp.musicPath != null && !comp.muteMusic) {
      _musicPlayer?.play();
    }
    if (comp.voiceoverPath != null && !comp.muteVoiceover) {
      _voiceoverPlayer?.play();
    }
    for (final track in comp.audioTracks) {
      if (pos >= track.startTime && pos < track.endTime && !track.muted) {
        _audioPlayers[track.id]?.play();
      }
    }
  }

  void _pauseAudio() {
    _musicPlayer?.pause();
    _voiceoverPlayer?.pause();
    for (final p in _audioPlayers.values) {
      p.pause();
    }
  }

  void _disposeAudioPlayers() {
    _musicPlayer?.dispose();
    _voiceoverPlayer?.dispose();
    for (final p in _audioPlayers.values) {
      p.dispose();
    }
    _audioPlayers.clear();
  }
}
