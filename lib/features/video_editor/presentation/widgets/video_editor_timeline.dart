import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../app.dart';
import '../../data/video_export_native.dart';
import '../../domain/video_editor_composition.dart';
import '../../domain/video_segment.dart';
import 'timeline_geometry.dart';
import 'timeline_shell.dart';
import 'timeline_tracks.dart';
import 'timeline_trim_handles.dart';

@visibleForTesting
const int videoEditorTimelineThumbnailCacheVersion = 2;

@visibleForTesting
int videoEditorTimelineThumbnailTargetPixels(
  double logicalExtent,
  double devicePixelRatio, {
  int minPixels = 96,
  int maxPixels = 320,
}) {
  final safeExtent = logicalExtent.isFinite && logicalExtent > 0
      ? logicalExtent
      : 1.0;
  final safeRatio = devicePixelRatio.isFinite && devicePixelRatio > 0
      ? devicePixelRatio
      : 2.0;
  return (safeExtent * safeRatio).ceil().clamp(minPixels, maxPixels).toInt();
}

@visibleForTesting
String videoEditorTimelineThumbnailFileName({
  required String videoHash,
  required int localTimeMs,
  required int targetWidth,
  required int targetHeight,
}) {
  return 'thumb_v${videoEditorTimelineThumbnailCacheVersion}_'
      '${videoHash}_${localTimeMs}ms_${targetWidth}x$targetHeight.jpg';
}

@visibleForTesting
Duration videoEditorTimelineThumbnailSourceDuration(VideoSegment segment) {
  if (segment.originalDuration > Duration.zero) {
    return segment.originalDuration;
  }
  if (segment.trimEnd > Duration.zero) {
    return segment.trimEnd;
  }
  return segment.duration;
}

@visibleForTesting
String videoEditorTimelineThumbnailSourceSignature({
  required List<VideoSegment> segments,
  required int targetWidth,
  required int targetHeight,
}) {
  return segments
      .map(
        (segment) => [
          segment.id,
          segment.assetId ?? '',
          segment.videoPath,
          videoEditorTimelineThumbnailSourceDuration(segment).inMilliseconds,
          targetWidth,
          targetHeight,
        ].join('|'),
      )
      .join('\n');
}

/// Timeline: horizontally scrollable track (thumbnails), fixed center playhead, "+ Add audio/text", hint.
/// Secondary rows (text overlays, audio tracks) appear below the main track and scroll vertically.
class VideoEditorTimeline extends StatefulWidget {
  final Duration currentPosition;
  final ValueListenable<Duration> currentPositionNotifier;
  final VideoEditorComposition composition;
  final void Function(Duration position) onSeek;
  final void Function(String segmentId, Duration start, Duration end)?
  onSegmentTrimChange;
  final void Function(String segmentId, Duration start, Duration end)?
  onSegmentTrimPreview;
  final VoidCallback? onSegmentTrimPreviewEnd;
  final void Function(String segmentId)? onSegmentSelected;
  final String? selectedSegmentId;
  final void Function() onReplaceVideo;
  final VoidCallback? onAddAudio;
  final VoidCallback? onAddText;
  final VoidCallback? onAddClip;
  final void Function(bool muteOriginal) onMuteOriginal;
  final void Function(bool muteMusic) onMuteMusic;
  final void Function(bool muteVoiceover) onMuteVoiceover;
  final void Function(String trackId, bool muted)? onAudioTrackMuteToggle;

  /// Called when user taps an overlay row in the timeline.
  final void Function(String layerId)? onOverlayTrackTap;

  /// When true, timeline auto-scrolls to keep current position under center playhead.
  final bool isPlaying;

  /// Called when the user starts dragging/scrolling the timeline (e.g. to pause playback).
  final VoidCallback? onUserScrollStart;
  final VoidCallback? onUserScrollEnd;

  /// External state determining if a video track handles should be shown
  final bool isVideoTrackSelected;
  final double maxTimelineHeightFactor;

  const VideoEditorTimeline({
    super.key,
    required this.currentPosition,
    required this.currentPositionNotifier,
    required this.composition,
    required this.onSeek,
    this.onSegmentTrimChange,
    this.onSegmentTrimPreview,
    this.onSegmentTrimPreviewEnd,
    this.onSegmentSelected,
    this.selectedSegmentId,
    required this.onReplaceVideo,
    this.onAddAudio,
    this.onAddText,
    this.onAddClip,
    required this.onMuteOriginal,
    required this.onMuteMusic,
    required this.onMuteVoiceover,
    this.onAudioTrackMuteToggle,
    this.onOverlayTrackTap,
    this.isPlaying = false,
    this.isVideoTrackSelected = false,
    this.maxTimelineHeightFactor = 0.5,
    this.onUserScrollStart,
    this.onUserScrollEnd,
    this.onThumbnailsGenerated,
  });

  final void Function(List<String> thumbPaths)? onThumbnailsGenerated;

  @override
  State<VideoEditorTimeline> createState() => _VideoEditorTimelineState();
}

class _TimelineThumbnailRequest {
  const _TimelineThumbnailRequest({
    required this.index,
    required this.cacheKey,
    required this.videoPath,
    required this.localTimeMs,
    required this.outputPath,
    required this.targetWidth,
    required this.targetHeight,
  });

  final int index;
  final String cacheKey;
  final String videoPath;
  final int localTimeMs;
  final String outputPath;
  final int targetWidth;
  final int targetHeight;
}

class _VideoEditorTimelineState extends State<VideoEditorTimeline> {
  /// One thumbnail per second (CapCut-style dense thumbnails).
  static const int _thumbIntervalMs = 1000;

  /// Max height for the vertically scrollable secondary-rows area.
  static const double _maxSecondaryRowsHeight =
      4 * (timelineSecondaryTrackHeight + 4);

  /// Debounce delay so we don't regenerate on every frame while user drags trim.
  static const Duration _debounceDuration = Duration(milliseconds: 400);
  static const Duration _trimPreviewSeekInterval = Duration(milliseconds: 120);

  /// Dynamic thumb count based on duration and interval.
  int _thumbCountForDuration(Duration duration) {
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 1;
    return (totalMs / _thumbIntervalMs).ceil().clamp(1, 500);
  }

  int get _thumbCount => _thumbCountForDuration(_totalDuration);

  /// Fixed-length list; null = not yet loaded.
  List<String?> _thumbPaths = [];
  final Map<String, String> _thumbPathBySourceKey = {};
  bool _thumbLoading = false;
  Timer? _debounceTimer;
  int _generationId = 0;

  final ScrollController _scrollController = ScrollController();

  /// True while we are animating/jumping scroll from playback; avoids _onScrollChanged calling onSeek.
  bool _isProgrammaticScroll = false;

  /// True while user is dragging the timeline; disables _onPositionChanged so drag and programmatic scroll don't fight.
  bool _isUserDraggingTimeline = false;

  /// True when user is dragging a trim handle; disables scroll physics.
  bool _isDraggingTrimHandle = false;
  Duration? _localDragTrimStart;
  Duration? _localDragTrimEnd;
  TimelineTrimDragSession? _trimDragSession;
  int? _trimRoutedPointerId;
  Timer? _trimPreviewSeekTimer;
  Duration? _pendingTrimPreviewSeek;
  Duration? _pendingTrimPreviewSeekClampDuration;
  bool _pendingTrimPreviewForceDispatch = false;
  Duration? _lastTrimPreviewSeek;
  bool _sentImmediateTrimPreviewSeek = false;
  Duration? _pendingDeferredSeek;
  bool _deferredSeekScheduled = false;

  bool get _hasSegments => widget.composition.hasSegments;

  List<VideoSegment> get _trimPreviewSegments {
    final session = _trimDragSession;
    final localStart = _localDragTrimStart;
    final localEnd = _localDragTrimEnd;
    if (session == null || localStart == null || localEnd == null) {
      return widget.composition.segments;
    }
    return widget.composition.segments
        .map(
          (segment) => segment.id == session.segmentId
              ? segment.copyWith(trimStart: localStart, trimEnd: localEnd)
              : segment,
        )
        .toList(growable: false);
  }

  Duration get _totalDuration => widget.composition.totalDuration;

  Duration get _trimPreviewTotalDuration => _trimPreviewSegments.fold(
    Duration.zero,
    (sum, segment) => sum + segment.duration,
  );

  String? get _effectiveSelectedSegmentId {
    if (!_hasSegments) return null;
    final requested = widget.selectedSegmentId;
    if (requested != null &&
        widget.composition.segments.any((s) => s.id == requested)) {
      return requested;
    }
    return widget.composition.primarySegment?.id;
  }

  double get _totalStripWidth => timelinePixelsForDuration(_totalDuration);

  double get _thumbnailDevicePixelRatio {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return 2.0;
    return views.first.devicePixelRatio;
  }

  int get _sourceThumbnailTargetWidth =>
      videoEditorTimelineThumbnailTargetPixels(
        timelinePixelsPerSecond,
        _thumbnailDevicePixelRatio,
      );

  int get _sourceThumbnailTargetHeight =>
      videoEditorTimelineThumbnailTargetPixels(
        timelineTrackHeight,
        _thumbnailDevicePixelRatio,
      );

  Duration _sourceDurationFor(VideoSegment segment) {
    return videoEditorTimelineThumbnailSourceDuration(segment);
  }

  String _thumbnailSourceSignatureFor(List<VideoSegment> segments) {
    return videoEditorTimelineThumbnailSourceSignature(
      segments: segments,
      targetWidth: _sourceThumbnailTargetWidth,
      targetHeight: _sourceThumbnailTargetHeight,
    );
  }

  @override
  void initState() {
    super.initState();
    _generateThumbnails();
    widget.currentPositionNotifier.addListener(_onPositionChanged);
    _scrollController.addListener(_onScrollChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onPositionChanged();
    });
  }

  void _onScrollChanged() {
    if (!_scrollController.hasClients) return;
    if (_isProgrammaticScroll) return;
    if (_isDraggingTrimHandle) return;
    final totalStripWidth = _totalStripWidth;
    if (totalStripWidth <= 0 || _totalDuration <= Duration.zero) return;
    final maxSeekOffset = timelineSeekScrollExtent(totalStripWidth);
    final positionInTimeline = _scrollController.offset.clamp(
      0.0,
      maxSeekOffset,
    );
    _dispatchSeek(
      timelinePixelsToPosition(
        positionInTimeline,
        _totalDuration,
        totalStripWidth,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant VideoEditorTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldSourceSignature = _thumbnailSourceSignatureFor(
      oldWidget.composition.segments,
    );
    final nextSourceSignature = _thumbnailSourceSignatureFor(
      widget.composition.segments,
    );
    if (oldSourceSignature != nextSourceSignature) {
      _scheduleThumbnailGeneration();
    } else if (!listEquals(_thumbPaths, _visibleThumbnailPaths())) {
      setState(() {
        _thumbPaths = _visibleThumbnailPaths();
      });
    }
  }

  @override
  void dispose() {
    widget.currentPositionNotifier.removeListener(_onPositionChanged);
    _scrollController.removeListener(_onScrollChanged);
    _removeTrimPointerRoute();
    _pendingDeferredSeek = null;
    _scrollController.dispose();
    _debounceTimer?.cancel();
    _trimPreviewSeekTimer?.cancel();
    super.dispose();
  }

  void _onPositionChanged() {
    if (!_scrollController.hasClients) return;
    if (_isUserDraggingTimeline) return;
    if (_isDraggingTrimHandle) return;
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) return;
    final currentMs = widget.currentPositionNotifier.value.inMilliseconds.clamp(
      0,
      totalMs,
    );
    final totalStripWidth = _totalStripWidth;
    final targetOffset = timelineDurationToPixels(
      Duration(milliseconds: currentMs),
      _totalDuration,
      totalStripWidth,
    );
    final maxSeekOffset = timelineSeekScrollExtent(totalStripWidth);
    final clamped =
        targetOffset.clamp(
              0.0,
              math.min(
                _scrollController.position.maxScrollExtent,
                maxSeekOffset,
              ),
            )
            as double;
    _isProgrammaticScroll = true;
    // Always jumpTo for instant response; animateTo adds 150ms delay.
    _scrollController.jumpTo(clamped);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _isProgrammaticScroll = false;
    });
  }

  void _scheduleThumbnailGeneration() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      _debounceTimer = null;
      _generateThumbnails();
    });
  }

  Future<void> _generateThumbnails() async {
    final hasUsableSegments =
        _hasSegments &&
        widget.composition.segments.any(
          (s) => s.videoPath.isNotEmpty && File(s.videoPath).existsSync(),
        );

    if (!hasUsableSegments) {
      if (mounted) {
        setState(() {
          _thumbPaths = List.filled(_thumbCount, null);
          _thumbLoading = false;
        });
      }
      return;
    }
    if (!mounted) return;
    final targetWidth = _sourceThumbnailTargetWidth;
    final targetHeight = _sourceThumbnailTargetHeight;
    final sourceSegments = widget.composition.segments
        .where(
          (segment) =>
              segment.videoPath.isNotEmpty &&
              File(segment.videoPath).existsSync() &&
              _sourceDurationFor(segment) > Duration.zero,
        )
        .toList(growable: false);
    if (sourceSegments.isEmpty) {
      if (mounted) {
        setState(() {
          _thumbPaths = List.filled(_thumbCount, null);
          _thumbLoading = false;
        });
      }
      return;
    }
    final id = ++_generationId;
    setState(() {
      _thumbPaths = _visibleThumbnailPaths();
      _thumbLoading = true;
    });
    try {
      final dir = await getTemporaryDirectory();
      final outDir = '${dir.path}/video_editor_thumbs';
      await Directory(outDir).create(recursive: true);

      final pendingItems = <_TimelineThumbnailRequest>[];
      final seenCacheKeys = <String>{};
      var allCached = true;
      var requestIndex = 0;

      for (final segment in sourceSegments) {
        final sourceMs = _sourceDurationFor(segment).inMilliseconds;
        final sourceThumbCount = _thumbCountForDuration(
          Duration(milliseconds: sourceMs),
        );
        for (var slot = 0; slot < sourceThumbCount; slot++) {
          if (id != _generationId || !mounted) return;

          final localTimeMs = (slot * _thumbIntervalMs + _thumbIntervalMs ~/ 2)
              .clamp(0, sourceMs);
          final cacheKey = _thumbnailCacheKey(
            videoPath: segment.videoPath,
            localTimeMs: localTimeMs,
            targetWidth: targetWidth,
            targetHeight: targetHeight,
          );
          if (!seenCacheKeys.add(cacheKey)) continue;

          final videoHash = segment.videoPath.hashCode
              .toUnsigned(32)
              .toRadixString(16);
          final thumbFile =
              '$outDir/${videoEditorTimelineThumbnailFileName(videoHash: videoHash, localTimeMs: localTimeMs, targetWidth: targetWidth, targetHeight: targetHeight)}';

          if (File(thumbFile).existsSync()) {
            _thumbPathBySourceKey[cacheKey] = thumbFile;
            continue;
          }

          allCached = false;
          pendingItems.add(
            _TimelineThumbnailRequest(
              index: requestIndex++,
              cacheKey: cacheKey,
              videoPath: segment.videoPath,
              localTimeMs: localTimeMs,
              outputPath: thumbFile,
              targetWidth: targetWidth,
              targetHeight: targetHeight,
            ),
          );
        }
      }

      // Apply cached results immediately
      if (id != _generationId || !mounted) return;
      setState(() {
        _thumbPaths = _visibleThumbnailPaths();
      });

      if (allCached) {
        if (id != _generationId || !mounted) return;
        setState(() => _thumbLoading = false);
        widget.onThumbnailsGenerated?.call(
          _thumbPaths.whereType<String>().toList(),
        );
        return;
      }

      await _generatePendingThumbnails(id, pendingItems);
      if (id != _generationId || !mounted) return;
      setState(() => _thumbLoading = false);
      widget.onThumbnailsGenerated?.call(
        _thumbPaths.whereType<String>().toList(),
      );
    } catch (_) {
      if (id != _generationId || !mounted) return;
      setState(() {
        _thumbPaths = List.filled(_thumbCount, null);
        _thumbLoading = false;
      });
    }
  }

  Future<void> _generatePendingThumbnails(
    int generationId,
    List<_TimelineThumbnailRequest> items,
  ) async {
    if (items.isEmpty) return;
    final grouped = <String, List<_TimelineThumbnailRequest>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.videoPath, () => []).add(item);
    }

    for (final entry in grouped.entries) {
      if (generationId != _generationId || !mounted) return;
      final groupItems = entry.value;
      var anyApplied = false;
      final itemsByIndex = <int, _TimelineThumbnailRequest>{
        for (final item in groupItems) item.index: item,
      };
      final requests = groupItems
          .map(
            (item) => <String, dynamic>{
              'index': item.index,
              'outputPath': item.outputPath,
              'timeMs': item.localTimeMs,
              'quality': 82,
              'maxWidth': item.targetWidth,
              'maxHeight': item.targetHeight,
            },
          )
          .toList(growable: false);

      try {
        await for (final event in VideoExportNative.streamExtractThumbnails(
          videoPath: entry.key,
          requests: requests,
        )) {
          if (generationId != _generationId || !mounted) return;
          if (event.done) break;
          final index = event.index;
          if (index == null) continue;
          final item = itemsByIndex[index];
          if (item == null) continue;
          final path = event.path ?? event.outputPath;
          if (_applyGeneratedThumbnail(generationId, item, path)) {
            anyApplied = true;
          }
        }
      } catch (_) {
        anyApplied = false;
      }

      if (anyApplied) continue;

      final paths = await VideoExportNative.batchExtractThumbnails(
        videoPath: entry.key,
        requests: requests,
      );
      if (generationId != _generationId || !mounted) return;
      final returnedPaths = paths.toSet();
      for (final item in groupItems) {
        final path =
            returnedPaths.contains(item.outputPath) ||
                File(item.outputPath).existsSync()
            ? item.outputPath
            : null;
        _applyGeneratedThumbnail(generationId, item, path);
      }
    }
  }

  bool _applyGeneratedThumbnail(
    int generationId,
    _TimelineThumbnailRequest item,
    String? path,
  ) {
    if (generationId != _generationId || !mounted) return false;
    if (path == null || path.isEmpty) {
      return false;
    }
    final file = File(path);
    final isUsable = file.existsSync() && file.lengthSync() > 0;
    if (!isUsable) return false;
    setState(() {
      _thumbPathBySourceKey[item.cacheKey] = path;
      _thumbPaths = _visibleThumbnailPaths();
    });
    return true;
  }

  ({VideoSegment segment, Duration localTime})?
  _mapAbsoluteToTimelineSegmentTime(Duration absoluteTime) {
    return _mapAbsoluteToSegmentTime(widget.composition.segments, absoluteTime);
  }

  ({VideoSegment segment, Duration localTime})? _mapAbsoluteToSegmentTime(
    List<VideoSegment> segments,
    Duration absoluteTime,
  ) {
    if (segments.isEmpty) return null;
    if (absoluteTime <= Duration.zero) {
      return (segment: segments.first, localTime: segments.first.trimStart);
    }
    var cursor = Duration.zero;
    for (final segment in segments) {
      final next = cursor + segment.duration;
      if (absoluteTime < next) {
        return (
          segment: segment,
          localTime: segment.trimStart + (absoluteTime - cursor),
        );
      }
      cursor = next;
    }
    final last = segments.last;
    return (segment: last, localTime: last.trimEnd);
  }

  int _thumbnailSampleTimeMs(VideoSegment segment, Duration localTime) {
    final sourceMs = _sourceDurationFor(segment).inMilliseconds;
    if (sourceMs <= 0) return 0;
    final localMs = localTime.inMilliseconds.clamp(0, sourceMs);
    final slot = localMs ~/ _thumbIntervalMs;
    return (slot * _thumbIntervalMs + _thumbIntervalMs ~/ 2).clamp(0, sourceMs);
  }

  String _thumbnailCacheKey({
    required String videoPath,
    required int localTimeMs,
    required int targetWidth,
    required int targetHeight,
  }) {
    return '$videoPath|$localTimeMs|$targetWidth|$targetHeight';
  }

  List<String?> _visibleThumbnailPaths() {
    final totalDuration = _totalDuration;
    final totalMs = totalDuration.inMilliseconds;
    final count = _thumbCountForDuration(totalDuration);
    if (totalMs <= 0 || widget.composition.segments.isEmpty) {
      return List<String?>.filled(count, null);
    }
    final targetWidth = _sourceThumbnailTargetWidth;
    final targetHeight = _sourceThumbnailTargetHeight;
    return List<String?>.generate(count, (index) {
      final absolute = Duration(
        milliseconds: (index * _thumbIntervalMs + _thumbIntervalMs ~/ 2).clamp(
          0,
          totalMs,
        ),
      );
      final mapped = _mapAbsoluteToTimelineSegmentTime(absolute);
      if (mapped == null || mapped.segment.videoPath.isEmpty) return null;
      final sampleTimeMs = _thumbnailSampleTimeMs(
        mapped.segment,
        mapped.localTime,
      );
      final cacheKey = _thumbnailCacheKey(
        videoPath: mapped.segment.videoPath,
        localTimeMs: sampleTimeMs,
        targetWidth: targetWidth,
        targetHeight: targetHeight,
      );
      return _thumbPathBySourceKey[cacheKey];
    });
  }

  Widget _buildLiveTrimSourceThumbnailOverlay(double totalStripWidth) {
    final session = _trimDragSession;
    final localStart = _localDragTrimStart;
    final localEnd = _localDragTrimEnd;
    if (session == null || localStart == null || localEnd == null) {
      return const SizedBox.shrink();
    }

    final segment = widget.composition.segments
        .where((s) => s.id == session.segmentId)
        .firstOrNull;
    if (segment == null || segment.videoPath.isEmpty) {
      return const SizedBox.shrink();
    }

    final handlePixels = _segmentHandlePixels(segment.id, totalStripWidth);
    final sourceMs = _sourceDurationFor(segment).inMilliseconds;
    if (handlePixels == null || sourceMs <= 0) {
      return const SizedBox.shrink();
    }

    final startMs = localStart.inMilliseconds.clamp(0, sourceMs).toInt();
    final endMs = localEnd.inMilliseconds.clamp(startMs, sourceMs).toInt();
    if (endMs <= startMs) return const SizedBox.shrink();

    final slots = <TimelineSourceThumbnailSlot>[];
    final firstSlotStart = (startMs ~/ _thumbIntervalMs) * _thumbIntervalMs;
    for (
      var slotStart = firstSlotStart;
      slotStart < endMs;
      slotStart += _thumbIntervalMs
    ) {
      final visibleStartMs = math.max(slotStart, startMs);
      final visibleEndMs = math.min(slotStart + _thumbIntervalMs, endMs);
      if (visibleEndMs <= visibleStartMs) continue;

      final sampleTimeMs = (slotStart + _thumbIntervalMs ~/ 2)
          .clamp(0, sourceMs)
          .toInt();
      final cacheKey = _thumbnailCacheKey(
        videoPath: segment.videoPath,
        localTimeMs: sampleTimeMs,
        targetWidth: _sourceThumbnailTargetWidth,
        targetHeight: _sourceThumbnailTargetHeight,
      );
      slots.add(
        TimelineSourceThumbnailSlot(
          left:
              handlePixels.left +
              timelineSignedPixelsForDuration(
                Duration(milliseconds: visibleStartMs - startMs),
              ),
          width: timelinePixelsForDuration(
            Duration(milliseconds: visibleEndMs - visibleStartMs),
          ),
          path: _thumbPathBySourceKey[cacheKey],
        ),
      );
    }

    return TimelineSourceThumbPreviewStrip(
      left: handlePixels.left,
      right: handlePixels.right,
      slots: slots,
      thumbLoading: _thumbLoading,
      cacheWidth: _sourceThumbnailTargetWidth,
      cacheHeight: _sourceThumbnailTargetHeight,
    );
  }

  ({double left, double right})? _segmentHandlePixels(
    String? segmentId,
    double totalStripWidth,
  ) {
    final segmentRange = _segmentAbsoluteRange(segmentId);
    if (segmentId == null || segmentRange == null) return null;
    final segment = widget.composition.segments
        .where((s) => s.id == segmentId)
        .firstOrNull;
    if (segment == null) return null;

    final baseLeft = timelineDurationToPixels(
      segmentRange.start,
      _totalDuration,
      totalStripWidth,
    );
    final baseRight = timelineDurationToPixels(
      segmentRange.end,
      _totalDuration,
      totalStripWidth,
    );
    final session = _trimDragSession;
    if (session == null || session.segmentId != segmentId) {
      return (left: baseLeft, right: baseRight);
    }

    final localStart = _localDragTrimStart ?? segment.trimStart;
    final localEnd = _localDragTrimEnd ?? segment.trimEnd;
    return (
      left:
          baseLeft +
          timelineSignedPixelsForDuration(localStart - session.baseTrimStart),
      right:
          baseRight +
          timelineSignedPixelsForDuration(localEnd - session.baseTrimEnd),
    );
  }

  Duration _fractionToDuration(double f) {
    return timelinePixelsToPosition(f, _totalDuration, 1);
  }

  ({Duration start, Duration end})? _segmentAbsoluteRange(String? segmentId) {
    if (!_hasSegments || segmentId == null) return null;
    var cursor = Duration.zero;
    for (final seg in widget.composition.segments) {
      final next = cursor + seg.duration;
      if (seg.id == segmentId) {
        return (start: cursor, end: next);
      }
      cursor = next;
    }
    return null;
  }

  String? _segmentIdAtAbsolute(Duration absolute) {
    final mapped = widget.composition.mapAbsoluteToSegmentTime(absolute);
    return mapped?.segment.id;
  }

  // ── Secondary rows (overlays + audio tracks) ───────────────────────

  int get _secondaryRowCount =>
      widget.composition.layers.length + widget.composition.audioTracks.length;

  double get _secondaryActualHeight {
    if (_secondaryRowCount == 0) return 0;
    return _secondaryRowCount * (timelineSecondaryTrackHeight + 4) + 4;
  }

  // ── Build ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final totalMs = _totalDuration.inMilliseconds;
    final totalStripWidth = _totalStripWidth;
    final thumbCount = _thumbCount;
    final thumbWidth = thumbCount > 0
        ? totalStripWidth / thumbCount
        : totalStripWidth;

    return LayoutBuilder(
      builder: (context, constraints) {
        final media = MediaQuery.of(context);
        final safeScreenHeight =
            media.size.height -
            media.viewPadding.top -
            media.viewPadding.bottom;
        final timelineCap = safeScreenHeight * widget.maxTimelineHeightFactor;
        final boundedParentCap = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : timelineCap;
        const verticalPadding = 16.0;
        const horizontalPadding = 24.0;
        final maxTimelineHeight = math.max(
          0.0,
          math.min(timelineCap, boundedParentCap) - verticalPadding,
        );
        final viewportWidth = math.max(
          0.0,
          constraints.maxWidth - horizontalPadding,
        );
        final halfViewport = viewportWidth / 2;
        final addClipWidth = widget.onAddClip != null ? 52.0 : 0.0;
        final trailingPad = timelineTrailingPadForEndControls(
          viewportWidth,
          addClipWidth,
        );
        final contentWidth =
            halfViewport + totalStripWidth + addClipWidth + trailingPad;
        const addSectionHeight = timelineTrackHeight;
        final hasAddAudio = widget.onAddAudio != null;
        final hasAddText = widget.onAddText != null;

        final mainHeight = timelineTrackHeight + 16 + 4;
        final addAudioPart = hasAddAudio ? 2.0 + addSectionHeight : 0.0;
        final addTextPart = hasAddText ? 2.0 + addSectionHeight : 0.0;
        final addHeight = addAudioPart + addTextPart;
        final maxSecondaryHeight = math.max(
          0.0,
          maxTimelineHeight - mainHeight - addHeight,
        );
        final secondaryHeight = math.min(
          _secondaryActualHeight,
          math.min(_maxSecondaryRowsHeight, maxSecondaryHeight),
        );
        final contentHeight = mainHeight + secondaryHeight + addHeight;

        return Container(
          height: contentHeight + verticalPadding,
          color: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SizedBox(
            height: contentHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Fixed continuous track backgrounds behind the scrollable content
                Positioned.fill(
                  child: TimelineTrackBackgrounds(
                    mainHeight: mainHeight,
                    secondaryHeight: secondaryHeight,
                    addAudioHeight: addAudioPart,
                    addTextHeight: addTextPart,
                  ),
                ),
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollStartNotification &&
                        notification.dragDetails != null) {
                      _isUserDraggingTimeline = true;
                      widget.onUserScrollStart?.call();
                    } else if (notification is ScrollEndNotification) {
                      if (_isUserDraggingTimeline) {
                        widget.onUserScrollEnd?.call();
                      }
                      _isUserDraggingTimeline = false;
                    }
                    return false;
                  },
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    controller: _scrollController,
                    physics: _isDraggingTrimHandle
                        ? const NeverScrollableScrollPhysics()
                        : const ClampingScrollPhysics(),
                    child: SizedBox(
                      width: contentWidth,
                      height: contentHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: halfViewport),
                          SizedBox(
                            width: totalStripWidth,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // ── Time ruler ──
                                TimelineTimeRuler(
                                  totalStripWidth: totalStripWidth,
                                  totalMs: totalMs,
                                ),
                                const SizedBox(height: 4),
                                // ── Main video track row ──
                                _buildMainTrackRow(totalStripWidth, thumbWidth),
                                // ── Secondary rows (overlays + audio) ──
                                if (_secondaryRowCount > 0)
                                  _buildSecondaryRows(
                                    totalStripWidth,
                                    secondaryHeight,
                                  ),
                                // ── Add buttons ──
                                if (hasAddAudio || hasAddText) ...[
                                  if (hasAddAudio) ...[
                                    const SizedBox(height: 2),
                                    TimelineAddTrackButton(
                                      icon: Icons.add,
                                      label: context.l10n.addVoiceover,
                                      onTap: widget.onAddAudio!,
                                      fullWidth: true,
                                    ),
                                  ],
                                  if (hasAddText) ...[
                                    const SizedBox(height: 2),
                                    TimelineAddTrackButton(
                                      icon: Icons.add,
                                      label: context.l10n.addText,
                                      onTap: widget.onAddText!,
                                      fullWidth: true,
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                          if (widget.onAddClip != null)
                            GestureDetector(
                              onTap: widget.onAddClip,
                              child: Container(
                                width: 44,
                                height: timelineTrackHeight,
                                margin: const EdgeInsets.only(top: 20, left: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          SizedBox(width: trailingPad),
                        ],
                      ),
                    ),
                  ),
                ),
                // ── Mute icon pinned to the left edge ──
                Positioned(
                  left: 0,
                  top: mainHeight - timelineTrackHeight,
                  child: Container(
                    height: timelineTrackHeight,
                    padding: const EdgeInsets.only(left: 12, right: 24),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withValues(alpha: 0.8),
                          Colors.black.withValues(alpha: 0.0),
                        ],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                    child: TimelineMuteIcon(
                      muted: widget.composition.muteOriginal,
                      onTap: () => widget.onMuteOriginal(
                        !widget.composition.muteOriginal,
                      ),
                    ),
                  ),
                ),
                // ── Center playhead line with vertical pill ──
                Positioned.fill(child: TimelinePlayhead(height: contentHeight)),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Main video track row (mute icon on far right) ─────────────────

  Widget _buildMainTrackRow(double totalStripWidth, double thumbWidth) {
    return SizedBox(
      height: timelineTrackHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Thumbnail strip + overlays
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (details) {
              final dx = details.localPosition.dx;
              final fraction = (dx / totalStripWidth).clamp(0.0, 1.0);
              final absolute = _fractionToDuration(fraction);
              if (_hasSegments) {
                final segId = _segmentIdAtAbsolute(absolute);
                if (segId != null) {
                  widget.onSegmentSelected?.call(segId);
                } else if (widget.composition.primarySegment != null) {
                  widget.onSegmentSelected?.call(
                    widget.composition.primarySegment!.id,
                  );
                }
              }
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _buildThumbStripScrollable(totalStripWidth, thumbWidth),
                _buildLiveTrimSourceThumbnailOverlay(totalStripWidth),
                _buildSegmentBoundariesOverlay(totalStripWidth),
                _buildSelectionOverlay(totalStripWidth),
                _buildTrimHandlesOverlay(totalStripWidth, thumbWidth),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Secondary rows container ──────────────────────────────────────

  Widget _buildSecondaryRows(double totalStripWidth, double height) {
    if (height <= 0) return const SizedBox.shrink();
    final totalMs = _totalDuration.inMilliseconds;
    final audioTracks = widget.composition.audioTracks;
    final layers = widget.composition.layers;

    final children = <Widget>[];

    // Audio track rows
    for (final track in audioTracks) {
      children.add(
        TimelineAudioTrackBar(
          track: track,
          totalStripWidth: totalStripWidth,
          totalMs: totalMs,
          onMuteToggle: widget.onAudioTrackMuteToggle,
        ),
      );
    }

    // Overlay layer rows (text, sticker, drawing)
    for (final layer in layers) {
      children.add(
        TimelineOverlayTrackBar(
          layer: layer,
          totalDuration: _totalDuration,
          totalStripWidth: totalStripWidth,
          onTap: () => widget.onOverlayTrackTap?.call(layer.id),
        ),
      );
    }

    // If they fit without scrolling, just show them
    if (_secondaryActualHeight <= height) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      );
    }

    // Vertical scroll for overflow
    return SizedBox(
      height: height,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.only(top: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }

  // ── Existing strip / overlay builders (unchanged) ─────────────────

  Widget _buildThumbStripScrollable(double totalStripWidth, double thumbWidth) {
    final hasVideo =
        _hasSegments &&
        widget.composition.segments.any(
          (s) => s.videoPath.isNotEmpty && File(s.videoPath).existsSync(),
        );
    if (!hasVideo) {
      return TimelineNoVideoTrack(totalStripWidth: totalStripWidth);
    }

    final devicePixelRatio = _thumbnailDevicePixelRatio;
    final cacheWidth = videoEditorTimelineThumbnailTargetPixels(
      thumbWidth,
      devicePixelRatio,
    );
    final cacheHeight = videoEditorTimelineThumbnailTargetPixels(
      timelineTrackHeight,
      devicePixelRatio,
    );
    final visibleThumbPaths = _visibleThumbnailPaths();
    return TimelineThumbStrip(
      thumbPaths: visibleThumbPaths,
      thumbLoading: _thumbLoading,
      thumbWidth: thumbWidth,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      totalStripWidth: totalStripWidth,
      thumbCount: _thumbCount,
    );
  }

  Widget _buildSegmentBoundariesOverlay(double totalStripWidth) {
    if (!_hasSegments || widget.composition.segments.length < 2) {
      return const SizedBox.shrink();
    }
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) return const SizedBox.shrink();
    var cursor = Duration.zero;
    final children = <Widget>[];
    final segments = widget.composition.segments;
    for (var i = 0; i < segments.length - 1; i++) {
      cursor += segments[i].duration;
      final frac = cursor.inMilliseconds / totalMs;
      final x = (frac * totalStripWidth).clamp(0.0, totalStripWidth);
      children.add(
        Positioned(
          left: x - 1,
          top: 0,
          child: IgnorePointer(
            child: Container(
              width: 2,
              height: timelineTrackHeight,
              color: Colors.white70,
            ),
          ),
        ),
      );
    }
    return Stack(children: children);
  }

  Widget _buildSelectionOverlay(double totalStripWidth) {
    if (!widget.isVideoTrackSelected) return const SizedBox.shrink();
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) return const SizedBox.shrink();
    final handlePixels = _segmentHandlePixels(
      _effectiveSelectedSegmentId,
      totalStripWidth,
    );
    if (handlePixels == null) return const SizedBox.shrink();
    final leftPx = handlePixels.left;
    final rightPx = handlePixels.right;
    final width = (rightPx - leftPx).clamp(4.0, double.infinity);
    // Only show a subtle tint — the trim handles draw the yellow borders.
    return Positioned(
      left: leftPx,
      top: 0,
      child: IgnorePointer(
        child: Container(
          width: width,
          height: timelineTrackHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Colors.yellow.withValues(alpha: 0.08),
          ),
        ),
      ),
    );
  }

  Widget _buildTrimHandlesOverlay(double totalStripWidth, double thumbWidth) {
    // Only show trim handles when track is explicitly selected
    if (!widget.isVideoTrackSelected) return const SizedBox.shrink();
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) return const SizedBox.shrink();
    final segmentId = _effectiveSelectedSegmentId;
    final segmentRange = _hasSegments ? _segmentAbsoluteRange(segmentId) : null;
    if (segmentId == null || segmentRange == null) {
      return const SizedBox.shrink();
    }
    if (widget.onSegmentTrimChange == null) return const SizedBox.shrink();

    final handlePixels = _segmentHandlePixels(segmentId, totalStripWidth);
    if (handlePixels == null) return const SizedBox.shrink();

    return TimelineTrimHandlesOverlay(
      totalStripWidth: totalStripWidth,
      leftPx: handlePixels.left,
      rightPx: handlePixels.right,
      onPointerDown: _onTrimHandlePointerDown,
    );
  }

  void _endTimelineScrollTrackingIfNeeded() {
    if (!_isUserDraggingTimeline) return;
    _isUserDraggingTimeline = false;
    widget.onUserScrollEnd?.call();
  }

  void _requestTrimPreviewSeek(
    Duration target, {
    bool immediate = false,
    Duration? clampDuration,
    bool forceDispatch = false,
  }) {
    _pendingTrimPreviewSeek = clampTimelinePosition(
      target,
      clampDuration ?? _trimPreviewTotalDuration,
    );
    _pendingTrimPreviewSeekClampDuration =
        clampDuration ?? _trimPreviewTotalDuration;
    _pendingTrimPreviewForceDispatch = forceDispatch;
    if (immediate || !_sentImmediateTrimPreviewSeek) {
      _sentImmediateTrimPreviewSeek = true;
      _flushTrimPreviewSeek();
      return;
    }
    if (_trimPreviewSeekTimer?.isActive ?? false) return;
    _trimPreviewSeekTimer = Timer(_trimPreviewSeekInterval, () {
      _trimPreviewSeekTimer = null;
      _flushTrimPreviewSeek();
    });
  }

  void _flushTrimPreviewSeek() {
    final target = _pendingTrimPreviewSeek;
    final clampDuration = _pendingTrimPreviewSeekClampDuration;
    final forceDispatch = _pendingTrimPreviewForceDispatch;
    _pendingTrimPreviewSeek = null;
    _pendingTrimPreviewSeekClampDuration = null;
    _pendingTrimPreviewForceDispatch = false;
    if (target == null || (!forceDispatch && target == _lastTrimPreviewSeek)) {
      return;
    }
    _lastTrimPreviewSeek = target;
    _dispatchSeek(target, clampDuration: clampDuration);
  }

  void _cancelTrimPreviewSeek() {
    _trimPreviewSeekTimer?.cancel();
    _trimPreviewSeekTimer = null;
    _pendingTrimPreviewSeek = null;
    _pendingTrimPreviewSeekClampDuration = null;
    _pendingTrimPreviewForceDispatch = false;
  }

  void _dispatchSeek(Duration target, {Duration? clampDuration}) {
    final clampedTarget = clampTimelinePosition(
      target,
      clampDuration ?? _totalDuration,
    );
    if (!mounted) return;
    if (WidgetsBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      widget.onSeek(clampedTarget);
      return;
    }

    _pendingDeferredSeek = clampedTarget;
    if (_deferredSeekScheduled) return;
    _deferredSeekScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _deferredSeekScheduled = false;
      final deferredTarget = _pendingDeferredSeek;
      _pendingDeferredSeek = null;
      if (!mounted || deferredTarget == null) return;
      widget.onSeek(deferredTarget);
    });
  }

  void _addTrimPointerRoute(int pointerId) {
    _removeTrimPointerRoute();
    _trimRoutedPointerId = pointerId;
    GestureBinding.instance.pointerRouter.addRoute(
      pointerId,
      _handleTrimPointerRoute,
    );
  }

  void _removeTrimPointerRoute() {
    final pointerId = _trimRoutedPointerId;
    if (pointerId == null) return;
    GestureBinding.instance.pointerRouter.removeRoute(
      pointerId,
      _handleTrimPointerRoute,
    );
    _trimRoutedPointerId = null;
  }

  void _handleTrimPointerRoute(PointerEvent event) {
    final session = _trimDragSession;
    if (session == null || event.pointer != session.pointerId) return;
    if (event is PointerMoveEvent) {
      _updateTrimHandleDrag(session.side, event.position.dx);
    } else if (event is PointerUpEvent) {
      _finishTrimHandleDrag(event.pointer, commit: true);
    } else if (event is PointerCancelEvent) {
      _finishTrimHandleDrag(event.pointer, commit: false);
    }
  }

  void _beginTrimHandleDrag(
    TimelineTrimHandleSide side,
    Offset globalPosition,
    int pointerId,
  ) {
    if (_trimDragSession != null) {
      _resetTrimDragFields();
    }
    final segmentId = _effectiveSelectedSegmentId;
    final segmentRange = _segmentAbsoluteRange(segmentId);
    if (segmentId == null || segmentRange == null) return;
    final seg = widget.composition.segments
        .where((s) => s.id == segmentId)
        .firstOrNull;
    if (seg == null) return;
    _endTimelineScrollTrackingIfNeeded();
    _cancelTrimPreviewSeek();
    _addTrimPointerRoute(pointerId);
    setState(() {
      _isDraggingTrimHandle = true;
      _sentImmediateTrimPreviewSeek = false;
      _lastTrimPreviewSeek = null;
      _trimDragSession = TimelineTrimDragSession(
        side: side,
        segmentId: seg.id,
        pointerId: pointerId,
        startGlobalX: globalPosition.dx,
        segmentTimelineStart: segmentRange.start,
        baseTrimStart: seg.trimStart,
        baseTrimEnd: seg.trimEnd,
        originalDuration: seg.originalDuration,
      );
      _localDragTrimStart = seg.trimStart;
      _localDragTrimEnd = seg.trimEnd;
    });
  }

  void _updateTrimHandleDrag(TimelineTrimHandleSide side, double globalX) {
    final session = _trimDragSession;
    if (session == null || session.side != side) return;
    final update = session.update(globalX);
    final rangeChanged =
        update.start != _localDragTrimStart || update.end != _localDragTrimEnd;
    if (!rangeChanged) return;
    setState(() {
      _localDragTrimStart = update.start;
      _localDragTrimEnd = update.end;
    });
    widget.onSegmentTrimPreview?.call(
      session.segmentId,
      update.start,
      update.end,
    );
    _requestTrimPreviewSeek(update.seekTarget, forceDispatch: true);
  }

  void _finishTrimHandleDrag(int pointerId, {required bool commit}) {
    final session = _trimDragSession;
    if (session != null && session.pointerId != pointerId) return;
    final start = _localDragTrimStart;
    final end = _localDragTrimEnd;
    if (session == null || start == null || end == null) {
      _clearTrimDragState();
      return;
    }
    final shouldCommit = commit && session.changed(start, end);
    final finalSeekTarget = session.side == TimelineTrimHandleSide.start
        ? session.segmentTimelineStart
        : session.segmentTimelineStart + (end - start);
    final previewTotalDuration = _trimPreviewTotalDuration;
    _clearTrimDragState();
    if (shouldCommit) {
      _requestTrimPreviewSeek(
        finalSeekTarget,
        immediate: true,
        clampDuration: previewTotalDuration,
        forceDispatch: true,
      );
      widget.onSegmentTrimChange?.call(session.segmentId, start, end);
    } else {
      _cancelTrimPreviewSeek();
      widget.onSegmentTrimPreviewEnd?.call();
    }
  }

  void _onTrimHandlePointerDown(
    TimelineTrimHandleSide side,
    PointerDownEvent event,
  ) {
    _beginTrimHandleDrag(side, event.position, event.pointer);
  }

  void _clearTrimDragState() {
    if (!mounted) {
      _resetTrimDragFields();
      return;
    }
    setState(_resetTrimDragFields);
  }

  void _resetTrimDragFields() {
    _removeTrimPointerRoute();
    _isDraggingTrimHandle = false;
    _trimDragSession = null;
    _localDragTrimStart = null;
    _localDragTrimEnd = null;
  }
}
