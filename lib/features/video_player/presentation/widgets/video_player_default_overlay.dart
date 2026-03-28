import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../gig/presentation/screens/gig_detail_screen.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../../app.dart';

/// Built-in overlay for the video player: creator avatar, username, and caption from [FeedContent].
/// Caption is expandable: initially 2 lines with bold "more"; tap to expand, then bold "less" to shrink.
class VideoPlayerDefaultOverlay extends StatefulWidget {
  const VideoPlayerDefaultOverlay({super.key, required this.video});

  final FeedContent video;

  @override
  State<VideoPlayerDefaultOverlay> createState() =>
      _VideoPlayerDefaultOverlayState();
}

class _VideoPlayerDefaultOverlayState extends State<VideoPlayerDefaultOverlay> {
  bool _captionExpanded = false;

  String _profileOverlayRoute(String creatorId) =>
      '${AppRoutes.viewProfileWithUser(creatorId)}?overlay=1';

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final avatarUrl = video.creatorAvatarUrl;
    final creatorId = video.creatorId;
    final username = video.username.isEmpty
        ? '@username'
        : '@${video.username}';
    final caption = video.caption;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (video.isGigPost) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Container(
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
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: video.gigSummary?.gigId != null
                      ? () => GigDetailScreen.showSheet(
                          context,
                          video.gigSummary!.gigId,
                          forceDarkMode: true,
                        )
                      : null,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      video.gigSummary != null && video.gigSummary!.quoteCount > 0
                          ? '${context.l10n.gigLabel} · ${context.l10n.quoteCountLabel(video.gigSummary!.quoteCount)}'
                          : context.l10n.gigLabel,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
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
              ),
            ),
          ),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                if (creatorId.isNotEmpty) {
                  context.push(_profileOverlayRoute(creatorId));
                }
              },
              child: CircleAvatar(
                radius: 22,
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
                        ).textTheme.displaySmall?.copyWith(color: Colors.white),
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
                    onTap: () {
                      if (creatorId.isNotEmpty) {
                        context.push(_profileOverlayRoute(creatorId));
                      }
                    },
                    child: Text(
                      username,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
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
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Iconsax.music_copy,
                        color: Colors.white,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${context.l10n.originalSoundLabel} - ${video.username.isEmpty ? context.l10n.creatorLabel : video.username}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w300,
                                letterSpacing: 0.6,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    offset: const Offset(0, 1),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 372),
            child: _captionExpanded
                ? SingleChildScrollView(
                    child: Text.rich(
                      _getRichCaption(context, video),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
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
                    _getRichCaption(context, video),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _captionExpanded = !_captionExpanded);
            },
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _captionExpanded
                    ? context.l10n.lessLabel
                    : context.l10n.moreLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                  letterSpacing: 0.42,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  TextSpan _getRichCaption(BuildContext context, FeedContent video) {
    if (!video.isGigPost ||
        video.gigSummary == null ||
        video.gigSummary!.title.isEmpty) {
      return TextSpan(text: video.caption);
    }

    final title = video.gigSummary!.title.trim();
    final caption = video.caption.trim();

    if (caption.startsWith(title)) {
      final rest = caption.substring(title.length).trim();
      return TextSpan(
        children: [
          TextSpan(
            text: title,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          if (rest.isNotEmpty) TextSpan(text: '\n$rest'),
        ],
      );
    } else {
      return TextSpan(
        children: [
          TextSpan(
            text: title,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          if (caption.isNotEmpty) TextSpan(text: '\n$caption'),
        ],
      );
    }
  }
}
