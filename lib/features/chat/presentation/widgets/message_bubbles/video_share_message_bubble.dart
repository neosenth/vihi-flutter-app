import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../core/router/app_routes.dart';
import '../../../domain/entities/chat_message.dart';

/// Bubble for VIDEO_SHARE: shared feed video link. Tap opens single-video screen (/v/:videoId).
class VideoShareMessageBubble extends StatelessWidget {
  const VideoShareMessageBubble({
    super.key,
    required this.message,
    this.onTap,
  });

  final ChatMessage message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final videoId = message.data?['video_share_id'] as String?;
    final hasValidId = videoId != null && videoId.isNotEmpty;
    final caption = message.text?.trim() ?? '';

    return GestureDetector(
      onTap: hasValidId
          ? () {
              if (onTap != null) {
                onTap!();
              } else {
                context.go(AppRoutes.videoShareWith(videoId));
              }
            }
          : null,
      child: Container(
        width: 240,
        constraints: const BoxConstraints(minHeight: 140),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.black87,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Iconsax.video, color: Colors.white54, size: 40),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Iconsax.play,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                if (caption.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ] else
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Shared video',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
