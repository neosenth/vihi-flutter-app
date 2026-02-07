import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../shared/widgets/permission/permission_flow.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_progress_bar.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  bool _isLoading = false;

  Future<void> _completeOnboarding() async {
    await ref.read(onboardingProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go(AppRoutes.feed);
    }
  }

  Future<void> _skipPermission() async {
    await _completeOnboarding();
  }

  Future<void> _requestNotificationPermission() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final ctx = context;
    await PermissionService.requestPermission(
      ctx,
      kind: PermissionKind.notification,
      onGranted: () async {
        if (mounted) setState(() => _isLoading = false);
        await _completeOnboarding();
      },
      onDenied: () async {
        if (mounted) setState(() => _isLoading = false);
        await _completeOnboarding();
      },
    );
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
          ),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),
              // Progress bar
              const OnboardingProgressBar(
                currentStep: 3,
                totalSteps: 4,
              ),
              const Spacer(flex: 1),
              // Illustration
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.notification_copy,
                  size: 80,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              // Title
              Text(
                context.l10n.onboardingPermissionsTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              // Subtitle
              const Text(
                'Get notified when someone interacts with your content, follows you, or sends you a message.',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 2),
              // Allow button
              VihiButton(
                text: 'Enable Notifications',
                isLoading: _isLoading,
                onPressed: _requestNotificationPermission,
              ),
              const SizedBox(height: AppSpacing.md),
              // Skip button
              TextButton(
                onPressed: _isLoading ? null : _skipPermission,
                child: Text(
                  context.l10n.skip,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
