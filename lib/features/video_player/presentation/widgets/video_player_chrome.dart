import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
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
    final bottomSafeInset = includeBottomSafeAreaPadding
        ? MediaQuery.of(context).padding.bottom
        : 0.0;
    const scrubberMaxHeight = 6.0;
    const chromeGapAboveScrubber = 12.0;
    const jobCtaHeightAllowance = 64.0;
    final scrubberTopOffset = bottomSafeInset + scrubberMaxHeight;
    final hasJobCta = showOverlay && video.isJob;
    final hasJobTarget =
        video.jobSummary != null && video.jobSummary!.jobId.isNotEmpty;
    final hasBid = hasJobTarget && video.jobSummary!.hasBid;
    final canBid = hasJobTarget && video.jobSummary!.canBid;
    final overlayBottomOffset =
        scrubberTopOffset +
        chromeGapAboveScrubber +
        (hasJobCta ? jobCtaHeightAllowance : 0.0);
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
        if (hasJobCta)
          Positioned(
            left: 16,
            right: 16,
            bottom: scrubberTopOffset + 8,
            child: FilledButton(
              onPressed: !hasJobTarget
                  ? null
                  : hasBid
                  ? () => context.push(AppRoutes.bidHistory)
                  : canBid
                  ? () => showPlaceBidBottomSheet(
                      context,
                      ref,
                      video.jobSummary!.jobId,
                    )
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: (hasBid || canBid)
                    ? Colors.deepOrange
                    : Colors.white.withValues(alpha: 0.24),
                disabledBackgroundColor: Colors.white.withValues(alpha: 0.24),
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white70,
                minimumSize: const Size.fromHeight(48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                !hasJobTarget
                    ? 'BID (Unavailable)'
                    : hasBid
                    ? 'VIEW BID'
                    : canBid
                    ? 'BID'
                    : 'BID (Unavailable)',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  letterSpacing: 0.4,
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
