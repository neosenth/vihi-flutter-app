import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/network/media_url.dart';
import '../../media/chat_media_cache_manager.dart';
import '../../../domain/entities/chat_message.dart';

class LocationMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onTap;
  final String? mediaToken;

  const LocationMessageBubble({
    super.key,
    required this.message,
    required this.onTap,
    this.mediaToken,
  });

  @override
  Widget build(BuildContext context) {
    final data = message.data;
    final String address =
        (data?['address'] as String?) ?? (message.text ?? 'Location');
    final String? thumb = data?['thumbnail'] as String?;
    final bool isUrl =
        thumb != null &&
        (thumb.startsWith('http://') || thumb.startsWith('https://'));
    final bool isFile = thumb != null && !isUrl && File(thumb).existsSync();
    final t = thumb;
    final String? resolvedUrl = (isUrl && t != null)
        ? addMediaTokenToCdnUrl(t, mediaToken)
        : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 250,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isUrl && t != null)
                    CachedNetworkImage(
                      imageUrl: resolvedUrl ?? t,
                      cacheKey: stableMediaCacheKey(t),
                      cacheManager: ChatMediaCacheManager.instance,
                      useOldImageOnUrlChange: true,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: AppColors.border),
                      errorWidget: (context, url, error) =>
                          Container(color: AppColors.border),
                    )
                  else if (isFile && t != null)
                    Image.file(File(t), fit: BoxFit.cover)
                  else
                    Container(color: AppColors.border),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white,
                            blurRadius: 0,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Iconsax.location_copy,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                address,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
