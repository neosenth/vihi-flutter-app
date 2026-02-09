import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../domain/feed_video.dart';
import '../controllers/feed_player_pool.dart';
import '../vtt/vtt_thumbnail_index.dart';

/// Bottom scrubber bar with optional VTT thumbnail preview while scrubbing.
class VideoScrubber extends StatefulWidget {
  const VideoScrubber({
    super.key,
    required this.pool,
    required this.video,
  });

  final FeedPlayerPool pool;
  final FeedVideo video;

  @override
  State<VideoScrubber> createState() => _VideoScrubberState();
}

class _VideoScrubberState extends State<VideoScrubber> {
  bool _isDragging = false;
  double _dragValue = 0;
  VttThumbnailIndex? _vttIndex;

  @override
  void initState() {
    super.initState();
    if (widget.video.hasVttPreview && widget.video.vttUrl != null) {
      _vttIndex = VttThumbnailIndex();
      _vttIndex!.load(widget.video.vttUrl!).then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void didUpdateWidget(VideoScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.vttUrl != widget.video.vttUrl &&
        widget.video.hasVttPreview &&
        widget.video.vttUrl != null) {
      _vttIndex = VttThumbnailIndex();
      _vttIndex!.load(widget.video.vttUrl!).then((_) {
        if (mounted) setState(() {});
      });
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
        final currentMs = _isDragging
            ? (_dragValue * (totalMs > 0 ? totalMs : 1)).round()
            : pos.inMilliseconds;
        final progress = totalMs > 0 ? (currentMs / totalMs).clamp(0.0, 1.0) : 0.0;

        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isDragging &&
                  _vttIndex != null &&
                  _vttIndex!.isLoaded &&
                  widget.video.hasVttPreview) ...[
                _buildPreviewThumbnail(Duration(milliseconds: currentMs)),
                const SizedBox(height: 8),
              ],
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                  activeTrackColor: Colors.white,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: Colors.white,
                ),
                child: Slider(
                  value: progress.clamp(0.0, 1.0),
                  onChanged: (v) {
                    setState(() {
                      _isDragging = true;
                      _dragValue = v;
                    });
                  },
                  onChangeEnd: (v) {
                    final d = Duration(
                      milliseconds: (v * (totalMs > 0 ? totalMs : 1)).round(),
                    );
                    widget.pool.seekTo(d);
                    setState(() => _isDragging = false);
                  },
                  onChangeStart: (_) {
                    setState(() => _isDragging = true);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreviewThumbnail(Duration position) {
    final cue = _vttIndex?.getCueForPosition(position);
    if (cue == null) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: cue.hasSprite
          ? SizedBox(
              width: 120,
              height: 68,
              child: Image.network(
                cue.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            )
          : CachedNetworkImage(
              imageUrl: cue.imageUrl,
              width: 120,
              height: 68,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                width: 120,
                height: 68,
                color: Colors.grey[800],
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              errorWidget: (_, __, ___) => const SizedBox.shrink(),
            ),
    );
  }
}
