import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/legal_strings.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../features/auth/data/repositories/auth_repository.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../providers/app_version_provider.dart';

extension _L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currentLocale = ref.watch(currentLocaleProvider);
    final currentLanguage = getLanguageByCode(
      currentLocale.languageCode,
    ).displayName;
    final appVersion = ref.watch(appVersionProvider).asData?.value;

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.iconPrimary,
          ),
          onPressed: () => context.go(AppRoutes.profile),
        ),
        centerTitle: true,
        title: Text(
          l10n.settings, // "Settings"
          style: const TextStyle(
            fontFamily: 'Nunito Sans',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(title: l10n.account),
              SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
                  _SettingsRow(
                    icon: Iconsax.clock_copy,
                    label: l10n.jobHistory,
                    onTap: () => context.push(AppRoutes.jobHistory),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.money_3_copy,
                    label: l10n.bidHistory,
                    onTap: () => context.push(AppRoutes.bidHistory),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.star_1_copy,
                    label: l10n.ratingsAndReviews,
                    onTap: () => context.push(AppRoutes.ratingsReviews),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.close_circle_copy,
                    label: l10n.blockedAccounts,
                    onTap: () => context.push(AppRoutes.blockedAccounts),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.preferences),
              SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
                  _SettingsRow(
                    icon: Iconsax.notification_copy,
                    label: l10n.notificationSettings,
                    onTap: () => context.push(AppRoutes.notifications),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.global_copy,
                    label: l10n.language,
                    trailingText: currentLanguage,
                    onTap: () => context.push(AppRoutes.appLanguage),
                  ),
                  // NOTE: Location Settings intentionally omitted as requested.
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.support),
              SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
                  _SettingsRow(
                    icon: Iconsax.message_question_copy,
                    label: l10n.helpSupport,
                    onTap: () => context.push(AppRoutes.helpAndSupport),
                  ),
                  const _RowDivider(),
                  // Report Problem intentionally omitted.
                  _SettingsRow(
                    icon: Iconsax.document_text_copy,
                    label: LegalStrings.termsAndPrivacyTitle,
                    onTap: () => context.push(AppRoutes.termsAndPrivacy),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              _LogoutCard(
                label: l10n.logout,
                onTap: () async {
                  await showDialog<void>(
                    context: context,
                    barrierDismissible: true,
                    builder: (dialogContext) {
                      return _LogoutConfirmationDialog(
                        onConfirm: () async {
                          final authRepo = ref.read(authRepositoryProvider);
                          final result = await authRepo.logout();
                          if (!result.isSuccess && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result.error ?? l10n.errorGeneric,
                                ),
                              ),
                            );
                          }
                          await ref.read(authStateProvider.notifier).logout();
                          if (context.mounted) {
                            context.go(AppRoutes.phone);
                          }
                        },
                      );
                    },
                  );
                },
              ),
              if (appVersion != null && appVersion.isNotEmpty) ...[
                SizedBox(height: AppSpacing.lg),
                _AppVersionText(text: appVersion),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 0),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Nunito Sans',
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: Color(0xFF49454F),
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      margin: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(color: Color(0xFFE9ECEF), thickness: 1, height: 1),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    this.trailingText,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? trailingText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.zero,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3ED),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(2),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Nunito Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF1F2121),
                  ),
                ),
              ),
              if (trailingText != null) ...[
                Text(
                  trailingText!,
                  style: const TextStyle(
                    fontFamily: 'Nunito Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(width: AppSpacing.xs),
              ],
              const Icon(
                Iconsax.arrow_right_3_copy,
                size: 18,
                color: AppColors.iconSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutCard extends StatelessWidget {
  const _LogoutCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3ED),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(
                    Iconsax.logout_copy,
                    size: 18,
                    color: Color(0xFFDC3545),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Nunito Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFDC3545),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppVersionText extends StatelessWidget {
  const _AppVersionText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Nunito Sans',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _LogoutConfirmationDialog extends StatefulWidget {
  const _LogoutConfirmationDialog({required this.onConfirm});

  final Future<void> Function() onConfirm;

  @override
  State<_LogoutConfirmationDialog> createState() =>
      _LogoutConfirmationDialogState();
}

class _LogoutConfirmationDialogState extends State<_LogoutConfirmationDialog> {
  bool _loading = false;

  Future<void> _handleConfirm() async {
    if (_loading) return;
    setState(() => _loading = true);
    await widget.onConfirm();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.25),
              offset: Offset(0, 0),
              blurRadius: 10,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.logoutConfirmTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.black,
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.logoutConfirmMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.black,
                      fontFamily: 'Nunito Sans',
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _DialogPillButton(
                  label: l10n.cancel,
                  textColor: const Color(0xFF495057),
                  bgColor: AppColors.backgroundSecondary,
                  icon: Iconsax.close_circle_copy,
                  onTap: _loading ? null : () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 13),
                _DialogPillButton(
                  label: l10n.logout,
                  textColor: const Color(0xFFDC3545),
                  bgColor: const Color(0xFFFFE5E5),
                  icon: Iconsax.logout_copy,
                  onTap: _loading ? null : _handleConfirm,
                ),
              ],
            ),
            if (_loading) ...[
              const SizedBox(height: 16),
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DialogPillButton extends StatelessWidget {
  const _DialogPillButton({
    required this.label,
    required this.textColor,
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Color textColor;
  final Color bgColor;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: textColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontFamily: 'Nunito Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
