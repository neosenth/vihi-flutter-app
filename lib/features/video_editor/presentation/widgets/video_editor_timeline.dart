import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../app.dart';
import '../../data/video_export_native.dart';
import '../../domain/audio_track.dart';
import '../../domain/overlay_layer.dart';
import '../../domain/video_editor_composition.dart';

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

/// Timeline: horizontally scrollable track (thumbnails), fixed center playhead, "+ Add audio/text", hint.
/// Secondary rows (text overlays, audio tracks) appear below the main track and scroll vertically.
class VideoEditorTimeline extends StatefulWidget {
  final Duration currentPosition;
  final ValueListenable<Duration> currentPositionNotifier;
  final VideoEditorComposition composition;
  final void Function(Duration position) onSeek;
  final void Function(String segmentId, Duration start, Duration end)?
  onSegmentTrimChange;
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

  const VideoEditorTimeline({
    super.key,
    required this.currentPosition,
    required this.currentPositionNotifier,
    required this.composition,
    required this.onSeek,
    this.onSegmentTrimChange,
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
    required this.videoPath,
    required this.localTimeMs,
    required this.outputPath,
    required this.targetWidth,
    required this.targetHeight,
  });

  final int index;
  final String videoPath;
  final int localTimeMs;
  final String outputPath;
  final int targetWidth;
  final int targetHeight;
}

class _VideoEditorTimelineState extends State<VideoEditorTimeline> {
  static const double _trackHeight = 44.0;
  static const double _secondaryTrackHeight = 32.0;
  static const double _muteIconWidth = 28.0;
  static const double _handleWidth = 14.0;
  static const Duration _minTrimDuration = Duration(milliseconds: 500);
  static const double _pixelsPerSecond = 40.0;

  /// One thumbnail per second (CapCut-style dense thumbnails).
  static const int _thumbIntervalMs = 1000;

  /// Max height for the vertically scrollable secondary-rows area.
  static const double _maxSecondaryRowsHeight = 4 * (_secondaryTrackHeight + 4);

  /// Debounce delay so we don't regenerate on every frame while user drags trim.
  static const Duration _debounceDuration = Duration(milliseconds: 400);

  /// Dynamic thumb count based on duration and interval.
  int get _thumbCount {
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) return 1;
    return (totalMs / _thumbIntervalMs).ceil().clamp(1, 500);
  }

  /// Fixed-length list; null = not yet loaded.
  List<String?> _thumbPaths = [];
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

  bool get _hasSegments => widget.composition.hasSegments;

  Duration get _totalDuration => widget.composition.totalDuration;

  String? get _effectiveSelectedSegmentId {
    if (!_hasSegments) return null;
    final requested = widget.selectedSegmentId;
    if (requested != null &&
        widget.composition.segments.any((s) => s.id == requested)) {
      return requested;
    }
    return widget.composition.primarySegment?.id;
  }

  double get _totalStripWidth =>
      _totalDuration.inMilliseconds * _pixelsPerSecond / 1000;

  double get _thumbnailDevicePixelRatio {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return 2.0;
    return views.first.devicePixelRatio;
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
    final totalStripWidth = _totalStripWidth;
    final totalMs = _totalDuration.inMilliseconds;
    if (totalStripWidth <= 0 || totalMs <= 0) return;
    final offset = _scrollController.offset;
    final positionInTimeline = offset.clamp(0.0, totalStripWidth);
    final fraction = positionInTimeline / totalStripWidth;
    widget.onSeek(_fractionToDuration(fraction));
  }

  @override
  void didUpdateWidget(covariant VideoEditorTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.composition.segments != widget.composition.segments) {
      _scheduleThumbnailGeneration();
    }
  }

  @override
  void dispose() {
    widget.currentPositionNotifier.removeListener(_onPositionChanged);
    _scrollController.removeListener(_onScrollChanged);
    _scrollController.dispose();
    _debounceTimer?.cancel();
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
    final targetOffset = (currentMs / totalMs) * totalStripWidth;
    final clamped = targetOffset.clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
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
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) {
      if (mounted) {
        setState(() {
          _thumbPaths = List.filled(_thumbCount, null);
          _thumbLoading = false;
        });
      }
      return;
    }
    final id = ++_generationId;
    final count = _thumbCount;
    final thumbWidth = count > 0 ? _totalStripWidth / count : _totalStripWidth;
    final devicePixelRatio = _thumbnailDevicePixelRatio;
    final targetWidth = videoEditorTimelineThumbnailTargetPixels(
      thumbWidth,
      devicePixelRatio,
    );
    final targetHeight = videoEditorTimelineThumbnailTargetPixels(
      _trackHeight,
      devicePixelRatio,
    );
    setState(() {
      _thumbPaths = List.filled(count, null);
      _thumbLoading = true;
    });
    try {
      final dir = await getTemporaryDirectory();
      final outDir = '${dir.path}/video_editor_thumbs';
      await Directory(outDir).create(recursive: true);

      final pendingItems = <_TimelineThumbnailRequest>[];
      final cachedPaths = List<String?>.filled(count, null);
      var allCached = true;

      for (var index = 0; index < count; index++) {
        if (id != _generationId || !mounted) return;

        final timeMs = (index * _thumbIntervalMs + _thumbIntervalMs ~/ 2).clamp(
          0,
          totalMs,
        );
        final absolute = Duration(milliseconds: timeMs);
        final mapped = widget.composition.mapAbsoluteToSegmentTime(absolute);
        final videoPath = mapped?.segment.videoPath;
        final localTimeMs = mapped != null
            ? mapped.localTime.inMilliseconds
            : timeMs;

        if (videoPath == null ||
            videoPath.isEmpty ||
            !File(videoPath).existsSync()) {
          continue;
        }

        final videoHash = videoPath.hashCode.toUnsigned(32).toRadixString(16);
        final thumbFile =
            '$outDir/${videoEditorTimelineThumbnailFileName(videoHash: videoHash, localTimeMs: localTimeMs, targetWidth: targetWidth, targetHeight: targetHeight)}';

        if (File(thumbFile).existsSync()) {
          cachedPaths[index] = thumbFile;
          continue;
        }

        allCached = false;
        pendingItems.add(
          _TimelineThumbnailRequest(
            index: index,
            videoPath: videoPath,
            localTimeMs: localTimeMs,
            outputPath: thumbFile,
            targetWidth: targetWidth,
            targetHeight: targetHeight,
          ),
        );
      }

      // Apply cached results immediately
      if (cachedPaths.any((p) => p != null)) {
        if (id != _generationId || !mounted) return;
        setState(() {
          for (var i = 0; i < count; i++) {
            if (cachedPaths[i] != null && i < _thumbPaths.length) {
              _thumbPaths[i] = cachedPaths[i];
            }
          }
        });
      }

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
    if (path == null || path.isEmpty || item.index >= _thumbPaths.length) {
      return false;
    }
    final file = File(path);
    final isUsable = file.existsSync() && file.lengthSync() > 0;
    if (!isUsable) return false;
    setState(() {
      if (item.index < _thumbPaths.length) {
        _thumbPaths[item.index] = path;
      }
    });
    return true;
  }

  double _durationToFraction(Duration d) {
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) return 0;
    return (d.inMilliseconds.clamp(0, totalMs)) / totalMs;
  }

  Duration _fractionToDuration(double f) {
    final totalMs = _totalDuration.inMilliseconds;
    final ms = (f * totalMs).round().clamp(0, totalMs);
    return Duration(milliseconds: ms);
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
    return _secondaryRowCount * (_secondaryTrackHeight + 4) + 4;
  }

  double get _secondaryClampedHeight =>
      _secondaryActualHeight.clamp(0, _maxSecondaryRowsHeight);

  // ── Build ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final totalMs = _totalDuration.inMilliseconds;
    final totalStripWidth = _totalStripWidth;
    final thumbCount = _thumbCount;
    final thumbWidth = thumbCount > 0
        ? totalStripWidth / thumbCount
        : totalStripWidth;

    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final viewportWidth = constraints.maxWidth;
              final halfViewport = viewportWidth / 2;
              final addClipWidth = widget.onAddClip != null ? 52.0 : 0.0;
              final contentWidth =
                  halfViewport + totalStripWidth + addClipWidth + halfViewport;
              const addSectionHeight = 44.0;
              final hasAddAudio = widget.onAddAudio != null;
              final hasAddText = widget.onAddText != null;

              // Main track + timestamp
              final mainHeight =
                  _trackHeight + 16 + 4; // +4 for ruler bottom padding
              // Secondary rows (clipped to max)
              final secondaryHeight = _secondaryClampedHeight;
              // Add buttons — each present row gets a 2px top separator
              final addAudioPart = hasAddAudio ? 2.0 + addSectionHeight : 0.0;
              final addTextPart = hasAddText ? 2.0 + addSectionHeight : 0.0;
              final addHeight = addAudioPart + addTextPart;
              final contentHeight = mainHeight + secondaryHeight + addHeight;

              return SizedBox(
                height: contentHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Fixed continuous track backgrounds behind the scrollable content
                    Positioned.fill(
                      child: IgnorePointer(
                        ignoring:
                            true, // Will let touches pass to scrollview, except where manually handled
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(height: mainHeight - _trackHeight),
                            // Video Track background layer
                            Container(
                              height: _trackHeight,
                              color: const Color(0xFF1A1A1A),
                            ),
                            if (_secondaryRowCount > 0)
                              Container(
                                height: secondaryHeight,
                                color: const Color(0xFF1A1A1A),
                              ),
                            if (hasAddAudio) ...[
                              Container(height: 2, color: Colors.black),
                              Container(
                                height: addSectionHeight,
                                color: const Color(0xFF222222),
                              ),
                            ],
                            if (hasAddText) ...[
                              Container(height: 2, color: Colors.black),
                              Container(
                                height: addSectionHeight,
                                color: const Color(0xFF222222),
                              ),
                            ],
                          ],
                        ),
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
                            : const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics(),
                              ),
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
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // ── Time ruler ──
                                    _buildTimeRuler(totalStripWidth, totalMs),
                                    const SizedBox(height: 4),
                                    // ── Main video track row ──
                                    _buildMainTrackRow(
                                      totalStripWidth,
                                      thumbWidth,
                                    ),
                                    // ── Secondary rows (overlays + audio) ──
                                    if (_secondaryRowCount > 0)
                                      _buildSecondaryRows(totalStripWidth),
                                    // ── Add buttons ──
                                    if (hasAddAudio || hasAddText) ...[
                                      if (hasAddAudio) ...[
                                        const SizedBox(height: 2),
                                        _AddTrackButton(
                                          icon: Icons.add,
                                          label: context.l10n.addVoiceover,
                                          onTap: widget.onAddAudio!,
                                          fullWidth: true,
                                        ),
                                      ],
                                      if (hasAddText) ...[
                                        const SizedBox(height: 2),
                                        _AddTrackButton(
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
                                    height: _trackHeight,
                                    margin: const EdgeInsets.only(
                                      top: 20,
                                      left: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.15,
                                      ),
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
                              SizedBox(width: halfViewport),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // ── Mute icon pinned to the left edge ──
                    Positioned(
                      left: 0,
                      top: mainHeight - _trackHeight,
                      child: Container(
                        height: _trackHeight,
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
                        child: _MuteIcon(
                          muted: widget.composition.muteOriginal,
                          onTap: () => widget.onMuteOriginal(
                            !widget.composition.muteOriginal,
                          ),
                        ),
                      ),
                    ),
                    // ── Center playhead line with vertical pill ──
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Center(
                          child: SizedBox(
                            width: 14,
                            child: Stack(
                              alignment: Alignment.topCenter,
                              clipBehavior: Clip.none,
                              children: [
                                // Full vertical playhead line
                                Container(
                                  width: 2,
                                  height: contentHeight,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Time ruler with smart intervals ────────────────────────────────

  Widget _buildTimeRuler(double totalStripWidth, int totalMs) {
    if (totalMs <= 0 || totalStripWidth <= 0) {
      return const SizedBox(height: 16);
    }
    // Choose nice interval: 1s, 2s, 5s, 10s, 15s, 30s, 60s
    double intervalSec = 1;
    for (final candidate in [1, 2, 5, 10, 15, 30, 60]) {
      final pixelSpan = candidate * _pixelsPerSecond;
      if (pixelSpan >= 40) {
        intervalSec = candidate.toDouble();
        break;
      }
    }
    final count = (totalMs / 1000 / intervalSec).floor();
    return SizedBox(
      height: 16,
      width: totalStripWidth,
      child: Stack(
        children: List.generate(count + 1, (i) {
          final sec = i * intervalSec;
          final px = sec * _pixelsPerSecond;
          if (px > totalStripWidth) return const SizedBox.shrink();
          final label = sec < 60
              ? '${sec.toInt()}s'
              : '${(sec ~/ 60)}:${(sec.toInt() % 60).toString().padLeft(2, '0')}';
          return Positioned(
            left: px,
            top: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 1, height: 4, color: Colors.white38),
                const SizedBox(height: 1),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white54, fontSize: 9),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ── Main video track row (mute icon on far right) ─────────────────

  Widget _buildMainTrackRow(double totalStripWidth, double thumbWidth) {
    return SizedBox(
      height: _trackHeight,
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

  Widget _buildSecondaryRows(double totalStripWidth) {
    final totalMs = _totalDuration.inMilliseconds;
    final audioTracks = widget.composition.audioTracks;
    final layers = widget.composition.layers;

    final children = <Widget>[];

    // Audio track rows
    for (final track in audioTracks) {
      children.add(_buildAudioTrackBar(track, totalStripWidth, totalMs));
    }

    // Overlay layer rows (text, sticker, drawing)
    for (final layer in layers) {
      children.add(_buildOverlayTrackBar(layer, totalStripWidth, totalMs));
    }

    // If they fit without scrolling, just show them
    if (_secondaryActualHeight <= _maxSecondaryRowsHeight) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      );
    }

    // Vertical scroll for overflow
    return SizedBox(
      height: _maxSecondaryRowsHeight,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }

  // ── Audio track bar ───────────────────────────────────────────────

  Widget _buildAudioTrackBar(
    AudioTrack track,
    double totalStripWidth,
    int totalMs,
  ) {
    final startFrac = totalMs > 0
        ? track.startTime.inMilliseconds / totalMs
        : 0.0;
    final endFrac = totalMs > 0 ? track.endTime.inMilliseconds / totalMs : 1.0;
    final leftPx = (startFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final rightPx = (endFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final width = (rightPx - leftPx).clamp(4.0, totalStripWidth);

    final barColor = track.type == AudioTrackType.voiceover
        ? const Color(0xFF2196F3) // Blue for voiceover
        : const Color(0xFFE91E63); // Pink for music

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SizedBox(
        height: _secondaryTrackHeight,
        child: Stack(
          children: [
            // Gray background (empty track)
            Container(
              height: _secondaryTrackHeight,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Colored bar for this audio track
            Positioned(
              left: leftPx,
              child: Container(
                width: width,
                height: _secondaryTrackHeight,
                decoration: BoxDecoration(
                  color: track.muted
                      ? barColor.withValues(alpha: 0.3)
                      : barColor.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  track.label.isNotEmpty ? track.label : track.type.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
            // Mute icon pinned to far right
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    widget.onAudioTrackMuteToggle?.call(track.id, !track.muted),
                child: Container(
                  width: _muteIconWidth,
                  alignment: Alignment.center,
                  child: Icon(
                    track.muted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    size: 16,
                    color: track.muted ? Colors.white38 : Colors.white70,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Overlay track bar ─────────────────────────────────────────────

  Widget _buildOverlayTrackBar(
    OverlayLayer layer,
    double totalStripWidth,
    int totalMs,
  ) {
    // If no timing, span entire duration
    final start = layer.startTime ?? Duration.zero;
    final end = layer.endTime ?? _totalDuration;
    final startFrac = totalMs > 0 ? start.inMilliseconds / totalMs : 0.0;
    final endFrac = totalMs > 0 ? end.inMilliseconds / totalMs : 1.0;
    final leftPx = (startFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final rightPx = (endFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final width = (rightPx - leftPx).clamp(4.0, totalStripWidth);

    final barColor = Color(layer.timelineColor);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SizedBox(
        height: _secondaryTrackHeight,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onOverlayTrackTap?.call(layer.id),
          child: Stack(
            children: [
              // Gray background
              Container(
                height: _secondaryTrackHeight,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              // Colored bar
              Positioned(
                left: leftPx,
                child: Container(
                  width: width,
                  height: _secondaryTrackHeight,
                  decoration: BoxDecoration(
                    color: barColor.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    layer.timelineLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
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
      return Container(
        width: totalStripWidth,
        height: _trackHeight,
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(
            context.l10n.noVideo,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ),
      );
    }

    final count = _thumbCount;
    final devicePixelRatio = _thumbnailDevicePixelRatio;
    final cacheWidth = videoEditorTimelineThumbnailTargetPixels(
      thumbWidth,
      devicePixelRatio,
    );
    final cacheHeight = videoEditorTimelineThumbnailTargetPixels(
      _trackHeight,
      devicePixelRatio,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: totalStripWidth,
        height: _trackHeight,
        child: Row(
          children: List.generate(count, (i) {
            final p = i < _thumbPaths.length ? _thumbPaths[i] : null;
            final path = (p != null && File(p).existsSync()) ? p : null;
            return SizedBox(
              width: thumbWidth,
              height: _trackHeight,
              child: path != null
                  ? Image.file(
                      File(path),
                      fit: BoxFit.cover,
                      width: thumbWidth,
                      height: _trackHeight,
                      cacheWidth: cacheWidth,
                      cacheHeight: cacheHeight,
                      filterQuality: FilterQuality.medium,
                      gaplessPlayback: true,
                    )
                  : Container(
                      color: const Color(0xFF1A1A1A),
                      child: _thumbLoading
                          ? Center(
                              child: Container(
                                width: thumbWidth,
                                height: _trackHeight,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.grey.shade900,
                                      Colors.grey.shade800,
                                      Colors.grey.shade900,
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : null,
                    ),
            );
          }),
        ),
      ),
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
    for (var i = 0; i < widget.composition.segments.length - 1; i++) {
      cursor += widget.composition.segments[i].duration;
      final frac = cursor.inMilliseconds / totalMs;
      final x = (frac * totalStripWidth).clamp(0.0, totalStripWidth);
      children.add(
        Positioned(
          left: x - 1,
          top: 0,
          child: IgnorePointer(
            child: Container(
              width: 2,
              height: _trackHeight,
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
    final segRange = _segmentAbsoluteRange(_effectiveSelectedSegmentId);
    if (segRange == null) return const SizedBox.shrink();
    final left = segRange.start;
    final right = segRange.end;
    final leftFrac = _durationToFraction(left);
    final rightFrac = _durationToFraction(right);
    final leftPx = (leftFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final rightPx = (rightFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final width = (rightPx - leftPx).clamp(4.0, totalStripWidth);
    // Only show a subtle tint — the trim handles draw the yellow borders.
    return Positioned(
      left: leftPx,
      top: 0,
      child: IgnorePointer(
        child: Container(
          width: width,
          height: _trackHeight,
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

    final seg = widget.composition.segments
        .where((s) => s.id == segmentId)
        .firstOrNull;
    if (seg == null) return const SizedBox.shrink();

    final activeStart = segmentRange.start;
    final activeEnd = segmentRange.end;

    // Calculate un-dragged pixel bounds
    final baseLeftPx = (_durationToFraction(activeStart) * totalStripWidth)
        .clamp(0.0, totalStripWidth);
    final baseRightPx = (_durationToFraction(activeEnd) * totalStripWidth)
        .clamp(0.0, totalStripWidth);

    double leftPx = baseLeftPx;
    double rightPx = baseRightPx;

    // Apply visual drag overrides smoothly without shrinking parent track
    final isLocalDragging =
        _isDraggingTrimHandle &&
        _localDragTrimStart != null &&
        _localDragTrimEnd != null;
    if (isLocalDragging) {
      final startDiffPx =
          ((_localDragTrimStart! - seg.trimStart).inMilliseconds / 1000.0) *
          _pixelsPerSecond;
      final endDiffPx =
          ((_localDragTrimEnd! - seg.trimEnd).inMilliseconds / 1000.0) *
          _pixelsPerSecond;
      leftPx = (baseLeftPx + startDiffPx).clamp(0.0, totalStripWidth);
      rightPx = (baseRightPx + endDiffPx).clamp(0.0, totalStripWidth);
    }

    Widget buildHandle({required bool isLeft}) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragDown: (_) {
          // Immediately stop any timeline scrolling by disabling the physics
          setState(() {
            _isDraggingTrimHandle = true;
          });
        },
        onHorizontalDragStart: (d) {
          setState(() {
            _isDraggingTrimHandle = true;
            _localDragTrimStart = seg.trimStart;
            _localDragTrimEnd = seg.trimEnd;
          });
        },
        onHorizontalDragEnd: (d) {
          if (_localDragTrimStart != null && _localDragTrimEnd != null) {
            if (seg.trimStart != _localDragTrimStart ||
                seg.trimEnd != _localDragTrimEnd) {
              widget.onSegmentTrimChange!(
                segmentId,
                _localDragTrimStart!,
                _localDragTrimEnd!,
              );
            }
          }
          setState(() {
            _isDraggingTrimHandle = false;
            _localDragTrimStart = null;
            _localDragTrimEnd = null;
          });
        },
        onHorizontalDragCancel: () {
          setState(() {
            _isDraggingTrimHandle = false;
            _localDragTrimStart = null;
            _localDragTrimEnd = null;
          });
        },
        onHorizontalDragUpdate: (d) {
          if (_localDragTrimStart == null || _localDragTrimEnd == null) return;

          final deltaPx = d.delta.dx;
          final deltaDuration = Duration(
            milliseconds: (deltaPx / _pixelsPerSecond * 1000).round(),
          );

          setState(() {
            if (isLeft) {
              final newStart = _localDragTrimStart! + deltaDuration;
              final maxStart = _localDragTrimEnd! - _minTrimDuration;
              _localDragTrimStart = newStart < Duration.zero
                  ? Duration.zero
                  : (newStart > maxStart ? maxStart : newStart);

              final seekTarget =
                  activeStart + (_localDragTrimStart! - seg.trimStart);
              widget.onSeek(seekTarget);
            } else {
              final newEnd = _localDragTrimEnd! + deltaDuration;
              final minEnd = _localDragTrimStart! + _minTrimDuration;
              var clampedEnd = newEnd < minEnd ? minEnd : newEnd;
              if (seg.originalDuration > Duration.zero &&
                  clampedEnd > seg.originalDuration) {
                clampedEnd = seg.originalDuration;
              }
              _localDragTrimEnd = clampedEnd;

              final seekTarget =
                  activeStart + (_localDragTrimEnd! - seg.trimStart);
              widget.onSeek(seekTarget);
            }
          });
        },
        child: Container(
          color: Colors.transparent, // Expand hit test area implicitly
          padding: EdgeInsets.symmetric(
            horizontal: 16,
          ), // add invisible padding
          child: Container(
            width: _handleWidth,
            height: _trackHeight + 8,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 1.5, height: 14, color: Colors.grey.shade400),
                const SizedBox(width: 2),
                Container(width: 1.5, height: 14, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Darken the inactive left area (trimmed out)
        if (leftPx > 0)
          Positioned(
            left: 0,
            top: 0,
            child: IgnorePointer(
              child: Container(
                width: leftPx.clamp(0.0, totalStripWidth),
                height: _trackHeight,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
        // Darken the inactive right area (trimmed out)
        if (rightPx < totalStripWidth)
          Positioned(
            left: rightPx,
            top: 0,
            child: IgnorePointer(
              child: Container(
                width: (totalStripWidth - rightPx).clamp(0.0, totalStripWidth),
                height: _trackHeight,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
        // Left handle (Shifted left to account for added padding)
        Positioned(
          left: leftPx - 16,
          top: -4,
          child: buildHandle(isLeft: true),
        ),
        // Right handle (Shifted left to account for handle width AND new 16px padding on both sides)
        Positioned(
          left: rightPx - _handleWidth - 16,
          top: -4,
          child: buildHandle(isLeft: false),
        ),
        // Top border between handles
        Positioned(
          left: leftPx,
          top: -4,
          child: IgnorePointer(
            child: Container(
              width: (rightPx - leftPx).clamp(0.0, totalStripWidth),
              height: 4,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
        // Bottom border between handles
        Positioned(
          left: leftPx,
          bottom: -4,
          child: IgnorePointer(
            child: Container(
              width: (rightPx - leftPx).clamp(0.0, totalStripWidth),
              height: 4,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Helper widgets ──────────────────────────────────────────────────

/// Small mute/unmute icon button for use on track rows.
class _MuteIcon extends StatelessWidget {
  final bool muted;
  final VoidCallback onTap;

  const _MuteIcon({required this.muted, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Icon(
          muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          size: 22,
          color: muted ? Colors.white38 : Colors.white70,
        ),
      ),
    );
  }
}

class _AddTrackButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool fullWidth;

  const _AddTrackButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 44,
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.symmetric(horizontal: fullWidth ? 16 : 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.white60, size: fullWidth ? 24 : 22),
            SizedBox(width: fullWidth ? 12 : 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: fullWidth ? 14 : 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
