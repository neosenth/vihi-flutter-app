import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _ComposerFlatIconButton(
            onTap: onToggleAttachments,
            icon: Iconsax.paperclip_2_copy,
            iconColor: showAttachments
                ? AppColors.primary
                : const Color(0xFF292D32),
            turns: showAttachments ? -0.05 : -0.125,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 48),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: showAttachments
                      ? AppColors.primary.withValues(alpha: 0.22)
                      : const Color(0xFFE7E2D9),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                maxLength: 4000,
                textCapitalization: TextCapitalization.sentences,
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
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 32,
                  ),
                  suffixIcon: AnimatedOpacity(
                    duration: const Duration(milliseconds: 160),
                    opacity: isTyping ? 0 : 1,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: Icon(
                        Iconsax.send_2_copy,
                        color: AppColors.textTertiary,
                        size: 21,
                      ),
                    ),
                  ),
                ),
                onSubmitted: onSendMessage,
                onTap: onTap,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final curved = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  );
                  return ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1).animate(curved),
                    child: FadeTransition(opacity: curved, child: child),
                  );
                },
                child: isTyping
                    ? _ComposerActionButton(
                        key: const ValueKey('send_button'),
                        onTap: () => onSendMessage(controller.text),
                        backgroundColor: AppColors.primary,
                        borderColor: AppColors.primary,
                        size: 38,
                        child: Transform.rotate(
                          angle: 0.7854,
                          child: const Icon(
                            Iconsax.send_2_copy,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      )
                    : _ComposerFlatIconButton(
                        key: const ValueKey('camera_button'),
                        onTap: onCameraTap,
                        icon: Iconsax.camera_copy,
                        iconColor: const Color(0xFF292D32),
                      ),
              ),
            ),
          ),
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
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F4EE),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFE6DED2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _AttachmentOptionButton(
              icon: Iconsax.gallery,
              color: AppColors.success,
              label: 'Gallery',
              onTap: onGalleryTap,
            ),
          ),
          Expanded(
            child: _AttachmentOptionButton(
              icon: Iconsax.camera,
              color: AppColors.iconSecondary,
              label: 'Camera',
              onTap: onCameraTap,
            ),
          ),
          Expanded(
            child: _AttachmentOptionButton(
              icon: Iconsax.location,
              color: const Color(0xFF09CE9C),
              label: 'Location',
              onTap: onLocationTap,
            ),
          ),
          Expanded(
            child: _AttachmentOptionButton(
              icon: Iconsax.document,
              color: AppColors.info,
              label: 'File',
              onTap: onFileTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComposerActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final double size;

  const _ComposerActionButton({
    super.key,
    required this.onTap,
    required this.child,
    required this.backgroundColor,
    required this.borderColor,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return VihiIconPressable(
      onTap: onTap,
      size: size,
      color: backgroundColor,
      customBorder: CircleBorder(side: BorderSide(color: borderColor)),
      child: child,
    );
  }
}

class _ComposerFlatIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final Color iconColor;
  final double turns;

  const _ComposerFlatIconButton({
    super.key,
    required this.onTap,
    required this.icon,
    required this.iconColor,
    this.turns = 0,
  });

  @override
  Widget build(BuildContext context) {
    return VihiIconPressable(
      onTap: onTap,
      size: 40,
      child: AnimatedRotation(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        turns: turns,
        child: Icon(icon, color: iconColor, size: 28),
      ),
    );
  }
}

class _AttachmentOptionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _AttachmentOptionButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.14)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0E000000),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
