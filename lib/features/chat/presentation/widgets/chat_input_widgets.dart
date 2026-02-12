import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class ChatInputField extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onSendMessage;
  final VoidCallback onToggleAttachments;
  final VoidCallback onCameraTap;
  final bool isTyping;
  final bool showAttachments;

  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSendMessage,
    required this.onToggleAttachments,
    required this.onCameraTap,
    required this.isTyping,
    required this.showAttachments,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: const BoxDecoration(color: AppColors.surface),
      child: Row(
        children: [
          // Attachment Icon
          GestureDetector(
            onTap: onToggleAttachments,
            child: Icon(
              Iconsax.attach_circle_copy,
              color: showAttachments
                  ? AppColors.primary
                  : AppColors.textPrimary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Text Input
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: controller,
                maxLength: 4000,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'Type a message...',
                  hintStyle: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  suffixIcon: !isTyping
                      ? const Icon(
                          Iconsax.send_2_copy,
                          color: AppColors.textTertiary,
                          size: 20,
                        )
                      : null,
                ),
                onSubmitted: onSendMessage,
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          if (isTyping) ...[
            // Orange Send Button when typing
            GestureDetector(
              onTap: () => onSendMessage(controller.text),
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.send_2_copy,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ] else ...[
            // Camera Icon
            GestureDetector(
              onTap: onCameraTap,
              child: const Icon(
                Iconsax.camera_copy,
                color: AppColors.textPrimary,
                size: 24,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AttachmentMenu extends StatelessWidget {
  final VoidCallback onGalleryTap;
  final VoidCallback onCameraTap;
  final VoidCallback onLocationTap;
  final VoidCallback onFileTap;

  const AttachmentMenu({
    super.key,
    required this.onGalleryTap,
    required this.onCameraTap,
    required this.onLocationTap,
    required this.onFileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusLg),
        ),
        border: const Border(
          top: BorderSide(color: AppColors.border),
          left: BorderSide(color: AppColors.border),
          right: BorderSide(color: AppColors.border),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildAttachmentOption(
            icon: Iconsax.gallery_copy,
            color: AppColors.success,
            label: 'Gallery',
            onTap: () {
              debugPrint('[AttachmentMenu] Gallery item tapped');
              onGalleryTap();
            },
          ),
          _buildAttachmentOption(
            icon: Iconsax.camera_copy,
            color: AppColors.iconSecondary,
            label: 'Camera',
            onTap: onCameraTap,
          ),
          _buildAttachmentOption(
            icon: Iconsax.location_copy,
            color: AppColors.success,
            label: 'Location',
            onTap: onLocationTap,
          ),
          _buildAttachmentOption(
            icon: Iconsax.document_copy,
            color: AppColors.info,
            label: 'File',
            onTap: onFileTap,
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
