import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../gig/domain/gig_urgency.dart';
import '../../../gig/presentation/screens/gig_detail_screen.dart';
import '../../../gig/presentation/widgets/gig_urgency_badge.dart';
import '../../../gig/presentation/widgets/place_quote_bottom_sheet.dart';
import '../../../localized_content/presentation/providers/localized_content_display_mode_provider.dart';
import '../../../localized_content/presentation/widgets/localized_translation_edge_tag.dart';
import '../controllers/video_player_pool.dart';
import '../providers/video_captions_provider.dart';
import 'closed_caption_bottom_sheet.dart';
import 'video_actions_column.dart';
import 'video_player_default_overlay.dart';
import 'video_scrubber.dart';

enum GigPlaybackCtaMode { viewDetails, quoteHistory, quote, unavailable }

const List<Shadow> _kCcButtonTextShadows = <Shadow>[
  Shadow(color: Color(0x73000000), offset: Offset.zero, blurRadius: 3),
  Shadow(color: Color(0x40000000), offset: Offset.zero, blurRadius: 8),
];

GigPlaybackCtaMode resolveGigPlaybackCtaMode({
  required FeedContent video,
  required bool hasGigTarget,
  required String viewerUserId,
}) {
  if (!hasGigTarget || video.gigSummary == null) {
    return GigPlaybackCtaMode.unavailable;
  }

  final normalizedViewerUserId = viewerUserId.trim();
  final normalizedCreatorId = video.creatorId.trim();
  final isOwner =
      normalizedViewerUserId.isNotEmpty &&
      normalizedCreatorId.isNotEmpty &&
      normalizedViewerUserId == normalizedCreatorId;

  if (isOwner) {
    return GigPlaybackCtaMode.viewDetails;
  }
  if (video.gigSummary!.hasQuote) {
    return GigPlaybackCtaMode.quoteHistory;
  }
  if (video.gigSummary!.canQuote) {
    return GigPlaybackCtaMode.quote;
  }
  return GigPlaybackCtaMode.unavailable;
}

bool gigPlaybackCtaUsesTransparentStyle(GigPlaybackCtaMode mode) {
  return mode == GigPlaybackCtaMode.viewDetails ||
      mode == GigPlaybackCtaMode.quoteHistory ||
      mode == GigPlaybackCtaMode.unavailable;
}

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
    this.onProfileTap,
    this.onHashtagTap,
    this.onSeekCommitted,
    this.coachQuoteCtaKey,
    this.coachTranslationToggleKey,
    this.coachCcButtonKey,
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
  final ValueChanged<String>? onProfileTap;
  final ValueChanged<String>? onHashtagTap;
  final void Function(Duration from, Duration to)? onSeekCommitted;
  final GlobalKey? coachQuoteCtaKey;
  final GlobalKey? coachTranslationToggleKey;
  final GlobalKey? coachCcButtonKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayMode = ref.watch(localizedContentDisplayModeValueProvider);
    final showOriginalContent = displayMode.showOriginal;
    final video = this.video;
    final pool = this.pool;
    final showOverlay = this.showOverlay;
    final videoId = video.playbackIdentity.trim();
    final captionTracks = video.captionTracks.isNotEmpty || videoId.isEmpty
        ? video.captionTracks
        : ref.watch(
            captionTrackOverridesProvider.select(
              (overrides) => overrides[videoId] ?? const <VideoCaptionTrack>[],
            ),
          );
    final bottomSafeInset = includeBottomSafeAreaPadding
        ? MediaQuery.of(context).padding.bottom
        : 0.0;
    const scrubberMaxHeight = 6.0;
    const chromeGapAboveScrubber = 8.0;
    const gigCtaHeightAllowance = 12.0;
    final scrubberTopOffset = bottomSafeInset + scrubberMaxHeight;
    final hasGigCta = showOverlay && video.isGigPost;
    final hasGigTarget =
        video.gigSummary != null && video.gigSummary!.gigId.isNotEmpty;
    final viewerUserId = ref.watch(authStateProvider).value?.user?.id ?? '';
    final gigCtaMode = resolveGigPlaybackCtaMode(
      video: video,
      hasGigTarget: hasGigTarget,
      viewerUserId: viewerUserId,
    );
    final isTransparentGigCta = gigPlaybackCtaUsesTransparentStyle(gigCtaMode);
    final overlayBottomOffset =
        scrubberTopOffset +
        chromeGapAboveScrubber +
        (hasGigCta
            ? (40.0 +
                  8.0 +
                  gigCtaHeightAllowance) // Replaced AppSpacing.buttonHeight, AppSpacing.lg
            : 0.0);
    final overlayChild =
        bottomLeadingOverlay ??
        (bottomLeadingOverlayBuilder != null
            ? bottomLeadingOverlayBuilder!(video)
            : VideoPlayerDefaultOverlay(
                video: video,
                showOriginalContent: showOriginalContent,
                onProfileTap: onProfileTap,
                onHashtagTap: onHashtagTap,
              ));
    final gigCtaLabel = switch (gigCtaMode) {
      GigPlaybackCtaMode.viewDetails =>
        context.l10n.quotesViewDetails.toUpperCase(),
      GigPlaybackCtaMode.quoteHistory => 'QUOTE SENT !',
      GigPlaybackCtaMode.quote => context.l10n.gigQuoteAction,
      GigPlaybackCtaMode.unavailable => context.l10n.gigQuoteUnavailable,
    };
    final gigCtaOnPressed = switch (gigCtaMode) {
      GigPlaybackCtaMode.viewDetails =>
        hasGigTarget
            ? () => GigDetailScreen.showSheet(
                context,
                video.gigSummary!.gigId,
                forceDarkMode: true,
              )
            : null,
      GigPlaybackCtaMode.quoteHistory =>
        hasGigTarget ? () => context.push(AppRoutes.quoteHistory) : null,
      GigPlaybackCtaMode.quote =>
        hasGigTarget
            ? () => showPlaceQuoteBottomSheet(
                context,
                ref,
                video.gigSummary!.gigId,
                contentId: video.contentId,
                recipientName: video.username,
              )
            : null,
      GigPlaybackCtaMode.unavailable => null,
    };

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
        if (showOverlay && video.hasTranslatedContent)
          Positioned(
            top: MediaQuery.of(context).padding.top + 152,
            right: 0,
            child: LocalizedTranslationEdgeTag(
              key: coachTranslationToggleKey,
              visible: true,
            ),
          ),
        if (showOverlay)
          Positioned(
            left: 0,
            right: 0,
            bottom: overlayBottomOffset,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (captionTracks.isNotEmpty)
                  _CaptionDisplayOverlay(pool: pool, tracks: captionTracks),
                Padding(
                  padding: const EdgeInsets.only(left: 16, right: 80),
                  child: overlayChild,
                ),
              ],
            ),
          ),
        Positioned(
          right: 0,
          bottom: overlayBottomOffset + 30,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VideoActionsColumn(
                video: video,
                onLike: onLike,
                onComment: onComment,
                onShare: onShare,
                onSave: onSave,
                onMore: onMore,
              ),
              if (video.hasPlayableUrl && videoId.isNotEmpty) ...[
                const SizedBox(height: 12),
                _CCButton(
                  key: coachCcButtonKey,
                  onTap: () => showClosedCaptionBottomSheet(
                    context,
                    captionTracks,
                    videoId: videoId,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),

        if (video.isGigPost &&
            video.gigSummary != null &&
            gigUrgencyHasPriorityBadge(video.gigSummary!.urgency))
          Positioned(
            top: 138,
            left: 0,
            right: 0,
            child: Center(
              child: GigUrgencyBadge(
                urgency: video.gigSummary!.urgency,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                fontSize: 14,
                iconSize: 20,
                showShadow: true,
              ),
            ),
          ),
        if (hasGigCta)
          Positioned(
            left: 16.0, // Replaced AppSpacing.lg
            right: 16.0, // Replaced AppSpacing.lg
            bottom: scrubberTopOffset + chromeGapAboveScrubber + 2.0,
            child: SizedBox(
              key: gigCtaMode == GigPlaybackCtaMode.quote
                  ? coachQuoteCtaKey
                  : null,
              height: 44.0,
              child: FilledButton(
                onPressed: gigCtaOnPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: isTransparentGigCta
                      ? Colors.white.withValues(alpha: 0.24)
                      : Theme.of(context).primaryColor,
                  disabledBackgroundColor: Colors.white.withValues(alpha: 0.24),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white70,
                  minimumSize: const Size(64, 40.0),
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      gigCtaLabel,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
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
              onSeekCommitted: onSeekCommitted,
            ),
          ),
      ],
    );
  }
}

class _CCButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CCButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 60,
        child: Container(
          width: 48,
          height: 38,
          alignment: Alignment.center,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(color: Colors.white, width: 1.5),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              'CC',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                shadows: _kCcButtonTextShadows,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ignore: unused_element
class _CaptionDisplayOverlay extends ConsumerWidget {
  final VideoPlayerPool pool;
  final List<VideoCaptionTrack> tracks;

  const _CaptionDisplayOverlay({required this.pool, required this.tracks});

  VideoCaptionTrack? _selectedTrack(String selectedLocale) {
    if (tracks.isEmpty) return null;
    final normalized = selectedLocale.trim();
    if (normalized.isNotEmpty) {
      for (final track in tracks) {
        if (track.locale == normalized) {
          return track;
        }
      }
    }
    for (final track in tracks) {
      if (track.isSource) {
        return track;
      }
    }
    return tracks.first;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final captionsState = ref.watch(videoCaptionsProvider);
    if (!captionsState.isEnabled) return const SizedBox.shrink();
    final appLocale = ref.watch(currentLocaleProvider).toLanguageTag();
    final selectedLocale = captionsState.effectiveSelectedLocale(
      appLocale,
      tracks,
    );
    final track = _selectedTrack(selectedLocale);
    if (track == null) return const SizedBox.shrink();
    final segmentsAsync = ref.watch(captionTrackSegmentsProvider(track.url));

    return ValueListenableBuilder<Duration>(
      valueListenable: pool.currentPosition,
      builder: (context, position, _) {
        final buildingText = segmentsAsync.maybeWhen(
          data: (segments) => getCaptionForSegments(segments, position),
          orElse: () => '',
        );

        if (buildingText.isEmpty) return const SizedBox.shrink();

        return IgnorePointer(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: 1.0,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: _PaddedCaptionText(
                    text: buildingText,
                    fontSize: captionsState.fontSize,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PaddedCaptionText extends StatelessWidget {
  final String text;
  final double fontSize;

  const _PaddedCaptionText({required this.text, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: Colors.white,
      fontSize: fontSize,
      height: 1.38,
      letterSpacing: 0.16,
      fontWeight: FontWeight.w500,
      shadows: const [
        Shadow(color: Colors.black54, offset: Offset(0, 1), blurRadius: 2),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.clamp(0.0, 360.0).toDouble();
        final textPainter = TextPainter(
          text: TextSpan(text: text, style: style),
          textAlign: TextAlign.center,
          textDirection: Directionality.of(context),
          maxLines: 3,
          ellipsis: '...',
        )..layout(minWidth: maxWidth, maxWidth: maxWidth);

        return SizedBox(
          width: maxWidth,
          height:
              textPainter.height + (_CaptionTextPainter.verticalPadding * 2),
          child: CustomPaint(
            painter: _CaptionTextPainter(
              text: text,
              style: style,
              textDirection: Directionality.of(context),
            ),
          ),
        );
      },
    );
  }
}

class _CaptionTextPainter extends CustomPainter {
  final String text;
  final TextStyle style;
  final TextDirection textDirection;

  _CaptionTextPainter({
    required this.text,
    required this.style,
    required this.textDirection,
  });

  static const horizontalPadding = 8.0;
  static const verticalPadding = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: textDirection,
      maxLines: 3,
      ellipsis: '...',
    )..layout(minWidth: size.width, maxWidth: size.width);

    final backgroundPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.48);
    for (final line in textPainter.computeLineMetrics()) {
      final rect = Rect.fromLTWH(
        line.left - horizontalPadding,
        verticalPadding + line.baseline - line.ascent - verticalPadding,
        line.width + (horizontalPadding * 2),
        line.ascent + line.descent + (verticalPadding * 2),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        backgroundPaint,
      );
    }

    textPainter.paint(canvas, const Offset(0, verticalPadding));
  }

  @override
  bool shouldRepaint(covariant _CaptionTextPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.style != style ||
        oldDelegate.textDirection != textDirection;
  }
}
