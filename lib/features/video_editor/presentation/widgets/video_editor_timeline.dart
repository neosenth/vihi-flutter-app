import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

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
  static const int _thumbCount = 10;
  static const double _trackHeight = 44.0;
  static const double _secondaryTrackHeight = 32.0;
  static const double _muteIconWidth = 28.0;
  static const double _scrubberHandleSize = 24.0;
  static const Duration _minTrimDuration = Duration(milliseconds: 500);
  static const double _pixelsPerSecond = 80.0;

  /// Max height for the vertically scrollable secondary-rows area.
  static const double _maxSecondaryRowsHeight = 4 * (_secondaryTrackHeight + 4);

  /// Debounce delay so we don't regenerate on every frame while user drags trim.
  static const Duration _debounceDuration = Duration(milliseconds: 400);

  /// Max concurrent thumbnail requests to avoid overloading MediaMetadataRetriever.
  static const int _concurrency = 3;

  /// Fixed-length list; null = not yet loaded. Filled at start of generation so strip shows placeholders.
  List<String?> _thumbPaths = List.filled(_thumbCount, null);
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
    final currentMs =
        widget.currentPositionNotifier.value.inMilliseconds.clamp(0, totalMs);
    final totalStripWidth = _totalStripWidth;
    final targetOffset = (currentMs / totalMs) * totalStripWidth;
    final clamped =
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent);
    _isProgrammaticScroll = true;
    if (widget.isPlaying) {
      _scrollController.animateTo(
        clamped,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(clamped);
    }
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
    final hasUsableSegments = _hasSegments &&
        widget.composition.segments.any(
          (s) => s.videoPath.isNotEmpty && File(s.videoPath).existsSync(),
        );

    if (!hasUsableSegments) {
      if (mounted)
        setState(() {
          _thumbPaths = List.filled(_thumbCount, null);
          _thumbLoading = false;
        });
      return;
    }
    if (!mounted) return;
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) {
      if (mounted)
        setState(() {
          _thumbPaths = List.filled(_thumbCount, null);
          _thumbLoading = false;
        });
      return;
    }
    final id = ++_generationId;
    setState(() {
      _thumbPaths = List.filled(_thumbCount, null);
      _thumbLoading = true;
    });
    try {
      final dir = await getTemporaryDirectory();
      final outDir = '${dir.path}/video_editor_thumbs';
      await Directory(outDir).create(recursive: true);

      int nextIndex = 0;
      int active = 0;
      void runNext() {
        while (active < _concurrency && nextIndex < _thumbCount) {
          if (id != _generationId || !mounted) return;
          final index = nextIndex++;
          final timeMs =
              (totalMs * (index + 0.5) / _thumbCount).round().clamp(0, totalMs);
          final absolute = Duration(milliseconds: timeMs);
          final mapped = widget.composition.mapAbsoluteToSegmentTime(absolute);
          final videoPath = mapped?.segment.videoPath;
          final localTimeMs =
              mapped != null ? mapped.localTime.inMilliseconds : timeMs;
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
          VideoThumbnail.thumbnailFile(
            video: videoPath,
            thumbnailPath: outDir,
            imageFormat: ImageFormat.JPEG,
            maxWidth: 160,
            maxHeight: 90,
            timeMs: localTimeMs,
            quality: 70,
          ).then((String? resultPath) {
            if (id != _generationId || !mounted) {
              active--;
              runNext();
              return;
            }
            setState(() {
              if (index < _thumbPaths.length) _thumbPaths[index] = resultPath;
            });
            active--;
            runNext();
          }).catchError((Object _) {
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
            nextIndex >= _thumbCount &&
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
    final thumbWidth = totalStripWidth / _thumbCount;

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
              final mainHeight = _trackHeight + 16;
              // Secondary rows (clipped to max)
              final secondaryHeight = _secondaryClampedHeight;
              // Add buttons
              final addHeight = addRowsHeight > 0 ? 8 + addRowsHeight : 0.0;
              final contentHeight =
                  mainHeight + secondaryHeight + addHeight;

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
                        physics: const BouncingScrollPhysics(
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
                                    // ── Timestamp row ──
                                    SizedBox(
                                      height: 16,
                                      child: Row(
                                        children: List.generate(
                                          _thumbCount,
                                          (i) {
                                            final segMs = totalMs *
                                                (i + 0.5) /
                                                _thumbCount;
                                            return SizedBox(
                                              width: thumbWidth,
                                              child: Text(
                                                '${(segMs / 1000).round()}s',
                                                style: const TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    // ── Main video track row ──
                                    _buildMainTrackRow(
                                        totalStripWidth, thumbWidth),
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
                    // ── Center playhead ──
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 2,
                            height: contentHeight,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(1),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      Colors.black.withValues(alpha: 0.5),
                                  blurRadius: 2,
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
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ── Main video track row (with mute icon) ──────────────────────────

  Widget _buildMainTrackRow(double totalStripWidth, double thumbWidth) {
    return SizedBox(
      height: _trackHeight,
      child: Row(
        children: [
          // Mute icon for original audio
          _MuteIcon(
            muted: widget.composition.muteOriginal,
            onTap: () =>
                widget.onMuteOriginal(!widget.composition.muteOriginal),
          ),
          // Thumbnail strip
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTapUp: (details) {
                final dx = details.localPosition.dx;
                final stripWidth = totalStripWidth - _muteIconWidth;
                final fraction = (dx / stripWidth).clamp(0.0, 1.0);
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
      children.add(
        _buildAudioTrackBar(track, totalStripWidth, totalMs),
      );
    }

    // Overlay layer rows (text, sticker, drawing)
    for (final layer in layers) {
      children.add(
        _buildOverlayTrackBar(layer, totalStripWidth, totalMs),
      );
    }

    // If they fit without scrolling, just show them
    if (_secondaryActualHeight <= _maxSecondaryRowsHeight) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      );
    }

    // Vertical scroll for overflow
    return SizedBox(
      height: _maxSecondaryRowsHeight,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }

  // ── Audio track bar ───────────────────────────────────────────────

  Widget _buildAudioTrackBar(
      AudioTrack track, double totalStripWidth, int totalMs) {
    final startFrac = totalMs > 0 ? track.startTime.inMilliseconds / totalMs : 0.0;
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
        child: Row(
          children: [
            _MuteIcon(
              muted: track.muted,
              onTap: () =>
                  widget.onAudioTrackMuteToggle?.call(track.id, !track.muted),
              size: 20,
            ),
            Expanded(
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Overlay track bar ─────────────────────────────────────────────

  Widget _buildOverlayTrackBar(
      OverlayLayer layer, double totalStripWidth, int totalMs) {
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

  String? _firstAvailableThumbPath() {
    for (final p in _thumbPaths) {
      if (p != null && File(p).existsSync()) return p;
    }
    return null;
  }

  Widget _buildThumbStripScrollable(double totalStripWidth, double thumbWidth) {
    final hasVideo = _hasSegments &&
        widget.composition.segments.any(
          (s) => s.videoPath.isNotEmpty && File(s.videoPath).existsSync(),
        );
    if (!hasVideo) {
      return Container(
        width: totalStripWidth,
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

    const double thumbAspect = 160 / 90;
    final double fittedWidth = _trackHeight * thumbAspect;
    final int repeatCount = (thumbWidth / fittedWidth).ceil().clamp(1, 20);

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Row(
        children: List.generate(_thumbCount, (i) {
          final p = _thumbPaths[i];
          final path = (p != null && File(p).existsSync())
              ? p
              : _firstAvailableThumbPath();
          return SizedBox(
            width: thumbWidth,
            height: _trackHeight,
            child: path != null
                ? ClipRect(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        repeatCount,
                        (_) => SizedBox(
                          width: fittedWidth,
                          height: _trackHeight,
                          child: Image.file(
                            File(path),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  )
                : Container(
                    color: Colors.black26,
                    child: _thumbLoading
                        ? Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white54,
                              ),
                            ),
                          )
                        : null,
                  ),
          );
        }),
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
    return Positioned(
      left: leftPx,
      top: 0,
      child: IgnorePointer(
        child: Container(
          width: width,
          height: _trackHeight,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.yellow, width: 3),
            borderRadius: BorderRadius.circular(4),
            color: Colors.yellow.withValues(alpha: 0.12),
          ),
        ),
      ),
    );
  }

  Widget _buildTrimHandlesOverlay(double totalStripWidth, double thumbWidth) {
    final totalMs = _totalDuration.inMilliseconds;
    if (totalMs <= 0) return const SizedBox.shrink();
    final segmentId = _effectiveSelectedSegmentId;
    final segmentRange = _hasSegments ? _segmentAbsoluteRange(segmentId) : null;
    final hasSegmentTrim = _hasSegments &&
        segmentId != null &&
        segmentRange != null &&
        widget.onSegmentTrimChange != null;
    if (!hasSegmentTrim) return const SizedBox.shrink();
    final activeStart = segmentRange.start;
    final activeEnd = segmentRange.end;
    final leftFrac = _durationToFraction(activeStart);
    final rightFrac = _durationToFraction(activeEnd);
    final leftPx = (leftFrac * totalStripWidth)
        .clamp(0.0, totalStripWidth - _scrubberHandleSize);
    final rightPx = (rightFrac * totalStripWidth)
        .clamp(_scrubberHandleSize, totalStripWidth);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: leftPx - _scrubberHandleSize / 2,
          bottom: -_scrubberHandleSize / 2,
          child: GestureDetector(
            onHorizontalDragUpdate: (d) {
              final box = context.findRenderObject() as RenderBox?;
              if (box == null) return;
              final local = box.globalToLocal(d.globalPosition);
              final f = (local.dx / totalStripWidth).clamp(0.0, 1.0);
              final newStart = _fractionToDuration(f);
              final maxStart = activeEnd - _minTrimDuration;
              final clamped = newStart > maxStart ? maxStart : newStart;
              if (clamped < Duration.zero) return;
              final localStart = clamped - segmentRange.start;
              final localEnd = activeEnd - segmentRange.start;
              widget.onSegmentTrimChange!(segmentId, localStart, localEnd);
            },
            child: Container(
              width: _scrubberHandleSize,
              height: _scrubberHandleSize,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black45,
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: rightPx - _scrubberHandleSize / 2,
          bottom: -_scrubberHandleSize / 2,
          child: GestureDetector(
            onHorizontalDragUpdate: (d) {
              final box = context.findRenderObject() as RenderBox?;
              if (box == null) return;
              final local = box.globalToLocal(d.globalPosition);
              final f = (local.dx / totalStripWidth).clamp(0.0, 1.0);
              final newEnd = _fractionToDuration(f);
              final minEnd = activeStart + _minTrimDuration;
              final clamped = newEnd < minEnd ? minEnd : newEnd;
              if (clamped > _totalDuration) return;
              final localStart = activeStart - segmentRange.start;
              final localEnd = clamped - segmentRange.start;
              widget.onSegmentTrimChange!(segmentId, localStart, localEnd);
            },
            child: Container(
              width: _scrubberHandleSize,
              height: _scrubberHandleSize,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black45,
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Helper widgets ──────────────────────────────────────────────────

/// Small mute/unmute icon button for use on the left of track rows.
class _MuteIcon extends StatelessWidget {
  final bool muted;
  final VoidCallback onTap;
  final double size;

  const _MuteIcon({
    required this.muted,
    required this.onTap,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Icon(
          muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          size: size,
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
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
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
