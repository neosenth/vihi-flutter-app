import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/vihi_image.dart';
import 'feed_top_toggle.dart';
import 'inbox_icon_badge.dart';
import 'quotes_icon_badge.dart';

String buildFeedStatusBannerTitle({
  required String? username,
  required bool isCompleted,
}) {
  final trimmedUsername = username?.trim() ?? '';
  if (!isCompleted) {
    return 'Getting your post ready';
  }
  if (trimmedUsername.isEmpty) {
    return 'Your post is live';
  }
  return 'Posted to @$trimmedUsername';
}

String buildFeedStatusBannerMessage({
  required bool isUploading,
  required bool isProcessing,
  required bool isCompleted,
  String? stage,
}) {
  if (isCompleted) {
    return 'Your video is live and ready to watch.';
  }

  final normalizedStage = (stage ?? '').trim().toLowerCase();

  if (normalizedStage.contains('cover') ||
      normalizedStage.contains('thumbnail')) {
    return 'Adding your cover...';
  }
  if (normalizedStage.contains('upload complete')) {
    return 'Almost there. We are getting it ready to watch.';
  }
  if (isUploading) {
    return 'Uploading your video...';
  }
  if (isProcessing) {
    return 'Almost there. Your post will show up in a moment.';
  }
  return 'Getting your post ready...';
}

class FeedHeaderOverlay extends StatelessWidget {
  const FeedHeaderOverlay({
    super.key,
    required this.showStatusBanner,
    required this.isUploading,
    required this.isProcessing,
    required this.username,
    this.stage,
    this.progress,
    this.thumbnailUrl,
    this.thumbnailFilePath,
    this.quotesCoachKey,
    this.inboxCoachKey,
  });

  static const double _minimumTopGap = 56;

  final bool showStatusBanner;
  final bool isUploading;
  final bool isProcessing;
  final String? username;
  final String? stage;
  final double? progress;
  final String? thumbnailUrl;
  final String? thumbnailFilePath;
  final GlobalKey? quotesCoachKey;
  final GlobalKey? inboxCoachKey;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final topGap = math.max(topInset + 8, _minimumTopGap);
    final bannerTitle = buildFeedStatusBannerTitle(
      username: username,
      isCompleted: false,
    );
    final bannerMessage = buildFeedStatusBannerMessage(
      isUploading: isUploading,
      isProcessing: isProcessing,
      isCompleted: false,
      stage: stage,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(top: topGap),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                key: const ValueKey('feed-top-header'),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    const Center(child: FeedTopToggle()),
                    Positioned(
                      left: 8,
                      child: QuotesIconBadge(key: quotesCoachKey),
                    ),
                    Positioned(
                      right: 8,
                      child: InboxIconBadge(key: inboxCoachKey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showStatusBanner) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: FeedUploadStatusBanner(
              title: bannerTitle,
              message: bannerMessage,
              progress: progress,
              thumbnailUrl: thumbnailUrl,
              thumbnailFilePath: thumbnailFilePath,
            ),
          ),
        ],
      ],
    );
  }
}

class FeedUploadStatusBanner extends StatelessWidget {
  const FeedUploadStatusBanner({
    super.key,
    required this.title,
    required this.message,
    this.progress,
    this.thumbnailUrl,
    this.thumbnailFilePath,
    this.isCompleted = false,
  });

  final String title;
  final String message;
  final double? progress;
  final String? thumbnailUrl;
  final String? thumbnailFilePath;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress?.clamp(0.0, 1.0).toDouble();

    return Material(
      color: Colors.transparent,
      child: Container(
        key: const ValueKey('feed-status-banner-surface'),
        decoration: BoxDecoration(
          color: const Color(0xFF23272C).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          key: const ValueKey('feed-status-banner'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              _BannerThumbnail(
                thumbnailUrl: thumbnailUrl,
                thumbnailFilePath: thumbnailFilePath,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _BannerStatusIndicator(
                isCompleted: isCompleted,
                progress: clampedProgress,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerThumbnail extends StatelessWidget {
  const _BannerThumbnail({
    required this.thumbnailUrl,
    required this.thumbnailFilePath,
  });

  final String? thumbnailUrl;
  final String? thumbnailFilePath;

  @override
  Widget build(BuildContext context) {
    final filePath = thumbnailFilePath?.trim() ?? '';
    final networkUrl = thumbnailUrl?.trim() ?? '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 52,
        height: 52,
        child: filePath.isNotEmpty
            ? Image.file(
                File(filePath),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _BannerThumbnailFallback(),
              )
            : networkUrl.isNotEmpty
            ? VihiImage(
                url: networkUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => const _BannerThumbnailFallback(),
                errorWidget: (context, url, error) =>
                    const _BannerThumbnailFallback(),
              )
            : const _BannerThumbnailFallback(),
      ),
    );
  }
}

class _BannerThumbnailFallback extends StatelessWidget {
  const _BannerThumbnailFallback();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08)),
      child: Icon(
        Iconsax.video_play_copy,
        color: Colors.white.withValues(alpha: 0.78),
        size: 20,
      ),
    );
  }
}

class _BannerStatusIndicator extends StatelessWidget {
  const _BannerStatusIndicator({
    required this.isCompleted,
    required this.progress,
  });

  final bool isCompleted;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF27C15D).withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const Icon(
          Iconsax.tick_circle_copy,
          color: Color(0xFF27C15D),
          size: 24,
        ),
      );
    }

    return SizedBox(
      width: 34,
      height: 34,
      child: CircularProgressIndicator(
        value: progress,
        strokeWidth: 3.5,
        strokeCap: StrokeCap.round,
        backgroundColor: Colors.white.withValues(alpha: 0.14),
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
      ),
    );
  }
}
