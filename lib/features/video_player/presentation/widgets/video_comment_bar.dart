import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../feed/domain/feed_video.dart';

/// Bottom comment bar for profile video playback. Dark bar with post info
/// (username, optional date, caption) and a tappable row that opens the comment sheet.
/// Takes its natural height; parent should not reserve a fixed height.
class VideoCommentBar extends StatelessWidget {
  const VideoCommentBar({
    super.key,
    required this.video,
    required this.username,
    required this.onTap,
    this.dateText,
  });

  final FeedVideo video;
  final String username;
  final VoidCallback onTap;

  /// Optional date string (e.g. "01-11"). Omitted when null.
  final String? dateText;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (video.caption.isNotEmpty) ...[
            Text(
              video.caption,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2E),
                borderRadius: BorderRadius.circular(22),
              ),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add a comment...',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _emojiChip('😍'),
                  const SizedBox(width: 4),
                  _emojiChip('😂'),
                  const SizedBox(width: 4),
                  _emojiChip('😮'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emojiChip(String emoji) {
    return Text(emoji, style: const TextStyle(fontSize: 20));
  }
}
