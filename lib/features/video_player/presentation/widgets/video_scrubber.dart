import 'package:flutter/material.dart';

import '../../../feed/domain/feed_content.dart';
import '../controllers/video_player_pool.dart';

bool shouldUseScrubberProgress({
  required List<FeedContent> videos,
  required int currentIndex,
  required String? activeOwnerId,
  required String poolOwnerId,
  required FeedContent video,
}) {
  if (activeOwnerId != poolOwnerId) return false;
  if (currentIndex < 0 || currentIndex >= videos.length) return false;
  return videos[currentIndex].id == video.id;
}

/// TikTok-style bottom progress line. Synced with playback and scrubable (drag to seek).
/// VTT/sprite preview has been intentionally removed.
class VideoScrubber extends StatefulWidget {
  const VideoScrubber({
    super.key,
    required this.pool,
    required this.poolOwnerId,
    required this.video,
    this.includeBottomSafeAreaPadding = true,
    this.onSeekCommitted,
  });

  final VideoPlayerPool pool;
  final String poolOwnerId;
  final FeedContent video;

  /// When false, no bottom padding is added so the scrubber sticks to a bottom element.
  final bool includeBottomSafeAreaPadding;
  final void Function(Duration from, Duration to)? onSeekCommitted;

  @override
  State<VideoScrubber> createState() => _VideoScrubberState();
}

class _VideoScrubberState extends State<VideoScrubber> {
  bool _isScrubbing = false;
  Duration? _scrubPosition;
  Duration? _dragStartPosition;
  static const double _barHeightNormal = 3;
  static const double _barHeightScrubbing = 6;
  static const double _redDotRadius = 5;

  @override
  void didUpdateWidget(covariant VideoScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.id != widget.video.id) {
      _isScrubbing = false;
      _scrubPosition = null;
    }
  }

  void _onDragStart(DragStartDetails details, double barWidth) {
    if (barWidth <= 0) return;
    final dur = widget.pool.currentDuration.value;
    if (dur.inMilliseconds <= 0) return;
    final progress = (details.localPosition.dx / barWidth).clamp(0.0, 1.0);
    setState(() {
      _isScrubbing = true;
      _dragStartPosition = Duration(
        milliseconds: (progress * dur.inMilliseconds).round(),
      );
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
    final fromPosition = _dragStartPosition;
    setState(() {
      _isScrubbing = false;
      _scrubPosition = null;
      _dragStartPosition = null;
    });
    if (position != null) {
      widget.pool.seekTo(position, ownerId: widget.poolOwnerId);
      if (fromPosition != null) {
        widget.onSeekCommitted?.call(fromPosition, position);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final position = widget.pool.currentPosition;
    final duration = widget.pool.currentDuration;

    return ListenableBuilder(
      listenable: Listenable.merge([widget.pool, position, duration]),
      builder: (context, _) {
        final videos = widget.pool.videos;
        final currentIndex = widget.pool.currentIndex;
        final isActiveVideo = shouldUseScrubberProgress(
          videos: videos,
          currentIndex: currentIndex,
          activeOwnerId: widget.pool.activeOwnerId,
          poolOwnerId: widget.poolOwnerId,
          video: widget.video,
        );
        final pos = isActiveVideo ? position.value : Duration.zero;
        final dur = isActiveVideo ? duration.value : Duration.zero;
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
              final showInactiveTrack = !isActiveVideo || totalMs <= 0;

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
                      child: showInactiveTrack
                          ? Container(color: Colors.white24)
                          : Row(
                              children: [
                                Expanded(
                                  flex: (progress * 1000).round().clamp(
                                    1,
                                    1000,
                                  ),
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
                    if (!showInactiveTrack && _isScrubbing && barWidth > 0)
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
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
