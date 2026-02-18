import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/constants/app_colors.dart';

class ChatInputField extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onSendMessage;
  final VoidCallback onToggleAttachments;
  final VoidCallback onCameraTap;
  final bool isTyping;
  final bool showAttachments;
  final VoidCallback? onTap;

  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSendMessage,
    required this.onToggleAttachments,
    required this.onCameraTap,
    required this.isTyping,
    required this.showAttachments,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(color: Color(0xFFF4F4F4)),
      child: Row(
        children: [
          // Attachment Icon
          GestureDetector(
            onTap: onToggleAttachments,
            child: Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(8),
              child: Transform.rotate(
                angle: -0.7854, // -45 degrees in radians
                child: Icon(
                  Iconsax.paperclip_2_copy,
                  color: showAttachments
                      ? AppColors.primary
                      : const Color(0xFF292D32),
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Text Input
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE0E0E0)),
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
                    horizontal: 12,
                    vertical: 8,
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
                onTap: onTap,
              ),
            ),
          ),

          const SizedBox(width: 4),

          if (isTyping) ...[
            // Orange Send Button when typing
            GestureDetector(
              onTap: () => onSendMessage(controller.text),
              child: Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Transform.rotate(
                  angle: 0.7854,
                  child: const Icon(
                    Iconsax.send_2_copy,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
          ] else ...[
            // Camera Icon
            GestureDetector(
              onTap: onCameraTap,
              child: Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(6),
                alignment: Alignment.center,
                child: const Icon(
                  Iconsax.camera_copy,
                  color: Color(0xFF292D32),
                  size: 32,
                ),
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
      padding: const EdgeInsets.symmetric(horizontal: 37, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(
          0xFFF4F4F4,
        ), // Updated background color to match Figma
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildAttachmentOption(
            icon: Iconsax.gallery,
            color: AppColors.success,
            label: 'Gallery',
            onTap: () {
              debugPrint('[AttachmentMenu] Gallery item tapped');
              onGalleryTap();
            },
          ),
          _buildAttachmentOption(
            icon: Iconsax.camera,
            color: AppColors.iconSecondary,
            label: 'Camera',
            onTap: onCameraTap,
          ),
          _buildAttachmentOption(
            icon: Iconsax.location,
            color: const Color(0xFF09CE9C),
            label: 'Location',
            onTap: onLocationTap,
          ),
          _buildAttachmentOption(
            icon: Iconsax.document,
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(100),
              // border: Border.all(color: AppColors.border), // Removed to match screenshot which shows no border
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),

                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: color,
              size: 36,
            ), // Updated icon size to 36
          ),
          const SizedBox(height: 10),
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
