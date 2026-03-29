import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import 'feed_top_toggle.dart';
import 'inbox_icon_badge.dart';
import 'quotes_icon_badge.dart';

@visibleForTesting
String buildFeedStatusBannerMessage({
  required bool isUploading,
  required bool isProcessing,
  String? stage,
}) {
  final normalizedStage = (stage ?? '').trim().toLowerCase();

  if (normalizedStage.contains('cover') ||
      normalizedStage.contains('thumbnail')) {
    return 'Uploading your cover image...';
  }
  if (normalizedStage.contains('upload complete')) {
    return 'Upload complete. Processing your video...';
  }
  if (isUploading) {
    return 'Uploading your video...';
  }
  if (isProcessing) {
    return 'We\'re getting your post ready...';
  }
  return 'Preparing your post...';
}

class FeedHeaderOverlay extends StatelessWidget {
  const FeedHeaderOverlay({
    super.key,
    required this.showStatusBanner,
    required this.isUploading,
    required this.isProcessing,
    this.stage,
    this.progress,
  });

  final bool showStatusBanner;
  final bool isUploading;
  final bool isProcessing;
  final String? stage;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final bannerMessage = buildFeedStatusBannerMessage(
      isUploading: isUploading,
      isProcessing: isProcessing,
      stage: stage,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 34),
              SizedBox(
                key: const ValueKey('feed-top-header'),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    const Center(child: FeedTopToggle()),
                    const Positioned(left: 8, child: QuotesIconBadge()),
                    const Positioned(right: 8, child: InboxIconBadge()),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showStatusBanner) ...[
          const SizedBox(height: 8),
          FeedUploadStatusBanner(
            message: bannerMessage,
            progress: isUploading ? progress : null,
          ),
        ],
      ],
    );
  }
}

class FeedUploadStatusBanner extends StatelessWidget {
  const FeedUploadStatusBanner({
    super.key,
    required this.message,
    this.progress,
  });

  final String message;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress?.clamp(0.0, 1.0).toDouble();

    return Material(
      color: Colors.transparent,
      child: Container(
        key: const ValueKey('feed-status-banner-surface'),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.8),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
        ),
        child: Column(
          key: const ValueKey('feed-status-banner'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (clampedProgress != null)
              SizedBox(
                height: 2,
                child: LinearProgressIndicator(
                  value: clampedProgress,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
