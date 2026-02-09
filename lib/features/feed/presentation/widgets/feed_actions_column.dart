import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../domain/feed_video.dart';

/// Right-side action column (like, comment, share) TikTok-style.
class FeedActionsColumn extends StatelessWidget {
  const FeedActionsColumn({
    super.key,
    required this.video,
    this.onLike,
    this.onComment,
    this.onShare,
  });

  final FeedVideo video;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  static String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: Iconsax.heart_copy,
          label: _formatCount(video.likeCount),
          onTap: () {
            HapticFeedback.lightImpact();
            onLike?.call();
          },
        ),
        const SizedBox(height: 16),
        _ActionButton(
          icon: Iconsax.message_copy,
          label: _formatCount(video.commentCount),
          onTap: () {
            HapticFeedback.lightImpact();
            onComment?.call();
          },
        ),
        const SizedBox(height: 16),
        _ActionButton(
          icon: Iconsax.share_copy,
          label: _formatCount(video.shareCount),
          onTap: () {
            HapticFeedback.lightImpact();
            onShare?.call();
          },
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
