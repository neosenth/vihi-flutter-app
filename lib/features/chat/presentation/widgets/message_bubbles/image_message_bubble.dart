import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../core/cache/app_media_cache.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/network/media_url.dart';
import '../../../domain/entities/chat_message.dart';

class ImageMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onTap;
  final VoidCallback? onRetry;
  final String? mediaToken;

  const ImageMessageBubble({
    super.key,
    required this.message,
    this.onTap,
    this.onRetry,
    this.mediaToken,
  });

  @override
  Widget build(BuildContext context) {
    final data = message.data;
    final String? path = data?['path'];
    final String? thumb = data?['thumbnail'];

    if (path == null || path.isEmpty) {
      return const Text('Error: No image path');
    }

    // In chat list we prefer thumbnail (faster scrolling + smaller downloads).
    final display = (thumb != null && thumb.isNotEmpty) ? thumb : path;
    final isUrl =
        display.startsWith('http://') || display.startsWith('https://');
    // Avoid fetching CDN media without token (can cache HTML/401 bodies as "images").
    if (isUrl &&
        isMediaCdnUrl(display) &&
        (mediaToken == null || mediaToken!.isEmpty)) {
      return Container(
        width: 240,
        height: 320,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.black12,
        ),
        child: const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    final resolvedUrl = isUrl
        ? addMediaTokenToCdnUrl(display, mediaToken)
        : null;
    final cacheKey = isUrl ? mediaCacheKey(display) : null;
    final child = isUrl
        ? CachedNetworkImage(
            imageUrl: resolvedUrl ?? display,
            cacheKey: cacheKey,
            cacheManager: AppMediaCacheManager.instance,
            useOldImageOnUrlChange: true,
            width: 240,
            height: 320,
            fit: BoxFit.cover,
            placeholder: (_, _) => const SizedBox(
              width: 240,
              height: 320,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            errorWidget: (_, _, _) => const SizedBox(
              width: 240,
              height: 320,
              child: Center(child: Icon(Icons.broken_image)),
            ),
          )
        : Image.file(
            File(display),
            width: 240,
            height: 320,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(
              width: 240,
              height: 320,
              child: Center(child: Icon(Icons.broken_image)),
            ),
          );

    final uploading = data?['uploading'] == true;
    final sendFailed = data?['sendFailed'] == true;
    final uploadFailed = data?['uploadFailed'] == true;
    final showRetry = sendFailed || uploadFailed;
    return GestureDetector(
      onTap: showRetry ? null : onTap,
      child: Container(
        width: 240,
        height: 320,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: uploading
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : showRetry && onRetry != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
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
                )
              : child,
        ),
      ),
    );
  }
}
