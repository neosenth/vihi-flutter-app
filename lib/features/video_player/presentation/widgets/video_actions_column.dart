import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../feed/domain/feed_content.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

const List<Shadow> _kVideoActionTextShadows = <Shadow>[
  Shadow(color: Color(0x73000000), offset: Offset.zero, blurRadius: 3),
  Shadow(color: Color(0x40000000), offset: Offset.zero, blurRadius: 8),
];

/// Right-side action column (like, comment, share, save) TikTok-style.
/// When callbacks are null, buttons are shown disabled (greyed, no action).
class VideoActionsColumn extends StatelessWidget {
  const VideoActionsColumn({
    super.key,
    required this.video,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onSave,
    this.onMore,
  });

  final FeedContent video;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onSave;
  final VoidCallback? onMore;

  static String _formatCount(int n) {
    if (n <= 0) return '';
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isLiked = video.isLiked == true;
    final isBookmarked = video.isBookmarked == true;
    return SizedBox(
      width: 60,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ActionButton(
            icon: Iconsax.heart_copy,
            activeIcon: Iconsax.heart,
            isActive: isLiked,
            label: _formatCount(video.likeCount),
            enabled: onLike != null,
            activeColor: Colors.red,
            onTap: () {
              HapticFeedback.lightImpact();
              onLike?.call();
            },
          ),
          const SizedBox(height: 6),
          _ActionButton(
            icon: Iconsax.message_text_copy,
            label: _formatCount(video.commentCount),
            enabled: onComment != null,
            onTap: () {
              HapticFeedback.lightImpact();
              onComment?.call();
            },
          ),
          const SizedBox(height: 6),
          _ActionButton(
            icon: Iconsax.share,
            label: _formatCount(video.shareCount),
            enabled: onShare != null,
            onTap: () {
              HapticFeedback.lightImpact();
              onShare?.call();
            },
          ),
          const SizedBox(height: 6),
          _ActionButton(
            icon: Iconsax.archive_1_copy,
            activeIcon: Iconsax.archive_1,
            isActive: isBookmarked,
            label: _formatCount(video.saveCount),
            enabled: onSave != null,
            activeColor: Colors.white,
            onTap: () {
              HapticFeedback.lightImpact();
              onSave?.call();
            },
          ),
          const SizedBox(height: 12),
          _ActionButton(
            icon: Icons.more_vert,
            label: '',
            enabled: onMore != null,
            onTap: () {
              HapticFeedback.lightImpact();
              onMore?.call();
            },
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final bool enabled;
  final bool isActive;
  final Color? activeColor;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.enabled = true,
    this.isActive = false,
    this.activeColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = enabled
        ? Colors.white
        : Colors.white.withValues(alpha: 0.4);
    final color = isActive ? (activeColor ?? baseColor) : baseColor;
    final effectiveIcon = isActive ? (activeIcon ?? icon) : icon;

    return VihiPressable(
      onTap: enabled ? onTap : null,
      tone: VihiPressableTone.inverse,
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 38,
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: _ShadowedActionIcon(
                  key: ValueKey(effectiveIcon),
                  icon: effectiveIcon,
                  color: color,
                ),
              ),
            ),
            if (label.isNotEmpty) ...[
              const SizedBox(
                height: 3,
              ), // Slightly more breathing room for labels
              Container(
                width: 60,
                alignment: Alignment.center,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: color,
                    letterSpacing: 0.36,
                    height: 1.0,
                    shadows: _kVideoActionTextShadows,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShadowedActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _ShadowedActionIcon({
    super.key,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ActionIconShadowPainter(
                icon: icon,
                textDirection: Directionality.of(context),
              ),
            ),
          ),
          Icon(icon, color: color, size: 28),
        ],
      ),
    );
  }
}

class _ActionIconShadowPainter extends CustomPainter {
  final IconData icon;
  final TextDirection textDirection;

  const _ActionIconShadowPainter({
    required this.icon,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          inherit: false,
          fontFamily: icon.fontFamily,
          fontFamilyFallback: icon.fontFamilyFallback,
          package: icon.fontPackage,
          fontSize: 28,
          height: 1,
          foreground: Paint()
            ..color = Colors.black.withValues(alpha: 0.48)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
        ),
      ),
      textDirection: textDirection,
    )..layout();

    final offset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );

    if (icon.matchTextDirection && textDirection == TextDirection.rtl) {
      canvas
        ..save()
        ..translate(size.width, 0)
        ..scale(-1, 1);
      textPainter.paint(
        canvas,
        Offset(size.width - offset.dx - textPainter.width, offset.dy),
      );
      canvas.restore();
      return;
    }

    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ActionIconShadowPainter oldDelegate) {
    return oldDelegate.icon != icon ||
        oldDelegate.textDirection != textDirection;
  }
}
