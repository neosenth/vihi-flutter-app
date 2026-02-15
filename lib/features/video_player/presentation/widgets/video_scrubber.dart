import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../feed/domain/feed_video.dart';
import '../../../feed/presentation/vtt/vtt_thumbnail_index.dart';
import '../controllers/video_player_pool.dart';

/// Scrub preview size: 9:16 (portrait) aspect ratio.
const double _kPreviewWidth = 90;
const double _kPreviewHeight = _kPreviewWidth * 16 / 9; // 160

/// TikTok-style bottom progress line. Synced with playback, scrubable (drag to seek),
/// shows VTT/sprite preview while scrubbing; line thickens and red dot appears when scrubbing.
class VideoScrubber extends StatefulWidget {
  const VideoScrubber({
    super.key,
    required this.pool,
    required this.video,
    this.includeBottomSafeAreaPadding = true,
  });

  final VideoPlayerPool pool;
  final FeedVideo video;

  /// When false, no bottom padding is added so the scrubber sticks to a bottom element (e.g. comment bar).
  final bool includeBottomSafeAreaPadding;

  @override
  State<VideoScrubber> createState() => _VideoScrubberState();
}

class _VideoScrubberState extends State<VideoScrubber> {
  bool _isScrubbing = false;
  Duration? _scrubPosition;
  VttThumbnailIndex? _vttIndex;
  String? _loadedVttVideoId;
  static const double _barHeightNormal = 3;
  static const double _barHeightScrubbing = 6;
  static const double _redDotRadius = 5;
  static const double _previewBottomMargin = 10;

  @override
  void initState() {
    super.initState();
    _loadVttIfNeeded();
  }

  @override
  void didUpdateWidget(VideoScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.id != widget.video.id) {
      _isScrubbing = false;
      _scrubPosition = null;
    }
    _loadVttIfNeeded();
  }

  Future<void> _loadVttIfNeeded() async {
    if (!widget.video.hasVttPreview || widget.video.vttUrl == null) return;
    if (_loadedVttVideoId == widget.video.id && _vttIndex != null) return;
    final index = VttThumbnailIndex(
      baseUrl: widget.video.vttUrl!.contains('/')
          ? widget.video.vttUrl!.substring(
              0,
              widget.video.vttUrl!.lastIndexOf('/') + 1,
            )
          : null,
    );
    final ok = await index.load(widget.video.vttUrl!);
    if (mounted && ok) {
      setState(() {
        _vttIndex = index;
        _loadedVttVideoId = widget.video.id;
      });
    }
  }

  void _onDragStart(DragStartDetails details, double barWidth) {
    if (barWidth <= 0) return;
    final dur = widget.pool.currentDuration.value;
    if (dur.inMilliseconds <= 0) return;
    final progress = (details.localPosition.dx / barWidth).clamp(0.0, 1.0);
    setState(() {
      _isScrubbing = true;
      _scrubPosition = Duration(
        milliseconds: (progress * dur.inMilliseconds).round(),
      );
    });
  }

  void _onDragUpdate(DragUpdateDetails details, double barWidth) {
    if (!_isScrubbing || barWidth <= 0) return;
    final dur = widget.pool.currentDuration.value;
    if (dur.inMilliseconds <= 0) return;
    final pos = context.findRenderObject() as RenderBox?;
    if (pos == null) return;
    final local = pos.globalToLocal(details.globalPosition);
    final progress = (local.dx / barWidth).clamp(0.0, 1.0);
    setState(() {
      _scrubPosition = Duration(
        milliseconds: (progress * dur.inMilliseconds).round(),
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_isScrubbing) return;
    final position = _scrubPosition;
    setState(() {
      _isScrubbing = false;
      _scrubPosition = null;
    });
    if (position != null) {
      widget.pool.seekTo(position);
    }
  }

  @override
  Widget build(BuildContext context) {
    final position = widget.pool.currentPosition;
    final duration = widget.pool.currentDuration;

    return ListenableBuilder(
      listenable: Listenable.merge([position, duration]),
      builder: (context, _) {
        final pos = position.value;
        final dur = duration.value;
        final totalMs = dur.inMilliseconds;
        final effectivePos = _isScrubbing && _scrubPosition != null
            ? _scrubPosition!
            : pos;
        final currentMs = effectivePos.inMilliseconds;
        final progress = totalMs > 0
            ? (currentMs >= totalMs
                  ? 1.0
                  : (currentMs / totalMs).clamp(0.0, 1.0))
            : 0.0;

        final bottomPadding = widget.includeBottomSafeAreaPadding
            ? MediaQuery.of(context).padding.bottom
            : 0.0;

        return Padding(
          padding: EdgeInsets.only(left: 0, right: 0, bottom: bottomPadding),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final barWidth = constraints.maxWidth;
              final barHeight = _isScrubbing
                  ? _barHeightScrubbing
                  : _barHeightNormal;

              return GestureDetector(
                onHorizontalDragStart: (d) => _onDragStart(d, barWidth),
                onHorizontalDragUpdate: (d) => _onDragUpdate(d, barWidth),
                onHorizontalDragEnd: _onDragEnd,
                behavior: HitTestBehavior.opaque,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      height: barHeight,
                      child: Row(
                        children: [
                          Expanded(
                            flex: (progress * 1000).round().clamp(1, 1000),
                            child: Container(color: Colors.white),
                          ),
                          Expanded(
                            flex: ((1.0 - progress) * 1000).round().clamp(
                              1,
                              1000,
                            ),
                            child: Container(color: Colors.white24),
                          ),
                        ],
                      ),
                    ),
                    if (_isScrubbing && barWidth > 0) ...[
                      Positioned(
                        left:
                            (progress * barWidth).clamp(
                              _redDotRadius,
                              barWidth - _redDotRadius,
                            ) -
                            _redDotRadius,
                        top: barHeight / 2 - _redDotRadius,
                        child: Container(
                          width: _redDotRadius * 2,
                          height: _redDotRadius * 2,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black45,
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_vttIndex != null && _scrubPosition != null) ...[
                        _buildPreviewOverlay(progress, barWidth, barHeight),
                      ],
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPreviewOverlay(
    double progress,
    double barWidth,
    double barHeight,
  ) {
    final cue = _vttIndex!.getCueForPosition(_scrubPosition!);
    if (cue == null) return const SizedBox.shrink();

    double left = (progress * barWidth) - (_kPreviewWidth / 2);
    left = left.clamp(0, barWidth - _kPreviewWidth);

    return Positioned(
      left: left,
      bottom: barHeight + _previewBottomMargin,
      width: _kPreviewWidth,
      height: _kPreviewHeight,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: _VttThumbnailImage(cue: cue),
        ),
      ),
    );
  }
}

/// Displays a single VTT cue: full image or sprite region (xywh).
class _VttThumbnailImage extends StatefulWidget {
  const _VttThumbnailImage({required this.cue});

  final VttCue cue;

  @override
  State<_VttThumbnailImage> createState() => _VttThumbnailImageState();
}

class _VttThumbnailImageState extends State<_VttThumbnailImage> {
  ui.Image? _image;
  ImageStream? _imageStream;
  ImageStreamListener? _streamListener;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(_VttThumbnailImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cue.imageUrl != widget.cue.imageUrl ||
        oldWidget.cue.x != widget.cue.x ||
        oldWidget.cue.y != widget.cue.y ||
        oldWidget.cue.w != widget.cue.w ||
        oldWidget.cue.h != widget.cue.h) {
      _removeListener();
      _image = null;
      _loadImage();
    }
  }

  void _removeListener() {
    if (_imageStream != null && _streamListener != null) {
      _imageStream!.removeListener(_streamListener!);
      _imageStream = null;
      _streamListener = null;
    }
  }

  void _loadImage() {
    final provider = NetworkImage(widget.cue.imageUrl);
    final stream = provider.resolve(const ImageConfiguration());
    final listener = ImageStreamListener((ImageInfo info, bool _) {
      if (mounted) {
        setState(() => _image = info.image);
      }
    });
    stream.addListener(listener);
    _imageStream = stream;
    _streamListener = listener;
  }

  @override
  void dispose() {
    _removeListener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_image == null) {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white54,
            ),
          ),
        ),
      );
    }

    if (widget.cue.hasSprite) {
      return SizedBox(
        width: _kPreviewWidth,
        height: _kPreviewHeight,
        child: CustomPaint(
          painter: _SpritePainter(image: _image!, cue: widget.cue),
        ),
      );
    }

    return Image.network(
      widget.cue.imageUrl,
      fit: BoxFit.cover,
      width: _kPreviewWidth,
      height: _kPreviewHeight,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.black87,
        child: const Center(
          child: Icon(Icons.broken_image, color: Colors.white54),
        ),
      ),
    );
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter({required this.image, required this.cue});

  final ui.Image image;
  final VttCue cue;

  @override
  void paint(Canvas canvas, Size size) {
    if (cue.w <= 0 || cue.h <= 0) return;
    final srcRect = Rect.fromLTWH(
      cue.x.toDouble(),
      cue.y.toDouble(),
      cue.w.toDouble(),
      cue.h.toDouble(),
    );
    final dstRect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawImageRect(image, srcRect, dstRect, Paint());
  }

  @override
  bool shouldRepaint(_SpritePainter old) =>
      old.image != image ||
      old.cue.x != cue.x ||
      old.cue.y != cue.y ||
      old.cue.w != cue.w ||
      old.cue.h != cue.h;
}
