import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../feed/domain/feed_video.dart';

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
  });

  final FeedVideo video;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onSave;

  static String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isLiked = video.isLiked == true;
    final isBookmarked = video.isBookmarked == true;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: Iconsax.heart_copy,
          label: _formatCount(video.likeCount),
          enabled: onLike != null,
          activeColor: isLiked ? Colors.red : null,
          onTap: () {
            HapticFeedback.lightImpact();
            onLike?.call();
          },
        ),
        const SizedBox(height: 16),
        _ActionButton(
          icon: Iconsax.message_copy,
          label: _formatCount(video.commentCount),
          enabled: onComment != null,
          onTap: () {
            HapticFeedback.lightImpact();
            onComment?.call();
          },
        ),
        const SizedBox(height: 16),
        _ActionButton(
          icon: Iconsax.share_copy,
          label: _formatCount(video.shareCount),
          enabled: onShare != null,
          onTap: () {
            HapticFeedback.lightImpact();
            onShare?.call();
          },
        ),
        const SizedBox(height: 16),
        _ActionButton(
          icon: Iconsax.bookmark_copy,
          label: _formatCount(video.saveCount),
          enabled: onSave != null,
          activeColor: isBookmarked ? Colors.red : null,
          onTap: () {
            HapticFeedback.lightImpact();
            onSave?.call();
          },
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final Color? activeColor;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.enabled = true,
    this.activeColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = enabled
        ? Colors.white
        : Colors.white.withValues(alpha: 0.4);
    final color = activeColor ?? baseColor;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
