import 'package:flutter/material.dart';

import '../../../feed/domain/feed_video.dart';
import '../controllers/video_player_pool.dart';

/// TikTok-style bottom progress line: single thin line, always visible, no thumb.
/// Display-only (no scrubbing).
class VideoScrubber extends StatelessWidget {
  const VideoScrubber({
    super.key,
    required this.pool,
    required this.video,
  });

  final VideoPlayerPool pool;
  final FeedVideo video;

  @override
  Widget build(BuildContext context) {
    final position = pool.currentPosition;
    final duration = pool.currentDuration;

    return ListenableBuilder(
      listenable: Listenable.merge([position, duration]),
      builder: (context, _) {
        final pos = position.value;
        final dur = duration.value;
        final totalMs = dur.inMilliseconds;
        final currentMs = pos.inMilliseconds;
        final progress =
            totalMs > 0 ? (currentMs / totalMs).clamp(0.0, 1.0) : 0.0;

        final filledFlex = (progress * 1000).round().clamp(0, 1000);
        final unfilledFlex = ((1.0 - progress) * 1000).round().clamp(0, 1000);
        final f1 = filledFlex > 0 ? filledFlex : 1;
        final f2 = unfilledFlex > 0 ? unfilledFlex : 1;

        return Padding(
          padding: EdgeInsets.only(
            left: 0,
            right: 0,
            bottom: MediaQuery.of(context).padding.bottom,
          ),
          child: SizedBox(
            height: 3,
            child: Row(
              children: [
                Expanded(
                  flex: f1,
                  child: Container(color: Colors.white),
                ),
                Expanded(
                  flex: f2,
                  child: Container(color: Colors.white24),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
