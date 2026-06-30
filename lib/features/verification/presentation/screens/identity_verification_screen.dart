import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/identity_verification_provider.dart';
import '../utils/verification_error_messages.dart';

class IdentityVerificationScreen extends ConsumerStatefulWidget {
  const IdentityVerificationScreen({super.key});

  @override
  ConsumerState<IdentityVerificationScreen> createState() =>
      _IdentityVerificationScreenState();
}

class _IdentityVerificationScreenState
    extends ConsumerState<IdentityVerificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(identityVerificationProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final state = ref.watch(identityVerificationProvider);
    final summary = state.summary;
    final selfieStatus =
        summary?.selfieStatus ??
        verificationv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED;
    final governmentIdStatus =
        summary?.governmentIdStatus ??
        verificationv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED;
    final completedServices = summary?.completedServicesAsProCount ?? 0;
    final governmentThreshold = summary?.governmentIdRequiredAfterServices ?? 3;
    final governmentRequired = summary?.governmentIdRequired ?? false;
    final selfieVerified = state.selfieVerified;
    final selfieProcessing = _isVerificationProcessing(selfieStatus);
    final governmentIdProcessing = _isVerificationProcessing(
      governmentIdStatus,
    );
    final selfieCooldownUntil = summary?.selfieCooldownUntil.toInt() ?? 0;
    final selfieCooldownActive =
        selfieCooldownUntil > DateTime.now().millisecondsSinceEpoch ~/ 1000;

    return Scaffold(
      backgroundColor: colors.backgroundSecondary,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Iconsax.arrow_left_2_copy,
            color: colors.iconPrimary,
          ),
          // Reachable from Account, notifications, or Settings — return to the
          // true caller, falling back to the Account tab for deep-links.
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.account),
        ),
        title: Text(l10n.identityVerificationTitle),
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
                const _IdentityVerificationSkeleton()
              else ...[
                _OverviewCard(
                  selfieVerified: selfieVerified,
                  selfieStatus: selfieStatus,
                  selfieCooldownActive: selfieCooldownActive,
                  governmentIdVerified: state.governmentIdVerified,
                  governmentIdStatus: governmentIdStatus,
                  governmentRequired: governmentRequired,
                  completedServices: completedServices,
                  governmentThreshold: governmentThreshold,
                ),
                const SizedBox(height: AppSpacing.lg),
                _VerificationStatusCard(
                  icon: Icons.face_retouching_natural_outlined,
                  title: l10n.identitySelfieVerificationTitle,
                  subtitle: _selfieCardSubtitle(
                    l10n,
                    selfieStatus,
                    selfieCooldownActive,
                  ),
                  status: selfieStatus,
                  actionLabel: selfieVerified || selfieProcessing
                      ? null
                      : selfieCooldownActive
                      ? l10n.identityRetryAfterCooldown
                      : l10n.identityVerifySelfie,
                  onAction:
                      selfieVerified || selfieProcessing || selfieCooldownActive
                      ? null
                      : () => context.push(AppRoutes.selfieVerification),
                ),
                const SizedBox(height: AppSpacing.lg),
                _VerificationStatusCard(
                  icon: Icons.badge_outlined,
                  title: l10n.identityAadhaarVerificationTitle,
                  subtitle: _aadhaarCardSubtitle(
                    l10n,
                    governmentIdStatus,
                    selfieVerified,
                    governmentRequired,
                  ),
                  status: governmentIdStatus,
                  actionLabel:
                      state.governmentIdVerified || governmentIdProcessing
                      ? null
                      : selfieVerified
                      ? l10n.identityVerifyAadhaar
                      : l10n.identityCompleteSelfieFirst,
                  badgeLabel: governmentRequired
                      ? l10n.identityRequiredBadge
                      : null,
                  onAction:
                      state.governmentIdVerified ||
                          governmentIdProcessing ||
                          !selfieVerified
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

class _IdentityVerificationSkeleton extends StatelessWidget {
  const _IdentityVerificationSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _SkeletonCard(height: 190),
        SizedBox(height: AppSpacing.lg),
        _SkeletonCard(height: 150),
        SizedBox(height: AppSpacing.lg),
        _SkeletonCard(height: 150),
      ],
    );
  }
}

({String title, String message}) _overviewCopy(
  AppLocalizations l10n, {
  required bool selfieVerified,
  required verificationv1.VerificationStatus selfieStatus,
  required bool selfieCooldownActive,
  required bool governmentIdVerified,
  required verificationv1.VerificationStatus governmentIdStatus,
  required bool governmentRequired,
}) {
  if (governmentIdVerified) {
    return (
      title: l10n.identityOverviewVerifiedTitle,
      message: l10n.identityOverviewVerifiedMessage,
    );
  }
  if (_isVerificationProcessing(governmentIdStatus)) {
    return (
      title: l10n.identityOverviewAadhaarProcessingTitle,
      message: l10n.identityOverviewAadhaarProcessingMessage,
    );
  }
  if (_isVerificationFailed(governmentIdStatus)) {
    return (
      title: l10n.identityOverviewAadhaarFailedTitle,
      message: l10n.identityOverviewAadhaarFailedMessage,
    );
  }
  if (governmentRequired) {
    return (
      title: l10n.identityOverviewAadhaarRequiredTitle,
      message: l10n.identityOverviewAadhaarRequiredMessage,
    );
  }
  if (selfieVerified) {
    return (
      title: l10n.identityOverviewSelfieTitle,
      message: l10n.identityOverviewSelfieMessage,
    );
  }
  if (_isVerificationProcessing(selfieStatus)) {
    return (
      title: l10n.identityOverviewSelfieProcessingTitle,
      message: l10n.identityOverviewSelfieProcessingMessage,
    );
  }
  if (selfieCooldownActive) {
    return (
      title: l10n.identityOverviewSelfieCooldownTitle,
      message: l10n.identityOverviewSelfieCooldownMessage,
    );
  }
  if (_isVerificationFailed(selfieStatus)) {
    return (
      title: l10n.identityOverviewSelfieFailedTitle,
      message: l10n.identityOverviewSelfieFailedMessage,
    );
  }
  return (
    title: l10n.identityOverviewRequiredTitle,
    message: l10n.identityOverviewRequiredMessage,
  );
}

String _selfieCardSubtitle(
  AppLocalizations l10n,
  verificationv1.VerificationStatus status,
  bool cooldownActive,
) {
  if (status ==
      verificationv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED) {
    return l10n.identitySelfieVerifiedSubtitle;
  }
  if (_isVerificationProcessing(status)) {
    return l10n.identitySelfieCheckingSubtitle;
  }
  if (cooldownActive) {
    return l10n.identitySelfieCooldownSubtitle;
  }
  if (_isVerificationFailed(status)) {
    return l10n.identitySelfieFailedSubtitle;
  }
  return l10n.identitySelfieVerificationSubtitle;
}

String _aadhaarCardSubtitle(
  AppLocalizations l10n,
  verificationv1.VerificationStatus status,
  bool selfieVerified,
  bool governmentRequired,
) {
  if (status ==
      verificationv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED) {
    return l10n.identityAadhaarVerifiedSubtitle;
  }
  if (_isVerificationProcessing(status)) {
    return l10n.identityAadhaarCheckingSubtitle;
  }
  if (_isVerificationFailed(status)) {
    return l10n.identityAadhaarFailedSubtitle;
  }
  if (!selfieVerified) {
    return l10n.identityAadhaarLockedSubtitle;
  }
  if (governmentRequired) {
    return l10n.identityAadhaarRequiredNowSubtitle;
  }
  return l10n.identityAadhaarLaterSubtitle;
}

bool _isVerificationProcessing(verificationv1.VerificationStatus status) {
  return status ==
          verificationv1.VerificationStatus.VERIFICATION_STATUS_PENDING ||
      status ==
          verificationv1.VerificationStatus.VERIFICATION_STATUS_PROCESSING ||
      status ==
          verificationv1.VerificationStatus.VERIFICATION_STATUS_MANUAL_REVIEW;
}

bool _isVerificationFailed(verificationv1.VerificationStatus status) {
  return status ==
          verificationv1.VerificationStatus.VERIFICATION_STATUS_FAILED ||
      status == verificationv1.VerificationStatus.VERIFICATION_STATUS_EXPIRED ||
      status == verificationv1.VerificationStatus.VERIFICATION_STATUS_REVOKED;
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SkeletonLine(width: 160, height: 22),
          const SizedBox(height: AppSpacing.md),
          _SkeletonLine(width: double.infinity, height: 14),
          const SizedBox(height: AppSpacing.sm),
          _SkeletonLine(width: 220, height: 14),
        ],
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.border.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.selfieVerified,
    required this.selfieStatus,
    required this.selfieCooldownActive,
    required this.governmentIdVerified,
    required this.governmentIdStatus,
    required this.governmentRequired,
    required this.completedServices,
    required this.governmentThreshold,
  });

  final bool selfieVerified;
  final verificationv1.VerificationStatus selfieStatus;
  final bool selfieCooldownActive;
  final bool governmentIdVerified;
  final verificationv1.VerificationStatus governmentIdStatus;
  final bool governmentRequired;
  final int completedServices;
  final int governmentThreshold;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final progress = governmentThreshold <= 0
        ? 0.0
        : (completedServices / governmentThreshold).clamp(0.0, 1.0).toDouble();
    final copy = _overviewCopy(
      l10n,
      selfieVerified: selfieVerified,
      selfieStatus: selfieStatus,
      selfieCooldownActive: selfieCooldownActive,
      governmentIdVerified: governmentIdVerified,
      governmentIdStatus: governmentIdStatus,
      governmentRequired: governmentRequired,
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.border),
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
                  color: colors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  governmentIdVerified || selfieVerified
                      ? Icons.verified_user_outlined
                      : Icons.shield_outlined,
                  color: governmentIdVerified || selfieVerified
                      ? colors.success
                      : colors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  copy.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            copy.message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _AadhaarMilestone(
            completedServices: completedServices,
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
    required this.completedServices,
    required this.governmentThreshold,
    required this.governmentIdVerified,
    required this.progress,
  });

  final int completedServices;
  final int governmentThreshold;
  final bool governmentIdVerified;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final safeThreshold = governmentThreshold <= 0 ? 3 : governmentThreshold;
    final remaining = (safeThreshold - completedServices).clamp(0, safeThreshold);
    final reachedMilestone = completedServices >= safeThreshold;
    final status = governmentIdVerified
        ? l10n.identityAadhaarMilestoneVerified
        : reachedMilestone
        ? l10n.identityAadhaarMilestoneRequiredNow
        : completedServices == 0
        ? l10n.identityAadhaarMilestoneNoServices
        : l10n.identityAadhaarMilestoneProgress(completedServices, safeThreshold);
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
        color: colors.backgroundSecondary,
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
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                status,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: governmentIdVerified
                      ? colors.success
                      : reachedMilestone
                      ? colors.primary
                      : colors.textSecondary,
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
              backgroundColor: colors.line,
              valueColor: AlwaysStoppedAnimation<Color>(
                governmentIdVerified ? colors.success : colors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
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
    final colors = context.colors;
    final presentation = _statusPresentation(context, status);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.border),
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
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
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
            _StatusPill(label: badgeLabel!, color: colors.warning),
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
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.error.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.error, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.error,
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
  final colors = context.colors;
  switch (status) {
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED:
      return (label: l10n.verificationStatusVerified, color: colors.success);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_PENDING:
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_PROCESSING:
      return (label: l10n.verificationStatusChecking, color: colors.info);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_MANUAL_REVIEW:
      return (label: l10n.verificationStatusReviewing, color: colors.info);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_FAILED:
      return (label: l10n.verificationStatusFailed, color: colors.error);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_EXPIRED:
      return (label: l10n.verificationStatusExpired, color: colors.warning);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_REVOKED:
      return (label: l10n.verificationStatusRevoked, color: colors.error);
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED:
    case verificationv1.VerificationStatus.VERIFICATION_STATUS_UNSPECIFIED:
    default:
      return (
        label: l10n.verificationStatusNotStarted,
        color: colors.textSecondary,
      );
  }
}
