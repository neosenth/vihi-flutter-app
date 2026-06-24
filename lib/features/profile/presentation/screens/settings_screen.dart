import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../first_use_assistance/presentation/providers/first_use_assistance_provider.dart';
import '../providers/app_version_provider.dart';
import 'ratings_reviews_screen.dart';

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
      canonicalLocaleTag(currentLocale),
    ).displayName;
    final appVersion = _displayAppVersion(
      ref.watch(appVersionProvider).asData?.value,
    );
    final currentUserId =
        ref.watch(authStateProvider).value?.user?.id.trim() ?? '';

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
        title: Text(l10n.settings), // "Settings"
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
              const _ModeSwitchCard(),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.account),
              SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
                  _SettingsRow(
                    icon: Iconsax.star_1_copy,
                    label: l10n.ratingsAndReviews,
                    onTap: () => context.push(
                      AppRoutes.ratingsReviews,
                      extra: RatingsReviewsRouteArgs(
                        userId: currentUserId,
                        returnTo: RatingsReviewsReturnTo.settings,
                      ),
                    ),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Icons.verified_user_outlined,
                    label: l10n.identityVerificationTitle,
                    onTap: () => context.push(AppRoutes.identityVerification),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.close_circle_copy,
                    label: l10n.blockedAccounts,
                    onTap: () => context.push(AppRoutes.blockedAccounts),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.trash_copy,
                    label: l10n.deleteAccountMenuTitle,
                    onTap: () => context.push(AppRoutes.deleteAccount),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.preferences),
              SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
                  _SettingsRow(
                    icon: Icons.privacy_tip_outlined,
                    label: l10n.privacy,
                    onTap: () => context.push(AppRoutes.privacy),
                  ),
                  const _RowDivider(),
                  _SettingsRow(
                    icon: Iconsax.notification_copy,
                    label: l10n.notification,
                    onTap: () => context.push(AppRoutes.notificationSettings),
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
                    label: l10n.termsPrivacyMenuTitle,
                    onTap: () => context.push(AppRoutes.termsAndPrivacy),
                  ),
                ],
              ),
              if (kDebugMode) ...[
                SizedBox(height: AppSpacing.xl),
                _SectionHeader(title: l10n.developerSettingsSectionTitle),
                SizedBox(height: AppSpacing.sm),
                _SettingsCard(
                  children: [
                    _SettingsRow(
                      icon: Icons.restart_alt_rounded,
                      label: l10n.restartOnboardingFlow,
                      onTap: () => _restartOnboardingFlow(context, ref),
                    ),
                  ],
                ),
              ],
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

/// "Working as" — the deliberate, visible client ⇆ provider mode switch (§5A.3).
/// Live providers get a segmented toggle; everyone else gets a become-a-provider
/// entry. Switching mode returns to the (now role-aware) home.
class _ModeSwitchCard extends ConsumerWidget {
  const _ModeSwitchCard();

  Future<void> _switch(
    BuildContext context,
    WidgetRef ref,
    AppMode mode,
  ) async {
    await ref.read(appModeProvider.notifier).setMode(mode);
    if (!context.mounted) return;
    context.go(AppRoutes.feed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isLiveProvider = ref.watch(isLiveProviderProvider);

    if (!isLiveProvider) {
      return _SettingsCard(
        children: [
          _SettingsRow(
            icon: Iconsax.briefcase_copy,
            label: l10n.becomeProviderTitle,
            onTap: () => context.push(AppRoutes.becomeProvider),
          ),
        ],
      );
    }

    final mode = ref.watch(effectiveAppModeProvider);
    return _SettingsCard(
      children: [
        Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.modeSwitchSectionTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.modeSwitchSubtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _ModeSegment(
                      icon: Iconsax.user_copy,
                      label: l10n.modeClient,
                      selected: mode == AppMode.client,
                      onTap: mode == AppMode.client
                          ? null
                          : () => _switch(context, ref, AppMode.client),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ModeSegment(
                      icon: Iconsax.briefcase_copy,
                      label: l10n.modeProvider,
                      selected: mode == AppMode.provider,
                      onTap: mode == AppMode.provider
                          ? null
                          : () => _switch(context, ref, AppMode.provider),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeSegment extends StatelessWidget {
  const _ModeSegment({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.12)
          : AppColors.backgroundSecondary,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _restartOnboardingFlow(BuildContext context, WidgetRef ref) async {
  if (!kDebugMode) return;
  HapticFeedback.selectionClick();
  await ref.read(firstUseAssistanceProvider.notifier).resetForDebug();
  if (!context.mounted) return;
  context.go(AppRoutes.firstUse);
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
    return VihiPressable(
      color: Colors.white,
      borderRadius: BorderRadius.zero,
      onTap: onTap,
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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1F2121),
              ),
            ),
          ),
          if (trailingText != null) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 96),
              child: Text(
                trailingText!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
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
      child: VihiPressable(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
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
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Color(0xFFDC3545),
              ),
            ),
          ],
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
              Wrap(
                alignment: WrapAlignment.center,
                runAlignment: WrapAlignment.center,
                spacing: 13,
                runSpacing: 10,
                children: [
                  _DialogPillButton(
                    label: l10n.cancel,
                    textColor: const Color(0xFF495057),
                    bgColor: AppColors.backgroundSecondary,
                    icon: Iconsax.close_circle_copy,
                    onTap: _loading ? null : () => Navigator.of(context).pop(),
                  ),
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
    return VihiPressable(
      color: bgColor,
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
