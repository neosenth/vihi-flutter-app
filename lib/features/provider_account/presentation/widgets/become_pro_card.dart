import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/providers/app_mode_provider.dart';

/// The Account screen's status-aware "Become a pro" surface. One card that
/// renders the full provider lifecycle: a fancy gold CTA to start (or finish /
/// resubmit) an application, a calm status card while it's under review, the
/// rejection reason with a resubmit action, the blocked/suspended dead-ends,
/// and — once approved (LIVE) — the gold "Switch to pro mode" entry point.
class BecomeProCard extends ConsumerWidget {
  const BecomeProCard({super.key});

  Future<void> _switchToProMode(BuildContext context, WidgetRef ref) async {
    // First switch after approval gets a one-time celebratory welcome; later
    // switches go straight to the pro dashboard (the shell swaps on setMode).
    final seen = await ref.read(proWelcomeSeenProvider.future);
    if (!context.mounted) return;
    if (seen) {
      await ref.read(appModeProvider.notifier).setMode(AppMode.provider);
    } else {
      context.push(AppRoutes.providerWelcome);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(providerStatusProvider);
    final profile = ref.watch(currentProviderProfileProvider);
    final reason = profile?.statusReason.trim() ?? '';

    switch (status) {
      case userv1.ProviderStatus.PROVIDER_STATUS_LIVE:
        return _HeroCta(
          icon: Iconsax.crown_1_copy,
          title: l10n.becomeProCardSwitchTitle,
          subtitle: l10n.becomeProCardSwitchSubtitle,
          onTap: () => _switchToProMode(context, ref),
        );
      case userv1.ProviderStatus.PROVIDER_STATUS_ONBOARDING:
        return _HeroCta(
          icon: Iconsax.briefcase_copy,
          title: l10n.becomeProCardResumeTitle,
          subtitle: l10n.becomeProCardResumeSubtitle,
          onTap: () => context.push(AppRoutes.becomeProvider),
        );
      case userv1.ProviderStatus.PROVIDER_STATUS_PENDING_REVIEW:
        return _StatusInfoCard(
          icon: Iconsax.clock_copy,
          tone: _Tone.pending,
          title: l10n.becomeProCardPendingTitle,
          subtitle: l10n.becomeProCardPendingSubtitle,
        );
      case userv1.ProviderStatus.PROVIDER_STATUS_REJECTED:
        return _StatusInfoCard(
          icon: Iconsax.warning_2_copy,
          tone: _Tone.warning,
          title: l10n.becomeProCardRejectedTitle,
          subtitle: l10n.becomeProCardRejectedSubtitle,
          reason: reason,
          actionLabel: l10n.becomeProCardRejectedCta,
          onAction: () => context.push(AppRoutes.becomeProvider),
        );
      case userv1.ProviderStatus.PROVIDER_STATUS_BLOCKED:
        return _StatusInfoCard(
          icon: Iconsax.lock_1_copy,
          tone: _Tone.error,
          title: l10n.becomeProCardBlockedTitle,
          subtitle: l10n.becomeProCardBlockedSubtitle,
          reason: reason,
        );
      case userv1.ProviderStatus.PROVIDER_STATUS_SUSPENDED:
        return _StatusInfoCard(
          icon: Iconsax.warning_2_copy,
          tone: _Tone.error,
          title: l10n.becomeProCardSuspendedTitle,
          subtitle: l10n.becomeProCardSuspendedSubtitle,
          reason: reason,
        );
      default:
        return _HeroCta(
          icon: Iconsax.briefcase_copy,
          title: l10n.becomeProCardStartTitle,
          subtitle: l10n.becomeProCardStartSubtitle,
          onTap: () => context.push(AppRoutes.becomeProvider),
        );
    }
  }
}

/// The fancy gold call-to-action: a gradient-tinted card with a filled gold
/// icon chip and a trailing arrow. Used for the actionable states.
class _HeroCta extends StatelessWidget {
  const _HeroCta({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.gold.withValues(alpha: 0.16),
                colors.gold.withValues(alpha: 0.04),
              ],
            ),
            border: Border.all(
              color: colors.gold.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.gold,
                ),
                child: Icon(icon, size: 22, color: colors.onGold),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: colors.gold, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Tone { pending, warning, error }

/// A calmer status card for the non-actionable / awaiting states. Shows a
/// tone-coloured icon, copy, an optional reason line, and an optional action.
class _StatusInfoCard extends StatelessWidget {
  const _StatusInfoCard({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    this.reason = '',
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final _Tone tone;
  final String title;
  final String subtitle;
  final String reason;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final accent = switch (tone) {
      _Tone.pending => colors.info,
      _Tone.warning => colors.warning,
      _Tone.error => colors.error,
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        color: colors.backgroundSecondary,
        border: Border.all(color: accent.withValues(alpha: 0.4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.14),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (reason.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                color: colors.bg,
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${l10n.becomeProCardReasonLabel}: ',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    TextSpan(
                      text: reason,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.gold,
                  side: BorderSide(color: colors.gold, width: 1),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
