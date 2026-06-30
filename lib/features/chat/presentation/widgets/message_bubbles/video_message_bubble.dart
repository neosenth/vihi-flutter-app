import 'dart:io';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../core/network/media_url.dart';
import '../../../../../core/theme/vihi_colors.dart';
import '../../../../../shared/widgets/skeletons.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../domain/entities/chat_message.dart';

/// Video message bubble: shows thumbnail (or placeholder) with play icon.
/// Tap opens WhatsApp-like media gallery (handled by parent).
class VideoMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onTap;
  final VoidCallback? onRetry;

  const VideoMessageBubble({
    super.key,
    required this.message,
    this.onTap,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final data = message.data;
    final String? path = data?['path'];
    final String? thumbnailUrl = data?['thumbnail'];
    final caption = message.text?.trim() ?? '';
    final uploading = data?['uploading'] == true;
    final uploadProgress = data?['uploadProgress'] as double?;
    final sendFailed = data?['sendFailed'] == true;
    final uploadFailed = data?['uploadFailed'] == true;
    final showRetry = sendFailed || uploadFailed;

    return VihiPressable(
      onTap: showRetry ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      overlayAboveChild: true,
      child: SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 320,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.black87,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (path != null && path.isNotEmpty)
                      _buildThumbnail(path, thumbnailUrl),
                    if (path == null || path.isEmpty)
                      const Center(
                        child: Icon(
                          Iconsax.video,
                          color: Colors.white54,
                          size: 48,
                        ),
                      ),
                    if (!uploading && !showRetry)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Iconsax.play,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                    if (uploading)
                      Positioned(
                        bottom: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: uploadProgress != null && uploadProgress > 0
                                ? Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CircularProgressIndicator(
                                        value: uploadProgress,
                                        strokeWidth: 2.5,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              colors.primary,
                                            ),
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.3),
                                      ),
                                      Text(
                                        '${(uploadProgress * 100).toInt()}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  )
                                : CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colors.primary,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    if (showRetry && onRetry != null)
                      Container(
                        color: Colors.black45,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.white70,
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: onRetry,
                                icon: const Icon(
                                  Icons.refresh,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                label: Text(
                                  uploadFailed ? 'Retry upload' : 'Retry send',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (caption.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: message.isMe ? colors.primary : colors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  caption,
                  style: TextStyle(
                    color: message.isMe
                        ? colors.textOnPrimary
                        : colors.textPrimary,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(String path, String? thumbnailUrl) {
    // Prefer explicit thumbnail (local or remote) when available.
    if (thumbnailUrl != null && thumbnailUrl.isNotEmpty) {
      final isThumbUrl =
          thumbnailUrl.startsWith('http://') ||
          thumbnailUrl.startsWith('https://');
      if (!isThumbUrl) {
        final f = File(thumbnailUrl);
        if (f.existsSync()) {
          return Image.file(f, fit: BoxFit.cover);
        }
      }
    }

    final isUrl = path.startsWith('http://') || path.startsWith('https://');
    if (isUrl) {
      final raw = thumbnailUrl ?? path;
      // If no real image thumbnail is available, don't try to decode the video as an image.
      if (thumbnailUrl == null ||
          thumbnailUrl.isEmpty ||
          looksLikeVideoUrl(raw)) {
        return _placeholder();
      }
      return VihiImage(
        url: raw,
        fit: BoxFit.cover,
        placeholder: (_, _) => _placeholder(),
        errorWidget: (_, _, _) => _placeholder(),
      );
    }
    final file = File(path);
    if (file.existsSync()) {
      // Video local file cannot be decoded as image; show placeholder.
      return _placeholder();
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return const VihiSkeletonGroup(
      tone: VihiSkeletonTone.dark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VihiSkeleton(tone: VihiSkeletonTone.dark),
          Center(child: Icon(Iconsax.video, color: Colors.white54, size: 48)),
        ],
      ),
    );
  }
}
