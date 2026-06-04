import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../providers/video_post_provider.dart';
import '../../domain/entities/create_post_flow.dart';

class CreatePostDialog extends StatelessWidget {
  const CreatePostDialog({super.key});

  static Future<void> show(BuildContext context) async {
    if (!context.mounted) return;

    final container = ProviderScope.containerOf(context, listen: false);
    final isPostInProgress = container.read(videoPostProvider).isPostInProgress;
    if (isPostInProgress) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.createPostInProgressMessage)),
        );
      }
      return;
    }

    final result = await showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => const CreatePostDialog(),
    );

    if (context.mounted && result is Map) {
      final lockNow = ProviderScope.containerOf(
        context,
        listen: false,
      ).read(videoPostProvider).isPostInProgress;
      if (lockNow) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.createPostInProgressMessage)),
        );
        return;
      }
      final isTask = result['isTask'] ?? false;
      final flowKind = PostFlowKind.fromIsGig(isTask);
      context.push(
        AppRoutes.addPost,
        extra: AddPostRouteArgs(isPicker: true, flowKind: flowKind),
      );
    }
  }

  Future<void> _handlePostSelection(BuildContext context, bool isTask) async {
    if (context.mounted) {
      Navigator.pop(context, {'isTask': isTask});
    }
  }

  Future<void> _showHelp(BuildContext context) async {
    final l10n = context.l10n;
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => AlertDialog(
        title: Text(l10n.createPostHelpTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HelpRow(
              icon: Iconsax.video_copy,
              color: Colors.blue,
              title: l10n.createPostHelpShareVideoTitle,
              body: l10n.createPostHelpShareVideoBody,
            ),
            const SizedBox(height: 18),
            _HelpRow(
              icon: Iconsax.briefcase_copy,
              color: AppColors.primary,
              title: l10n.createPostHelpRequestHelpTitle,
              body: l10n.createPostHelpRequestHelpBody,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.createPostDialogTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 24),
              _buildOption(
                icon: Iconsax.video_copy,
                iconColor: Colors.blue,
                iconBgColor: Colors.blue.withValues(alpha: 0.2),
                title: l10n.createPostNormalOptionTitle,
                subtitle: l10n.createPostNormalOptionSubtitle,
                onTap: () => _handlePostSelection(context, false),
              ),
              const SizedBox(height: 16),
              _buildOption(
                icon: Iconsax.briefcase_copy,
                iconColor: AppColors.primary,
                iconBgColor: AppColors.primary.withValues(alpha: 0.2),
                title: l10n.createPostGigOptionTitle,
                subtitle: l10n.createPostGigOptionSubtitle,
                onTap: () => _handlePostSelection(context, true),
              ),
              const SizedBox(height: 18),
              TextButton.icon(
                onPressed: () => _showHelp(context),
                icon: const Icon(Iconsax.info_circle_copy, size: 18),
                label: Text(l10n.createPostHelpMeChoose),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  l10n.cancel,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return VihiPressable(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Iconsax.play_copy, color: AppColors.primary, size: 24),
        ],
      ),
    );
  }
}

class _HelpRow extends StatelessWidget {
  const _HelpRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: TextStyle(color: Colors.grey.shade700, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
