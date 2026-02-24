import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/dialogs/app_alert_dialog.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_copy,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.go(AppRoutes.profile),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.settings,
          style: const TextStyle(
            fontSize: 18,
            fontFamily: AppTypography.headingFontFamily,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.pagePaddingVertical,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search bar
              Container(
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: const Color(0xFFF1F3F5),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.search,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const Icon(
                      Iconsax.search_normal_copy,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Account
              _SettingsSectionTitle(context.l10n.account),
              const SizedBox(height: AppSpacing.sm),
              _SettingsRow(
                icon: Iconsax.clock_copy,
                title: context.l10n.jobHistory,
                onTap: () => context.push(AppRoutes.jobHistory),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Iconsax.wallet_copy,
                title: context.l10n.bidHistory,
                onTap: () => context.push(AppRoutes.bidHistory),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Iconsax.star_copy,
                title: context.l10n.ratingsAndReviews,
                onTap: () => context.push(AppRoutes.ratingsReviews),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Iconsax.forbidden_2_copy,
                title: context.l10n.blockedAccounts,
                onTap: () => context.push(AppRoutes.blockedAccounts),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Preferences
              _SettingsSectionTitle(context.l10n.preferences),
              const SizedBox(height: AppSpacing.sm),
              _SettingsRow(
                icon: Iconsax.notification_copy,
                title: context.l10n.notificationSettings,
                onTap: () => context.push(AppRoutes.notifications),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Iconsax.language_circle_copy,
                title: context.l10n.language,
                subtitle: 'English',
                onTap: () => context.push(AppRoutes.appLanguage),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Iconsax.location_copy,
                title: context.l10n.locationSettings,
                onTap: () => context.push(AppRoutes.location),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              Consumer(
                builder: (context, ref, _) {
                  final sizeAsync = ref.watch(appMediaCacheSizeProvider);
                  final subtitle = sizeAsync.when(
                    data: (bytes) => _formatCacheSize(bytes),
                    loading: () => null,
                    error: (_, __) => null,
                  );
                  return _SettingsRow(
                    icon: Iconsax.trash_copy,
                    title: context.l10n.clearCache,
                    subtitle: subtitle,
                    onTap: () async {
                      await AppMediaCacheManager.instance.emptyCache();
                      ref.invalidate(appMediaCacheSizeProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.l10n.cacheCleared)),
                        );
                      }
                    },
                  );
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Support
              _SettingsSectionTitle(context.l10n.support),
              const SizedBox(height: AppSpacing.sm),
              _SettingsRow(
                icon: Iconsax.info_circle_copy,
                title: context.l10n.helpSupport,
                onTap: () => context.push(AppRoutes.helpAndSupport),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Iconsax.danger_copy,
                title: context.l10n.reportProblem,
                onTap: () => context.push(AppRoutes.reportProblem),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Iconsax.shield_tick_copy,
                title: context.l10n.termsAndPrivacyPolicy,
                onTap: () => context.push(AppRoutes.termsAndPrivacy),
              ),

              const SizedBox(height: AppSpacing.lg),

              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              const SizedBox(height: AppSpacing.sm),

              // Logout
              _SettingsRow(
                icon: Iconsax.logout_copy,
                title: context.l10n.logout,
                textColor: AppColors.error,
                showChevron: false,
                onTap: () async {
                  await AppAlertDialog.show(
                    context,
                    title: context.l10n.logoutConfirmTitle,
                    message: context.l10n.logoutConfirmMessage,
                    confirmLabel: context.l10n.logout,
                    cancelLabel: context.l10n.cancel,
                    isDestructive: true,
                    onConfirm: () async {
                      await ref.read(authRepositoryProvider).logout();
                      ref.read(authStateProvider.notifier).logout();
                      if (context.mounted) {
                        context.go(AppRoutes.splash);
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _formatCacheSize(int bytes) {
  if (bytes <= 0) return null;
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

class _SettingsSectionTitle extends StatelessWidget {
  final String text;

  const _SettingsSectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontFamily: AppTypography.headingFontFamily,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? textColor;
  final bool showChevron;

  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.textColor,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = textColor ?? AppColors.textPrimary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: effectiveColor, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: AppTypography.bodyFontFamily,
                      color: effectiveColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: AppTypography.bodyFontFamily,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showChevron)
              const Icon(
                Iconsax.arrow_right_copy,
                color: AppColors.iconSecondary,
              ),
          ],
        ),
      ),
    );
  }
}
