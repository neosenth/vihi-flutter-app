import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../presence/presentation/providers/global_presence_providers.dart';

extension _L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final activityStatusState = ref.watch(activityStatusSettingsProvider);
    final authStatus = ref.watch(authStateProvider).value?.status;
    final canEditActivityStatus = authStatus == AuthStatus.authenticated;

    return Scaffold(
      backgroundColor: context.colors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Iconsax.arrow_left_2_copy,
            color: context.colors.iconPrimary,
          ),
          onPressed: () => context.go(AppRoutes.settings),
        ),
        centerTitle: true,
        title: Text(l10n.privacy),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.lg,
          ),
          child: _PrivacyCard(
            child: _ActivityStatusSwitchRow(
              label: l10n.showActivityStatusTitle,
              subtitle: l10n.showActivityStatusSubtitle,
              value: activityStatusState.showActivityStatus,
              isLoading:
                  !canEditActivityStatus ||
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
          ),
        ),
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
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
      child: ClipRRect(borderRadius: BorderRadius.circular(20), child: child),
    );
  }
}

class _ActivityStatusSwitchRow extends StatelessWidget {
  const _ActivityStatusSwitchRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.isLoading,
    required this.onChanged,
  });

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
              color: context.colors.surface2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.visibility_outlined,
              color: context.colors.iconPrimary,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 12,
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch.adaptive(
            value: value,
            onChanged: isLoading ? null : onChanged,
            activeTrackColor: context.colors.primary,
            activeThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
