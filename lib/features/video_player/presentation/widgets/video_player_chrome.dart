import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../feed/domain/feed_video.dart';
import '../../../job/presentation/widgets/place_bid_bottom_sheet.dart';
import '../controllers/video_player_pool.dart';
import 'video_actions_column.dart';
import 'video_player_default_overlay.dart';
import 'video_scrubber.dart';

/// Shared player chrome for platform videos (feed/profile/shared).
/// Includes right actions, bottom-left creator/caption overlay, optional job CTA,
/// and scrubber placement.
class VideoPlayerChrome extends ConsumerWidget {
  const VideoPlayerChrome({
    super.key,
    required this.video,
    required this.pool,
    required this.showOverlay,
    required this.showScrubber,
    required this.includeBottomSafeAreaPadding,
    this.bottomLeadingOverlay,
    this.bottomLeadingOverlayBuilder,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onSave,
  });

  final FeedVideo video;
  final VideoPlayerPool pool;
  final bool showOverlay;
  final bool showScrubber;
  final bool includeBottomSafeAreaPadding;
  final Widget? bottomLeadingOverlay;
  final Widget Function(FeedVideo currentVideo)? bottomLeadingOverlayBuilder;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overlayBottomOffset = includeBottomSafeAreaPadding ? 120.0 : 8.0;
    final overlayChild =
        bottomLeadingOverlay ??
        (bottomLeadingOverlayBuilder != null
            ? bottomLeadingOverlayBuilder!(video)
            : VideoPlayerDefaultOverlay(video: video));

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          right: 16,
          bottom: overlayBottomOffset,
          child: VideoActionsColumn(
            video: video,
            onLike: onLike,
            onComment: onComment,
            onShare: onShare,
            onSave: onSave,
          ),
        ),
        if (showOverlay)
          Positioned(
            left: 16,
            right: 80,
            bottom: overlayBottomOffset,
            child: overlayChild,
          ),
        if (showOverlay && video.isJob && video.jobSummary?.jobId != null)
          Positioned(
            left: 24,
            right: 24,
            bottom: 72,
            child: Center(
              child: FilledButton(
                onPressed: () => showPlaceBidBottomSheet(
                  context,
                  ref,
                  video.jobSummary!.jobId,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text(
                  'BID',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        if (showScrubber)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoScrubber(
              pool: pool,
              video: video,
              includeBottomSafeAreaPadding: includeBottomSafeAreaPadding,
            ),
          ),
      ],
    );
  }
}
