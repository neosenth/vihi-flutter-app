import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/video_export_native.dart';
import '../../domain/audio_track.dart';
import '../../domain/overlay_layer.dart';
import '../../domain/video_editor_composition.dart';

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
    required this.onMuteOriginal,
    required this.onMuteMusic,
    required this.onMuteVoiceover,
    this.onAudioTrackMuteToggle,
    this.onOverlayTrackTap,
    this.isPlaying = false,
    this.onUserScrollStart,
  });

  @override
  State<VideoEditorTimeline> createState() => _VideoEditorTimelineState();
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

  /// Max concurrent thumbnail requests to avoid overloading MediaMetadataRetriever.
  static const int _concurrency = 3;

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

  /// True when the user has tapped the video track to show the yellow overlay and edit bar.
  bool _isVideoTrackSelected = false;

  /// True when user is dragging a trim handle; disables scroll physics.
  bool _isDraggingTrimHandle = false;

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
    setState(() {
      _thumbPaths = List.filled(count, null);
      _thumbLoading = true;
    });
    try {
      final dir = await getTemporaryDirectory();
      final outDir = '${dir.path}/video_editor_thumbs';
      await Directory(outDir).create(recursive: true);

      int nextIndex = 0;
      int active = 0;
      void runNext() {
        while (active < _concurrency && nextIndex < count) {
          if (id != _generationId || !mounted) return;
          final index = nextIndex++;
          final timeMs = (index * _thumbIntervalMs + _thumbIntervalMs ~/ 2)
              .clamp(0, totalMs);
          final absolute = Duration(milliseconds: timeMs);
          final mapped = widget.composition.mapAbsoluteToSegmentTime(absolute);
          final videoPath = mapped?.segment.videoPath;
          final localTimeMs = mapped != null
              ? mapped.localTime.inMilliseconds
              : timeMs;
          if (videoPath == null ||
              videoPath.isEmpty ||
              !File(videoPath).existsSync()) {
            active++;
            Future<void>.microtask(() {
              if (id != _generationId || !mounted) {
                active--;
                runNext();
                return;
              }
              setState(() {
                if (index < _thumbPaths.length) _thumbPaths[index] = null;
              });
              active--;
              runNext();
            });
            continue;
          }
          active++;
          // Build a unique file path so thumbnails from the same video
          // at different timestamps don't overwrite each other.
          final videoHash = videoPath.hashCode.toUnsigned(32).toRadixString(16);
          final thumbFile = '$outDir/thumb_${videoHash}_${localTimeMs}ms.jpg';

          // Skip generation if cached from a previous run
          if (File(thumbFile).existsSync()) {
            if (id != _generationId || !mounted) {
              active--;
              runNext();
              return;
            }
            setState(() {
              if (index < _thumbPaths.length) {
                _thumbPaths[index] = thumbFile;
              }
            });
            active--;
            runNext();
            continue;
          }

          VideoExportNative.extractThumbnail(
                // Consolidated into video export native class
                videoPath: videoPath,
                outputPath: thumbFile,
                timeMs: localTimeMs,
                quality: 70,
                maxHeight: 128,
                maxWidth: 0,
              )
              .then((String? resultPath) {
                if (id != _generationId || !mounted) {
                  active--;
                  runNext();
                  return;
                }
                setState(() {
                  if (index < _thumbPaths.length) {
                    _thumbPaths[index] = resultPath;
                  }
                });
                active--;
                runNext();
              })
              .catchError((Object _) {
                if (id != _generationId || !mounted) {
                  active--;
                  runNext();
                  return;
                }
                setState(() {
                  if (index < _thumbPaths.length) _thumbPaths[index] = null;
                });
                active--;
                runNext();
              });
        }
        if (active == 0 &&
            nextIndex >= count &&
            mounted &&
            id == _generationId) {
          setState(() => _thumbLoading = false);
        }
      }

      runNext();
    } catch (_) {
      if (id != _generationId || !mounted) return;
      setState(() {
        _thumbPaths = List.filled(_thumbCount, null);
        _thumbLoading = false;
      });
    }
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
              final contentWidth =
                  halfViewport + totalStripWidth + halfViewport;
              const addSectionHeight = 44.0;
              const addSpacing = 6.0;
              final hasAddAudio = widget.onAddAudio != null;
              final hasAddText = widget.onAddText != null;
              final addRowsHeight = (hasAddAudio
                  ? addSectionHeight +
                        (hasAddText ? addSpacing + addSectionHeight : 0)
                  : (hasAddText ? addSectionHeight : 0));

              // Main track + timestamp
              final mainHeight =
                  _trackHeight + 16 + 4; // +4 for ruler bottom padding
              // Secondary rows (clipped to max)
              final secondaryHeight = _secondaryClampedHeight;
              // Add buttons
              final addHeight = addRowsHeight > 0 ? 8 + addRowsHeight : 0.0;
              final contentHeight = mainHeight + secondaryHeight + addHeight;

              return SizedBox(
                height: contentHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is ScrollStartNotification &&
                            notification.dragDetails != null) {
                          _isUserDraggingTimeline = true;
                          widget.onUserScrollStart?.call();
                        } else if (notification is ScrollEndNotification) {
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
                                      const SizedBox(height: 8),
                                      if (hasAddAudio)
                                        _AddTrackButton(
                                          icon: Icons.music_note,
                                          label: 'Add audio',
                                          onTap: widget.onAddAudio!,
                                          fullWidth: true,
                                        ),
                                      if (hasAddAudio && hasAddText)
                                        const SizedBox(height: addSpacing),
                                      if (hasAddText)
                                        _AddTrackButton(
                                          icon: Icons.text_fields,
                                          label: 'Add text',
                                          onTap: widget.onAddText!,
                                          fullWidth: true,
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                              SizedBox(width: halfViewport),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // ── Center playhead with triangle ──
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Center(
                          child: SizedBox(
                            width: 12,
                            height: contentHeight,
                            child: Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                // Small triangle at top
                                Positioned(
                                  top: 0,
                                  child: CustomPaint(
                                    size: const Size(10, 6),
                                    painter: _PlayheadTrianglePainter(),
                                  ),
                                ),
                                // Line below triangle
                                Positioned(
                                  top: 5,
                                  bottom: 0,
                                  child: Container(
                                    width: 2,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(1),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.5,
                                          ),
                                          blurRadius: 2,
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
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap on a track to trim. Pinch to zoom.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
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
                }
              }
              setState(() => _isVideoTrackSelected = true);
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
          // Mute icon pinned to the right edge
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.black.withValues(alpha: 0.0),
                  ],
                  stops: const [0.3, 1.0],
                ),
              ),
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 12, right: 2),
              child: _MuteIcon(
                muted: widget.composition.muteOriginal,
                onTap: () =>
                    widget.onMuteOriginal(!widget.composition.muteOriginal),
              ),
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
        child: const Center(
          child: Text(
            'No video',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ),
      );
    }

    final count = _thumbCount;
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
                      cacheWidth: (thumbWidth * 2).toInt(),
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
    if (!_isVideoTrackSelected) return const SizedBox.shrink();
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
    if (!_isVideoTrackSelected) return const SizedBox.shrink();
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) return const SizedBox.shrink();
    final segmentId = _effectiveSelectedSegmentId;
    final segmentRange = _hasSegments ? _segmentAbsoluteRange(segmentId) : null;
    if (segmentId == null || segmentRange == null) {
      return const SizedBox.shrink();
    }
    if (widget.onSegmentTrimChange == null) return const SizedBox.shrink();

    final activeStart = segmentRange.start;
    final activeEnd = segmentRange.end;
    final leftFrac = _durationToFraction(activeStart);
    final rightFrac = _durationToFraction(activeEnd);
    final leftPx = (leftFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final rightPx = (rightFrac * totalStripWidth).clamp(0.0, totalStripWidth);

    Widget buildHandle({required bool isLeft}) {
      return Listener(
        onPointerDown: (_) {
          setState(() => _isDraggingTrimHandle = true);
        },
        onPointerUp: (_) {
          setState(() => _isDraggingTrimHandle = false);
        },
        onPointerCancel: (_) {
          setState(() => _isDraggingTrimHandle = false);
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (d) {
            // Look up segment fresh each drag event to avoid stale closures
            final seg = widget.composition.segments
                .where((s) => s.id == segmentId)
                .firstOrNull;
            if (seg == null) return;

            // Convert pixel delta to duration delta
            final deltaPx = d.delta.dx;
            final deltaDuration = Duration(
              milliseconds: (deltaPx / _pixelsPerSecond * 1000).round(),
            );

            if (isLeft) {
              // Move trimStart, keeping trimEnd fixed
              final newTrimStart = seg.trimStart + deltaDuration;
              final maxTrimStart = seg.trimEnd - _minTrimDuration;
              final clamped = newTrimStart < Duration.zero
                  ? Duration.zero
                  : (newTrimStart > maxTrimStart ? maxTrimStart : newTrimStart);
              widget.onSegmentTrimChange!(segmentId, clamped, seg.trimEnd);
            } else {
              // Move trimEnd, keeping trimStart fixed
              final newTrimEnd = seg.trimEnd + deltaDuration;
              final minTrimEnd = seg.trimStart + _minTrimDuration;
              final clamped = newTrimEnd < minTrimEnd ? minTrimEnd : newTrimEnd;
              widget.onSegmentTrimChange!(segmentId, seg.trimStart, clamped);
            }
          },
          child: Container(
            width: _handleWidth,
            height: _trackHeight + 8,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD600),
              borderRadius: BorderRadius.horizontal(
                left: isLeft ? const Radius.circular(6) : Radius.zero,
                right: isLeft ? Radius.zero : const Radius.circular(6),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Left handle
        Positioned(
          left: leftPx - _handleWidth,
          top: -4,
          child: buildHandle(isLeft: true),
        ),
        // Right handle
        Positioned(left: rightPx, top: -4, child: buildHandle(isLeft: false)),
        // Top border between handles
        Positioned(
          left: leftPx,
          top: -4,
          child: IgnorePointer(
            child: Container(
              width: (rightPx - leftPx).clamp(0.0, totalStripWidth),
              height: 3,
              color: const Color(0xFFFFD600),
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
              height: 3,
              color: const Color(0xFFFFD600),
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
    final content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 8),
        Text(
          '+ $label',
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ],
    );
    return Material(
      color: Colors.white12,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: fullWidth
              ? SizedBox(width: double.infinity, child: content)
              : content,
        ),
      ),
    );
  }
}

/// Paints a small downward-pointing triangle for the playhead indicator.
class _PlayheadTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
