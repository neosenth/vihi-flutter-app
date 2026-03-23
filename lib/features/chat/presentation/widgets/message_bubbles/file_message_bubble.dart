import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../domain/entities/chat_message.dart';

class FileMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onTap;
  final VoidCallback? onRetry;

  const FileMessageBubble({
    super.key,
    required this.message,
    this.onTap,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final data = message.data;
    final metadata = message.mediaMetadata;
    final String name = metadata?['original_filename'] ?? 'File';
    final String size = _formatFileSize(metadata?['file_size']);
    final caption = message.text?.trim() ?? '';

    final uploading = data?['uploading'] == true;
    final uploadProgress = data?['uploadProgress'] as double?;
    final sendFailed = data?['sendFailed'] == true;
    final uploadFailed = data?['uploadFailed'] == true;
    final showRetry = sendFailed || uploadFailed;

    return VihiPressable(
      onTap: showRetry ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        width: 250,
        child: Stack(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Iconsax.document_copy,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (size.isNotEmpty)
                        Text(
                          size,
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 12,
                          ),
                        ),
                      if (caption.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          caption,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (uploading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: uploadProgress != null && uploadProgress > 0
                          ? Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: uploadProgress,
                                  strokeWidth: 2.5,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        AppColors.primary,
                                      ),
                                  backgroundColor: AppColors.primary.withValues(
                                    alpha: 0.2,
                                  ),
                                ),
                                Text(
                                  '${(uploadProgress * 100).toInt()}',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            )
                          : const CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              ),
            if (showRetry && onRetry != null)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: TextButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(
                        Icons.refresh,
                        color: Colors.black87,
                        size: 20,
                      ),
                      label: Text(
                        uploadFailed ? 'Retry upload' : 'Retry send',
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatFileSize(String? rawBytes) {
    final bytes = int.tryParse(rawBytes ?? '');
    if (bytes == null || bytes <= 0) return '';
    const units = ['B', 'KB', 'MB', 'GB'];
    double value = bytes.toDouble();
    var unitIndex = 0;
    while (value >= 1024 && unitIndex < units.length - 1) {
      value /= 1024;
      unitIndex++;
    }
    final decimals = value >= 10 || unitIndex == 0 ? 0 : 1;
    return '${value.toStringAsFixed(decimals)} ${units[unitIndex]}';
  }
}
