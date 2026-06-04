import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../core/router/app_routes.dart';
import '../../../../../core/util/safe_url.dart';
import '../../../../../shared/widgets/skeletons.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../../feed/domain/feed_content.dart';
import '../../../../feed/presentation/providers/feed_providers.dart';
import '../../../domain/entities/chat_message.dart';

/// Bubble for CONTENT_SHARE: ID-only shared feed message.
/// Tap opens chat shared->feed full-screen playback route.
class VideoShareMessageBubble extends ConsumerWidget {
  const VideoShareMessageBubble({
    super.key,
    required this.message,
    this.conversationId,
    this.onTap,
  });

  final ChatMessage message;
  final String? conversationId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contentId = message.data?['content_share_id'] as String?;
    final hasValidId = contentId != null && contentId.isNotEmpty;
    final caption = message.text?.trim() ?? '';
    final AsyncValue<List<FeedContent>> previewAsync = hasValidId
        ? ref.watch(singleVideoForShareProvider(contentId))
        : const AsyncValue.data(<FeedContent>[]);
    final previewList = previewAsync.asData?.value;
    final thumbnailUrl = previewList != null && previewList.isNotEmpty
        ? SafeUrl.sanitizeNetworkUrl(previewList.first.thumbnailUrl)
        : null;

    return VihiPressable(
      onTap: hasValidId
          ? () {
              if (onTap != null) {
                onTap!();
              } else {
                context.push(
                  AppRoutes.chatSharedVideoFeedWith(
                    contentId,
                    conversationId: conversationId,
                  ),
                );
              }
            }
          : null,
      borderRadius: BorderRadius.circular(16),
      color: Colors.black87,
      overlayAboveChild: true,
      child: SizedBox(
        width: 190,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 9 / 16,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (thumbnailUrl != null)
                  VihiImage(
                    url: thumbnailUrl,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => _placeholder(),
                  )
                else
                  _placeholder(),
                if (previewAsync.isLoading && thumbnailUrl == null)
                  const VihiSkeletonGroup(
                    tone: VihiSkeletonTone.dark,
                    child: VihiSkeleton(
                      tone: VihiSkeletonTone.dark,
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                    ),
                  ),
                Center(
                  child: Container(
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
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.0),
                          Colors.black.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                    child: Text(
                      caption.isNotEmpty ? caption : 'Shared video',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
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

  Widget _placeholder() {
    return Container(
      color: Colors.black87,
      child: const Center(
        child: Icon(Iconsax.video, color: Colors.white54, size: 40),
      ),
    );
  }
}
