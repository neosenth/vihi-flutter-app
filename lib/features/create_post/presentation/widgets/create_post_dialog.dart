import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/permission_service.dart';
import '../providers/video_post_provider.dart';
import '../providers/post_location_capture_provider.dart';
import '../../domain/entities/create_post_flow.dart';

class CreatePostDialog extends StatelessWidget {
  const CreatePostDialog({super.key});

  static Future<bool> _ensureLocationPermission(BuildContext context) async {
    final l10n = context.l10n;
    final current = await PermissionService.getStatus(
      AppPermissionKind.location,
    );
    if (!context.mounted) return false;
    if (current.hasAccess) {
      return true;
    }

    final outcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.location,
    );
    if (outcome == PermissionRequestOutcome.granted) {
      return true;
    }

    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.createPostLocationPermissionRequiredMessage)),
    );
    return false;
  }

  static Future<void> show(BuildContext context) async {
    final locationGranted = await _ensureLocationPermission(context);
    if (!locationGranted || !context.mounted) {
      return;
    }

    final container = ProviderScope.containerOf(context, listen: false);
    unawaited(
      container.read(postLocationCaptureProvider.notifier).startSession(),
    );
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
      final flowKind = PostFlowKind.fromIsJob(isTask);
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
                icon: Iconsax.bag_2,
                iconColor: AppColors.primary,
                iconBgColor: AppColors.primary.withValues(alpha: 0.2),
                title: l10n.createPostJobOptionTitle,
                subtitle: l10n.createPostJobOptionSubtitle,
                onTap: () => _handlePostSelection(context, true),
              ),
              const SizedBox(height: 24),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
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
      ),
    );
  }
}
