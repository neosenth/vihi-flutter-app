import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../providers/app_version_provider.dart';

extension _L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final appVersion = _displayAppVersion(
      ref.watch(appVersionProvider).asData?.value,
    );
    // Only live providers can switch modes; everyone else reaches
    // "become a provider" from the Account screen, so the toggle is hidden.
    final isLiveProvider = ref.watch(isLiveProviderProvider);

    return Scaffold(
      backgroundColor: context.colors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy),
          onPressed: () => context.go(AppRoutes.profile),
        ),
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
              if (isLiveProvider) ...[
                const _ModeSwitchCard(),
                SizedBox(height: AppSpacing.xl),
              ],
              _SectionHeader(title: l10n.account),
              SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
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
                    icon: Iconsax.document_text_copy,
                    label: l10n.termsPrivacyMenuTitle,
                    onTap: () => context.push(AppRoutes.termsAndPrivacy),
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
    // Rendered only for live providers (gated at the call site).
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
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.colors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.modeSwitchSubtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: context.colors.muted,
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
    final colors = context.colors;
    return Material(
      color: selected ? colors.goldTint : colors.surface2,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? colors.gold : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? colors.gold : colors.muted,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? colors.gold : colors.text,
                ),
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
          color: context.colors.muted,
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
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.line),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(color: context.colors.line, thickness: 1, height: 1),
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
    final colors = context.colors;
    return VihiPressable(
      color: colors.surface,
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
              color: colors.goldTint,
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(2),
            child: Icon(icon, size: 18, color: colors.gold),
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
                color: colors.text,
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
                  color: colors.muted,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.xs),
          ],
          Icon(
            Iconsax.arrow_right_3_copy,
            size: 18,
            color: colors.iconSecondary,
          ),
        ],
      ),
    );
  }
}
