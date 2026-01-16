import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_progress_indicator.dart';
import '../providers/onboarding_provider.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  bool _showNotificationDialog = true;
  bool _showContactsDialog = false;

  Future<void> _requestNotificationPermission() async {
    await Permission.notification.request();
    setState(() {
      _showNotificationDialog = false;
      _showContactsDialog = true;
    });
  }

  Future<void> _requestContactsPermission() async {
    await Permission.contacts.request();
    _navigateToFollow();
  }

  void _skipNotification() {
    setState(() {
      _showNotificationDialog = false;
      _showContactsDialog = true;
    });
  }

  void _skipContacts() {
    _navigateToFollow();
  }

  void _navigateToFollow() {
    ref.read(onboardingProvider.notifier).skipPermissions();
    context.push(AppRoutes.onboardingFollow);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: VihiProgressIndicator(
          totalSteps: 5,
          currentStep: 3,
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Background content (blurred/dimmed when dialog is shown)
            Container(
              color: AppColors.background,
              child: Center(
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person_outline,
                      size: 48,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),

            // Permission dialogs
            if (_showNotificationDialog || _showContactsDialog)
              Container(
                color: Colors.black.withValues(alpha: 0.5),
              ),

            // Notification dialog
            if (_showNotificationDialog)
              Center(
                child: _PermissionDialog(
                  icon: Icons.notifications_outlined,
                  title: context.l10n.notificationPermission,
                  allowText: context.l10n.allowAll,
                  skipText: context.l10n.skip,
                  onAllow: _requestNotificationPermission,
                  onNotNow: _skipNotification,
                ),
              ),

            // Contacts dialog
            if (_showContactsDialog)
              Center(
                child: _PermissionDialog(
                  icon: Icons.contacts_outlined,
                  title: context.l10n.onboardingPermissionsTitle,
                  allowText: context.l10n.allowAll,
                  skipText: context.l10n.skip,
                  onAllow: _requestContactsPermission,
                  onNotNow: _skipContacts,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PermissionDialog extends StatelessWidget {
  final IconData icon;
  final String title;
  final String allowText;
  final String skipText;
  final VoidCallback onAllow;
  final VoidCallback onNotNow;

  const _PermissionDialog({
    required this.icon,
    required this.title,
    required this.allowText,
    required this.skipText,
    required this.onAllow,
    required this.onNotNow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.backgroundSecondary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 32,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: VihiButton(
                  text: allowText,
                  onPressed: onAllow,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: VihiButton(
                  text: skipText,
                  variant: VihiButtonVariant.outlined,
                  onPressed: onNotNow,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

