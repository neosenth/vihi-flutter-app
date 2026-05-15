import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/identity_verification_provider.dart';
import '../utils/verification_error_messages.dart';

class IdentityVerificationScreen extends ConsumerWidget {
  const IdentityVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(identityVerificationProvider);
    final summary = state.summary;
    final selfieStatus =
        summary?.selfieStatus ??
        verificationv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED;
    final governmentIdStatus =
        summary?.governmentIdStatus ??
        verificationv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED;
    final completedGigs = summary?.completedGigsAsProCount ?? 0;
    final governmentThreshold = summary?.governmentIdRequiredAfterGigs ?? 3;
    final governmentRequired = summary?.governmentIdRequired ?? false;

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
          onPressed: () => context.go(AppRoutes.settings),
        ),
        title: Text(
          l10n.identityVerificationTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(identityVerificationProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePaddingHorizontal,
              vertical: AppSpacing.lg,
            ),
            children: [
              if (state.error != null) ...[
                _ErrorBanner(
                  message: localizeVerificationError(
                    l10n,
                    state.error,
                    fallback: l10n.identityCouldNotLoadVerificationStatus,
                  ),
                  onRetry: () =>
                      ref.read(identityVerificationProvider.notifier).refresh(),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (state.isLoading && summary == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                _OverviewCard(
                  selfieVerified: state.selfieVerified,
                  governmentIdVerified: state.governmentIdVerified,
                  completedGigs: completedGigs,
                  governmentThreshold: governmentThreshold,
                ),
                const SizedBox(height: AppSpacing.lg),
                _VerificationStatusCard(
                  icon: Icons.face_retouching_natural_outlined,
                  title: l10n.identitySelfieVerificationTitle,
                  subtitle: l10n.identitySelfieVerificationSubtitle,
                  status: selfieStatus,
                  actionLabel: state.selfieVerified
                      ? null
                      : l10n.identityVerifySelfie,
                  onAction: state.selfieVerified
                      ? null
                      : () => context.push(AppRoutes.selfieVerification),
                ),
                const SizedBox(height: AppSpacing.lg),
                _VerificationStatusCard(
                  icon: Icons.badge_outlined,
                  title: l10n.identityAadhaarVerificationTitle,
                  subtitle: governmentRequired
                      ? l10n.identityAadhaarRequiredNowSubtitle
                      : l10n.identityAadhaarLaterSubtitle(governmentThreshold),
                  status: governmentIdStatus,
                  actionLabel: state.governmentIdVerified
                      ? null
                      : l10n.identityVerifyAadhaar,
                  badgeLabel: governmentRequired
                      ? l10n.identityRequiredBadge
                      : null,
                  onAction: state.governmentIdVerified
                      ? null
                      : () => context.push(AppRoutes.governmentIdVerification),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.selfieVerified,
    required this.governmentIdVerified,
    required this.completedGigs,
    required this.governmentThreshold,
  });

  final bool selfieVerified;
  final bool governmentIdVerified;
  final int completedGigs;
  final int governmentThreshold;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = governmentThreshold <= 0
        ? 0.0
        : (completedGigs / governmentThreshold).clamp(0.0, 1.0).toDouble();
    final title = governmentIdVerified
        ? l10n.identityOverviewVerifiedTitle
        : selfieVerified
        ? l10n.identityOverviewSelfieTitle
        : l10n.identityOverviewRequiredTitle;
    final message = governmentIdVerified
        ? l10n.identityOverviewVerifiedMessage
        : selfieVerified
        ? l10n.identityOverviewSelfieMessage(governmentThreshold)
        : l10n.identityOverviewRequiredMessage;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  governmentIdVerified || selfieVerified
                      ? Icons.verified_user_outlined
                      : Icons.shield_outlined,
                  color: governmentIdVerified || selfieVerified
                      ? AppColors.success
                      : AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _AadhaarMilestone(
            completedGigs: completedGigs,
            governmentThreshold: governmentThreshold,
            governmentIdVerified: governmentIdVerified,
            progress: progress,
          ),
        ],
      ),
    );
  }
}

class _AadhaarMilestone extends StatelessWidget {
  const _AadhaarMilestone({
    required this.completedGigs,
    required this.governmentThreshold,
    required this.governmentIdVerified,
    required this.progress,
  });

  final int completedGigs;
  final int governmentThreshold;
  final bool governmentIdVerified;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final safeThreshold = governmentThreshold <= 0 ? 3 : governmentThreshold;
    final remaining = (safeThreshold - completedGigs).clamp(0, safeThreshold);
    final reachedMilestone = completedGigs >= safeThreshold;
    final status = governmentIdVerified
        ? l10n.identityAadhaarMilestoneVerified
        : reachedMilestone
        ? l10n.identityAadhaarMilestoneRequiredNow
        : completedGigs == 0
        ? l10n.identityAadhaarMilestoneNoGigs
        : l10n.identityAadhaarMilestoneProgress(completedGigs, safeThreshold);
    final description = governmentIdVerified
        ? l10n.identityAadhaarMilestoneVerifiedDescription
        : reachedMilestone
        ? l10n.identityAadhaarMilestoneRequiredDescription
        : remaining == 1
        ? l10n.identityAadhaarMilestoneOneRemaining
        : l10n.identityAadhaarMilestoneDescription(safeThreshold);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.identityAadhaarMilestoneTitle,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                status,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: governmentIdVerified
                      ? AppColors.success
                      : reachedMilestone
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFE9ECEF),
              valueColor: AlwaysStoppedAnimation<Color>(
                governmentIdVerified ? AppColors.success : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationStatusCard extends StatelessWidget {
  const _VerificationStatusCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    this.actionLabel,
    this.badgeLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final verificationv1.VerificationStatus status;
  final String? actionLabel;
  final String? badgeLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final presentation = _statusPresentation(context, status);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.border),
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
                decoration: BoxDecoration(
                  color: presentation.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(icon, color: presentation.color, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusPill(label: presentation.label, color: presentation.color),
            ],
          ),
          if (badgeLabel != null) ...[
            const SizedBox(height: AppSpacing.md),
            _StatusPill(label: badgeLabel!, color: AppColors.warning),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            VihiButton(
              text: actionLabel!,
              icon: Icons.arrow_forward_rounded,
              variant: VihiButtonVariant.filled,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}

({String label, Color color}) _statusPresentation(
  BuildContext context,
  verificationv1.VerificationStatus status,
) {
  final l10n = context.l10n;
  switch (status) {
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED:
      return (label: l10n.verificationStatusVerified, color: AppColors.success);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_PENDING:
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_PROCESSING:
      return (label: l10n.verificationStatusInProgress, color: AppColors.info);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_MANUAL_REVIEW:
      return (label: l10n.verificationStatusReviewing, color: AppColors.info);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_FAILED:
      return (label: l10n.verificationStatusFailed, color: AppColors.error);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_EXPIRED:
      return (label: l10n.verificationStatusExpired, color: AppColors.warning);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_REVOKED:
      return (label: l10n.verificationStatusRevoked, color: AppColors.error);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED:
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_UNSPECIFIED:
    default:
      return (
        label: l10n.verificationStatusNotStarted,
        color: AppColors.textSecondary,
      );
  }
}
