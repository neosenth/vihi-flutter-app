import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../gig/presentation/screens/gig_detail_screen.dart';
import '../../../feed/domain/feed_content.dart';
import '../feed_distance_badge.dart';
import '../../../../app.dart';

/// Built-in overlay for the video player: creator avatar, username, and caption from [FeedContent].
/// Caption is expandable: initially 2 lines with bold "more"; tap to expand, then bold "less" to shrink.
class VideoPlayerDefaultOverlay extends StatefulWidget {
  const VideoPlayerDefaultOverlay({
    super.key,
    required this.video,
    this.onProfileTap,
    this.onHashtagTap,
  });

  final FeedContent video;
  final ValueChanged<String>? onProfileTap;
  final ValueChanged<String>? onHashtagTap;

  @override
  State<VideoPlayerDefaultOverlay> createState() =>
      _VideoPlayerDefaultOverlayState();
}

class _VideoPlayerDefaultOverlayState extends State<VideoPlayerDefaultOverlay> {
  bool _captionExpanded = false;
  bool _showOriginalContent = false;
  static final RegExp _hashtagRegex = RegExp(r'#[A-Za-z0-9_]+');

  String _profileOverlayRoute(String creatorId) =>
      '${AppRoutes.viewProfileWithUser(creatorId)}?overlay=1';

  void _handleProfileTap(String creatorId) {
    final trimmedCreatorId = creatorId.trim();
    if (trimmedCreatorId.isEmpty) {
      return;
    }
    final callback = widget.onProfileTap;
    if (callback != null) {
      callback(trimmedCreatorId);
      return;
    }
    context.push(_profileOverlayRoute(trimmedCreatorId));
  }

  @override
  void didUpdateWidget(covariant VideoPlayerDefaultOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.contentId != widget.video.contentId ||
        !widget.video.hasTranslatedContent) {
      _showOriginalContent = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final distanceBadge = buildFeedDistanceBadge(video);
    final avatarUrl = video.creatorAvatarUrl;
    final creatorId = video.creatorId;
    final username = video.username.isEmpty
        ? '@username'
        : '@${video.username}';
    final caption = video.captionFor(showOriginal: _showOriginalContent);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (video.isGigPost || distanceBadge != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (video.isGigPost)
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.45),
                          Colors.white.withValues(alpha: 0.18),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          offset: const Offset(0, 2),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: VihiPressable(
                      borderRadius: BorderRadius.circular(16),
                      onTap: video.gigSummary?.gigId != null
                          ? () => GigDetailScreen.showSheet(
                              context,
                              video.gigSummary!.gigId,
                              forceDarkMode: true,
                            )
                          : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Text(
                        video.gigSummary != null &&
                                video.gigSummary!.quoteCount > 0
                            ? '${context.l10n.gigLabel} · ${context.l10n.quoteCountLabel(video.gigSummary!.quoteCount)}'
                            : context.l10n.gigLabel,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.8),
                                  offset: const Offset(0, 1),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                      ),
                    ),
                  ),
                if (distanceBadge != null) ...[
                  if (video.isGigPost) const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.45),
                          Colors.white.withValues(alpha: 0.18),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          offset: const Offset(0, 2),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (distanceBadge.kind ==
                            FeedDistanceBadgeKind.distance) ...[
                          const Text('📍', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          distanceBadge.kind == FeedDistanceBadgeKind.remote
                              ? context.l10n.remoteLabel
                              : context.l10n.distanceAwayLabel(
                                  distanceBadge.roundedKm!,
                                ),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.8),
                                    offset: const Offset(0, 1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            VihiPressable(
              borderRadius: BorderRadius.circular(24),
              onTap: () => _handleProfileTap(creatorId),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white24,
                backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                    ? VihiImage.provider(avatarUrl)
                    : null,
                child: (avatarUrl == null || avatarUrl.isEmpty)
                    ? Text(
                        video.username.isNotEmpty
                            ? video.username[0].toUpperCase()
                            : '?',
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(color: Colors.white),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              constraints: const BoxConstraints(maxWidth: 167),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => _handleProfileTap(creatorId),
                    child: Text(
                      username,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 16.0,
                        height: 1.4,
                        letterSpacing: 0.18,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            offset: const Offset(0, 1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: 8),
          if (video.hasTranslatedContent) ...[
            Align(
              alignment: Alignment.centerRight,
              child: _TranslationTogglePill(
                showOriginal: _showOriginalContent,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _showOriginalContent = !_showOriginalContent;
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 372),
            child: _captionExpanded
                ? SingleChildScrollView(
                    child: Text.rich(
                      _getRichCaption(
                        context,
                        video,
                        showOriginal: _showOriginalContent,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 14.0,
                        height: 1.6,
                        letterSpacing: 0.32,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            offset: const Offset(0, 1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  )
                : Text.rich(
                    _getRichCaption(
                      context,
                      video,
                      showOriginal: _showOriginalContent,
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 14.0,
                      height: 1.6,
                      letterSpacing: 0.32,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          offset: const Offset(0, 1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ],
    );
  }

  TextSpan _getRichCaption(
    BuildContext context,
    FeedContent video, {
    required bool showOriginal,
  }) {
    final title = video.isGigPost
        ? video.gigTitleFor(showOriginal: showOriginal).trim()
        : '';
    final caption = video.captionFor(showOriginal: showOriginal).trim();
    String combinedText = caption;

    if (title.isNotEmpty && !caption.startsWith(title)) {
      combinedText = '$title\n$caption';
    }

    final toggleSpan = TextSpan(
      text: _captionExpanded
          ? '  ${context.l10n.lessLabel}'
          : ' ${context.l10n.moreLabel}',
      style: const TextStyle(fontWeight: FontWeight.w400, color: Colors.white),
      recognizer: TapGestureRecognizer()
        ..onTap = () {
          HapticFeedback.lightImpact();
          setState(() => _captionExpanded = !_captionExpanded);
        },
    );

    if (!_captionExpanded && combinedText.length > 55) {
      final truncated = combinedText.substring(0, 50);
      final spans = <InlineSpan>[];

      if (title.isNotEmpty && truncated.startsWith(title)) {
        spans.add(
          TextSpan(
            text: title,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        );
        _appendHashtagAwareText(
          spans,
          '${combinedText.substring(title.length, 50)}...',
        );
      } else {
        _appendHashtagAwareText(spans, '$truncated...');
      }
      spans.add(
        TextSpan(
          text: ' ${context.l10n.moreLabel}',
          style: const TextStyle(
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              HapticFeedback.lightImpact();
              setState(() => _captionExpanded = !_captionExpanded);
            },
        ),
      );
      return TextSpan(children: spans);
    }

    if (!video.isGigPost || video.gigSummary == null || title.isEmpty) {
      final spans = <InlineSpan>[];
      _appendHashtagAwareText(spans, caption);
      if (caption.length > 55 || _captionExpanded) {
        spans.add(toggleSpan);
      }
      return TextSpan(children: spans);
    }

    if (caption.startsWith(title)) {
      final spans = <InlineSpan>[
        TextSpan(
          text: title,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ];
      final remainingCaption = caption.substring(title.length).trim();
      if (remainingCaption.isNotEmpty) {
        _appendHashtagAwareText(spans, '\n$remainingCaption');
      }
      if (combinedText.length > 55 || _captionExpanded) {
        spans.add(toggleSpan);
      }
      return TextSpan(children: spans);
    }

    final spans = <InlineSpan>[
      TextSpan(
        text: title,
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
    ];
    if (caption.isNotEmpty) {
      _appendHashtagAwareText(spans, '\n$caption');
    }
    if (combinedText.length > 55 || _captionExpanded) {
      spans.add(toggleSpan);
    }
    return TextSpan(children: spans);
  }

  void _appendHashtagAwareText(List<InlineSpan> spans, String text) {
    if (text.isEmpty) {
      return;
    }
    final onHashtagTap = widget.onHashtagTap;
    if (onHashtagTap == null) {
      spans.add(TextSpan(text: text));
      return;
    }

    var cursor = 0;
    for (final match in _hashtagRegex.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final hashtagText = match.group(0) ?? '';
      final normalized = hashtagText.replaceFirst('#', '');
      spans.add(
        TextSpan(
          text: hashtagText,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              final trimmed = normalized.trim();
              if (trimmed.isEmpty) {
                return;
              }
              HapticFeedback.lightImpact();
              onHashtagTap(trimmed);
            },
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
  }
}

class _TranslationTogglePill extends StatelessWidget {
  const _TranslationTogglePill({
    required this.showOriginal,
    required this.onTap,
  });

  final bool showOriginal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.36),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.32),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Text(
            showOriginal ? 'See Translated' : 'See Original',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  offset: const Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
