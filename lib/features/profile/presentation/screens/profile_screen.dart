import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/persistent_bottom_nav_bar.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.profileOwn),
        ),
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Poppins',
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
                  children: const [
                    Expanded(
                      child: Text(
                        'Search',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.search,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Account
              const _SettingsSectionTitle('Account'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsRow(
                icon: Icons.history,
                title: 'Job History',
                onTap: () => context.push(AppRoutes.jobHistory),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Bid History',
                onTap: () => context.push(AppRoutes.bidHistory),
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Icons.star_border,
                title: 'Ratings & Reviews',
                onTap: () {},
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Icons.block,
                title: 'Blocked Accounts',
                onTap: () => context.push(AppRoutes.blockedAccounts),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Preferences
              const _SettingsSectionTitle('Preferences'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsRow(
                icon: Icons.notifications_none,
                title: 'Notification Settings',
                onTap: () {},
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Icons.language,
                title: 'Language',
                subtitle: 'English',
                onTap: () {},
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Icons.location_on_outlined,
                title: 'Location Settings',
                onTap: () {},
              ),

              const SizedBox(height: AppSpacing.lg),

              // Support
              const _SettingsSectionTitle('Support'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsRow(
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () {},
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Icons.report_problem_outlined,
                title: 'Report Problem',
                onTap: () {},
              ),
              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              _SettingsRow(
                icon: Icons.privacy_tip_outlined,
                title: 'Terms & Privacy Policy',
                onTap: () {},
              ),

              const SizedBox(height: AppSpacing.lg),

              const Divider(height: 1, color: Color(0xFFDEE2E6)),
              const SizedBox(height: AppSpacing.sm),

              // Logout
              _SettingsRow(
                icon: Icons.logout,
                title: 'Log out',
                textColor: AppColors.error,
                showChevron: false,
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(context.l10n.logoutConfirmTitle),
                      content: Text(context.l10n.logoutConfirmMessage),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, false),
                          child: Text(context.l10n.cancel),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, true),
                          child: Text(
                            context.l10n.logout,
                            style: const TextStyle(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    await ref.read(authRepositoryProvider).logout();
                    ref.read(authStateProvider.notifier).logout();
                    if (context.mounted) {
                      context.go(AppRoutes.splash);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const PersistentBottomNavBar(
        currentIndex: 4, // Profile tab
      ),
    );
  }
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
        fontFamily: 'Nunito Sans',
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
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 10,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: effectiveColor,
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Nunito Sans',
                      color: effectiveColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'Nunito Sans',
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showChevron)
              const Icon(
                Icons.chevron_right,
                color: AppColors.iconSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

