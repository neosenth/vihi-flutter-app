import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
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
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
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
          const SizedBox(width: 8),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: showAttachments
                      ? AppColors.primary.withValues(alpha: 0.22)
                      : const Color(0xFFE4E4E4),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x07000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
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
                  hintText: context.l10n.typeMessageHint,
                  hintStyle: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 28,
                  ),
                  suffixIcon: AnimatedOpacity(
                    duration: const Duration(milliseconds: 160),
                    opacity: isTyping ? 0 : 1,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(
                        Iconsax.send_2_copy,
                        color: AppColors.textTertiary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                onSubmitted: onSendMessage,
                onTap: onTap,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 36,
            height: 36,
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
                        size: 34,
                        child: Transform.rotate(
                          angle: 0.7854,
                          child: const Icon(
                            Iconsax.send_2_copy,
                            color: Colors.white,
                            size: 20,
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
              label: context.l10n.gallery,
              onTap: onGalleryTap,
            ),
          ),
          Expanded(
            child: _AttachmentOptionButton(
              icon: Iconsax.camera,
              color: AppColors.iconSecondary,
              label: context.l10n.camera,
              onTap: onCameraTap,
            ),
          ),
          Expanded(
            child: _AttachmentOptionButton(
              icon: Iconsax.location,
              color: const Color(0xFF09CE9C),
              label: context.l10n.location,
              onTap: onLocationTap,
            ),
          ),
          Expanded(
            child: _AttachmentOptionButton(
              icon: Iconsax.document,
              color: AppColors.info,
              label: context.l10n.file,
              onTap: onFileTap,
            ),
          ),
        ],
      ),
    );
  }
}

class ChatBlockedActionBar extends StatelessWidget {
  const ChatBlockedActionBar({
    super.key,
    required this.deleteLabel,
    required this.unblockLabel,
    required this.onDeleteChat,
    required this.onUnblock,
  });

  final String deleteLabel;
  final String unblockLabel;
  final VoidCallback onDeleteChat;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE9ECEF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _BlockedActionButton(
              icon: Iconsax.trash_copy,
              color: AppColors.error,
              label: deleteLabel,
              onTap: onDeleteChat,
            ),
          ),
          Container(width: 1, height: 38, color: const Color(0xFFE9ECEF)),
          Expanded(
            child: _BlockedActionButton(
              icon: Icons.block,
              color: AppColors.success,
              label: unblockLabel,
              onTap: onUnblock,
            ),
          ),
        ],
      ),
    );
  }
}

class ChatBlockedNotice extends StatelessWidget {
  const ChatBlockedNotice({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3ED),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Iconsax.info_circle_copy,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ],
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

class _BlockedActionButton extends StatelessWidget {
  const _BlockedActionButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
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
      size: 36,
      child: AnimatedRotation(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        turns: turns,
        child: Icon(icon, color: iconColor, size: 25),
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
