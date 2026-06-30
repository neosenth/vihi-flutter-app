import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_avatar.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../cart/presentation/widgets/package_booking_sheet.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../../app.dart';

/// Built-in overlay for the video player: creator avatar, username, and caption from [FeedContent].
/// Caption is expandable: initially 2 lines with bold "more"; tap to expand, then bold "less" to shrink.
class VideoPlayerDefaultOverlay extends StatefulWidget {
  const VideoPlayerDefaultOverlay({
    super.key,
    required this.video,
    required this.showOriginalContent,
    this.onProfileTap,
    this.onHashtagTap,
  });

  final FeedContent video;
  final bool showOriginalContent;
  final ValueChanged<String>? onProfileTap;
  final ValueChanged<String>? onHashtagTap;

  @override
  State<VideoPlayerDefaultOverlay> createState() =>
      _VideoPlayerDefaultOverlayState();
}

class _VideoPlayerDefaultOverlayState extends State<VideoPlayerDefaultOverlay> {
  bool _captionExpanded = false;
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
    if (oldWidget.video.contentId != widget.video.contentId) {
      _captionExpanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final avatarUrl = video.creatorAvatarUrl;
    final creatorId = video.creatorId;
    final username = video.username.isEmpty
        ? '@username'
        : '@${video.username}';
    final caption = video.captionFor(showOriginal: widget.showOriginalContent);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Shoppable Takes: a "book this" pill linking to the showcased package.
        if (video.linkedPackageId.isNotEmpty && creatorId.isNotEmpty) ...[
          _ShoppablePill(
            onTap: () => showPackageBookingSheet(
              context,
              providerId: creatorId,
              packageId: video.linkedPackageId,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            VihiPressable(
              borderRadius: BorderRadius.circular(24),
              onTap: () => _handleProfileTap(creatorId),
              child: VihiAvatar(
                radius: 16,
                url: avatarUrl,
                backgroundColor: Colors.white24,
                fallback: Text(
                  video.username.isNotEmpty
                      ? video.username[0].toUpperCase()
                      : '?',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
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
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 372),
            child: _captionExpanded
                ? SingleChildScrollView(
                    child: Text.rich(
                      _getRichCaption(
                        context,
                        video,
                        showOriginal: widget.showOriginalContent,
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
                      showOriginal: widget.showOriginalContent,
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
    final caption = video.captionFor(showOriginal: showOriginal).trim();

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

    if (!_captionExpanded && caption.length > 55) {
      final spans = <InlineSpan>[];
      _appendHashtagAwareText(spans, '${caption.substring(0, 50)}...');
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

    final spans = <InlineSpan>[];
    _appendHashtagAwareText(spans, caption);
    if (caption.length > 55 || _captionExpanded) {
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

/// Gold "book this" pill shown over a shoppable Take, linking to its package.
class _ShoppablePill extends StatelessWidget {
  const _ShoppablePill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: colors.gold,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 16, color: colors.onGold),
            const SizedBox(width: 7),
            Text(
              'Book this service',
              style: TextStyle(
                color: colors.onGold,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 3),
            Icon(Icons.chevron_right_rounded, size: 18, color: colors.onGold),
          ],
        ),
      ),
    );
  }
}
