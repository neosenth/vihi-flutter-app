import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../../app.dart';
import '../../../../../core/theme/vihi_colors.dart';
import '../../../../../shared/widgets/skeletons.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../domain/entities/chat_message.dart';

class ImageMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onTap;
  final VoidCallback? onRetry;

  const ImageMessageBubble({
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
    final String? thumb = data?['thumbnail'];
    final caption = message.text?.trim() ?? '';

    if (path == null || path.isEmpty) {
      return Text(context.l10n.errorNoImagePath);
    }

    // In chat list we prefer thumbnail (faster scrolling + smaller downloads).
    final display = (thumb != null && thumb.isNotEmpty) ? thumb : path;
    final isUrl =
        display.startsWith('http://') || display.startsWith('https://');
    final child = isUrl
        ? VihiImage(
            url: display,
            width: 240,
            height: 320,
            fit: BoxFit.cover,
            placeholder: (_, _) => const SizedBox(
              width: 240,
              height: 320,
              child: VihiSkeletonGroup(
                child: VihiSkeleton(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
              ),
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
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox(
                                width: 28,
                                height: 28,
                                child:
                                    uploadProgress != null && uploadProgress > 0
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
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              colors.primary,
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
                                      uploadFailed
                                          ? 'Retry upload'
                                          : 'Retry send',
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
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
                    color: message.isMe ? colors.onGold : colors.textPrimary,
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
}
