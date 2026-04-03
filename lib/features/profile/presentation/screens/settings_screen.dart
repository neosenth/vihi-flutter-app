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
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../../presence/presentation/providers/global_presence_providers.dart';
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
    final appVersion = _displayAppVersion(
      ref.watch(appVersionProvider).asData?.value,
    );
    final activityStatusState = ref.watch(activityStatusSettingsProvider);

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
          style: TextStyle(
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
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
                    label: l10n.gigHistory,
                    onTap: () => context.push(AppRoutes.gigHistory),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.money_3_copy,
                    label: l10n.quoteHistory,
                    onTap: () => context.push(AppRoutes.quoteHistory),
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
                    onTap: () => context.push(AppRoutes.notificationSettings),
                  ),
                  const _RowDivider(),
                  _SettingsSwitchRow(
                    icon: Icons.visibility_outlined,
                    label: 'Show Activity Status',
                    subtitle:
                        'Only mutual followers can see when you are online.',
                    value: activityStatusState.showActivityStatus,
                    isLoading:
                        activityStatusState.isLoading ||
                        activityStatusState.isSaving,
                    onChanged: (value) async {
                      final error = await ref
                          .read(activityStatusSettingsProvider.notifier)
                          .setShowActivityStatus(value);
                      if (error != null && context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(error)));
                      }
                    },
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.global_copy,
                    label: l10n.language,
                    trailingText: currentLanguage,
                    onTap: () => context.push(AppRoutes.appLanguage),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Icons.system_update_alt_rounded,
                    label: l10n.appUpdate,
                    trailingText: appVersion,
                    onTap: () => context.push(AppRoutes.appUpdate),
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
                    barrierDismissible: false,
                    builder: (dialogContext) {
                      return _LogoutConfirmationDialog(
                        onConfirm: () async {
                          await ref
                              .read(sessionTeardownProvider.notifier)
                              .logout(reason: LogoutReason.userInitiated);
                        },
                      );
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

String? _displayAppVersion(String? version) {
  if (version == null) return null;
  final trimmed = version.trim();
  if (trimmed.isEmpty) return null;
  final displayVersion = trimmed.split('+').first.trim();
  return displayVersion.isEmpty ? null : displayVersion;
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
        style: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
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
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF1F2121),
                  ),
                ),
              ),
              if (trailingText != null) ...[
                Text(
                  trailingText!,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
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

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.isLoading,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final bool isLoading;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.iconPrimary, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch.adaptive(
            value: value,
            onChanged: isLoading ? null : onChanged,
            activeTrackColor: AppColors.primary,
            activeThumbColor: Colors.white,
          ),
        ],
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
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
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
    var didComplete = false;
    try {
      await widget.onConfirm();
      didComplete = true;
    } finally {
      if (mounted && !didComplete) {
        setState(() => _loading = false);
      }
    }
    if (!mounted) return;
    if (didComplete) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PopScope(
      canPop: false,
      child: Dialog(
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
                      style: TextStyle(
                        color: Colors.black,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.titleLarge?.fontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.logoutConfirmMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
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
            ],
          ),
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
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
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
