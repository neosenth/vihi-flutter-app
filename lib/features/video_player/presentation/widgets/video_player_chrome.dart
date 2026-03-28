import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../gig/presentation/widgets/place_quote_bottom_sheet.dart';
import '../controllers/video_player_pool.dart';
import 'video_actions_column.dart';
import 'video_player_default_overlay.dart';
import 'video_scrubber.dart';

/// Shared player chrome for platform videos (feed/profile/shared).
/// Includes right actions, bottom-left creator/caption overlay, optional gig CTA,
/// and scrubber placement.
class VideoPlayerChrome extends ConsumerWidget {
  const VideoPlayerChrome({
    super.key,
    required this.video,
    required this.pool,
    required this.poolOwnerId,
    required this.showOverlay,
    required this.showScrubber,
    required this.includeBottomSafeAreaPadding,
    this.bottomLeadingOverlay,
    this.bottomLeadingOverlayBuilder,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onSave,
    this.onMore,
  });

  final FeedContent video;
  final VideoPlayerPool pool;
  final String poolOwnerId;
  final bool showOverlay;
  final bool showScrubber;
  final bool includeBottomSafeAreaPadding;
  final Widget? bottomLeadingOverlay;
  final Widget Function(FeedContent currentVideo)? bottomLeadingOverlayBuilder;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onSave;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bottomSafeInset = includeBottomSafeAreaPadding
        ? MediaQuery.of(context).padding.bottom
        : 0.0;
    const scrubberMaxHeight = 6.0;
    const chromeGapAboveScrubber = 16.0; // Replaced AppSpacing.md
    const gigCtaHeightAllowance = 20.0;
    final scrubberTopOffset = bottomSafeInset + scrubberMaxHeight;
    final hasGigCta = showOverlay && video.isGigPost;
    final hasGigTarget =
        video.gigSummary != null && video.gigSummary!.gigId.isNotEmpty;
    final hasQuote = hasGigTarget && video.gigSummary!.hasQuote;
    final canQuote = hasGigTarget && video.gigSummary!.canQuote;
    final overlayBottomOffset =
        scrubberTopOffset +
        chromeGapAboveScrubber +
        (hasGigCta
            ? (40.0 +
                  16.0 +
                  gigCtaHeightAllowance) // Replaced AppSpacing.buttonHeight, AppSpacing.lg
            : 0.0);
    final overlayChild =
        bottomLeadingOverlay ??
        (bottomLeadingOverlayBuilder != null
            ? bottomLeadingOverlayBuilder!(video)
            : VideoPlayerDefaultOverlay(video: video));

    return Stack(
      fit: StackFit.expand,
      children: [
        // Bottom Protective Gradient (protects caption, creator info, and actions)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 300,
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: overlayBottomOffset + 58,
          child: VideoActionsColumn(
            video: video,
            onLike: onLike,
            onComment: onComment,
            onShare: onShare,
            onSave: onSave,
            onMore: onMore,
          ),
        ),
        if (showOverlay)
          Positioned(
            left: 16,
            right: 80,
            bottom: overlayBottomOffset,
            child: overlayChild,
          ),
        if (hasGigCta)
          Positioned(
            left: 16.0, // Replaced AppSpacing.lg
            right: 16.0, // Replaced AppSpacing.lg
            bottom:
                scrubberTopOffset +
                chromeGapAboveScrubber +
                8.0, // Replaced AppSpacing.sm
            child: SizedBox(
              height: 48.0, // Updated to match spec
              child: FilledButton(
                onPressed: !hasGigTarget
                    ? null
                    : hasQuote
                    ? () => context.push(AppRoutes.quoteHistory)
                    : canQuote
                    ? () => showPlaceQuoteBottomSheet(
                        context,
                        ref,
                        video.gigSummary!.gigId,
                        contentId: video.contentId,
                      )
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: (hasQuote || canQuote)
                      ? Theme.of(context)
                            .primaryColor // Replaced AppColors.primary
                      : Colors.white.withValues(alpha: 0.24),
                  disabledBackgroundColor: Colors.white.withValues(alpha: 0.24),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white70,
                  minimumSize: const Size.fromHeight(
                    40.0,
                  ), // Replaced AppSpacing.buttonHeight
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, // Replaced AppSpacing.lg
                    vertical: 8.0, // Replaced AppSpacing.md
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      100.0,
                    ), // Pill shape from spec
                  ),
                ),
                child: Text(
                  !hasGigTarget
                      ? context.l10n.gigQuoteUnavailable
                      : hasQuote
                      ? context.l10n.gigViewQuote
                      : canQuote
                      ? context.l10n.gigQuoteAction
                      : context.l10n.gigQuoteUnavailable,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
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
              poolOwnerId: poolOwnerId,
              video: video,
              includeBottomSafeAreaPadding: includeBottomSafeAreaPadding,
            ),
          ),
      ],
    );
  }
}
