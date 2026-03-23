import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../feed/domain/feed_video.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

/// Bottom comment bar for profile video playback. Tappable row that opens the comment sheet.
/// Caption and user info are shown on the video overlay only, not here.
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
      child: VihiPressable(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        tone: VihiPressableTone.inverse,
        borderRadius: BorderRadius.circular(22),
        color: const Color(0xFF2C2C2E),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: 44,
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
    );
  }

  Widget _emojiChip(String emoji) {
    return Text(emoji, style: const TextStyle(fontSize: 20));
  }
}
