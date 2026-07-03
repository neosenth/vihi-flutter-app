import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/vihi/vihi_pill_button.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../verification/presentation/providers/identity_verification_provider.dart';
import '../../data/repositories/provider_account_repository.dart';
import '../providers/become_pro_journey_provider.dart';

/// The become-a-pro **hub / status page** — the home base for the whole journey.
/// In setup it shows a vertical journey checklist (done/current/locked) + a
/// single Continue that resumes the next unfinished step + a Start over escape
/// hatch. After submission it becomes the status page (under review / needs
/// changes / closed / suspended / approved). All progress is server-derived, so
/// it resumes correctly whenever the user returns.
class ProviderJourneyScreen extends ConsumerStatefulWidget {
  const ProviderJourneyScreen({super.key});

  @override
  ConsumerState<ProviderJourneyScreen> createState() =>
      _ProviderJourneyScreenState();
}

class _ProviderJourneyScreenState extends ConsumerState<ProviderJourneyScreen> {
  bool _resetting = false;

  // Async verification (selfie/Aadhaar) finishes server-side after the user
  // leaves the capture screen, so we poll the summary while anything is mid-
  // check and stop once it resolves (capped so it never polls forever).
  Timer? _pollTimer;
  int _pollTicks = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(identityVerificationProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _syncPolling(bool anyProcessing) {
    if (anyProcessing) {
      if (_pollTimer != null) return; // already polling
      _pollTicks = 0;
      _pollTimer = Timer.periodic(const Duration(seconds: 4), (t) {
        if (!mounted) {
          t.cancel();
          _pollTimer = null;
          return;
        }
        _pollTicks++;
        ref.read(identityVerificationProvider.notifier).refresh();
        if (_pollTicks >= 45) {
          // ~3 minutes — give up auto-polling; user can reopen the step.
          t.cancel();
          _pollTimer = null;
        }
      });
    } else {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  Future<void> _goToStep(JourneyStepId id) async {
    final route = switch (id) {
      JourneyStepId.services => '${AppRoutes.becomeProviderDetails}?page=0',
      JourneyStepId.profile => '${AppRoutes.becomeProviderDetails}?page=1',
      JourneyStepId.selfie => AppRoutes.selfieVerification,
      JourneyStepId.aadhaar => AppRoutes.governmentIdVerification,
      JourneyStepId.review => AppRoutes.becomeProviderReview,
    };
    await context.push(route);
    if (!mounted) return;
    await ref.read(identityVerificationProvider.notifier).refresh();
    await refreshCurrentUserProfile(ref);
  }

  Future<void> _startOver() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.providerJourneyStartOverTitle),
        content: Text(l10n.providerJourneyStartOverBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.providerJourneyStartOver),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final user = ref.read(currentUserProfileProvider).asData?.value;
    if (user == null || !user.hasProviderProfile()) return;
    setState(() => _resetting = true);
    final result = await ref
        .read(providerAccountRepositoryProvider)
        .resetDraft(user.providerProfile);
    if (!mounted) return;
    setState(() => _resetting = false);
    if (!result.isSuccess) {
      AppSnackbar.show(
        context,
        message: result.error ?? l10n.providerJourneyResetError,
      );
      return;
    }
    await refreshCurrentUserProfile(ref);
  }

  Future<void> _switchToProMode() async {
    final seen = await ref.read(proWelcomeSeenProvider.future);
    if (!mounted) return;
    if (seen) {
      await ref.read(appModeProvider.notifier).setMode(AppMode.provider);
    } else {
      context.push(AppRoutes.providerWelcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final journey = ref.watch(becomeProJourneyProvider);
    _syncPolling(journey.anyProcessing);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        title: Text(l10n.becomeProviderTitle),
      ),
      body: SafeArea(
        child: switch (journey.phase) {
          JourneyPhase.setup => _setupView(journey),
          JourneyPhase.pending => _statusView(
              icon: Iconsax.clock_copy,
              tone: colors.info,
              title: l10n.becomeProCardPendingTitle,
              body: l10n.becomeProCardPendingSubtitle,
            ),
          JourneyPhase.rejected => _statusView(
              icon: Iconsax.warning_2_copy,
              tone: colors.warning,
              title: l10n.becomeProCardRejectedTitle,
              body: l10n.becomeProCardRejectedSubtitle,
              reason: journey.statusReason,
              ctaLabel: l10n.becomeProCardRejectedCta,
              onCta: () => _goToStep(JourneyStepId.review),
            ),
          JourneyPhase.blocked => _statusView(
              icon: Iconsax.lock_1_copy,
              tone: colors.error,
              title: l10n.becomeProCardBlockedTitle,
              body: l10n.becomeProCardBlockedSubtitle,
              reason: journey.statusReason,
            ),
          JourneyPhase.suspended => _statusView(
              icon: Iconsax.warning_2_copy,
              tone: colors.error,
              title: l10n.becomeProCardSuspendedTitle,
              body: l10n.becomeProCardSuspendedSubtitle,
              reason: journey.statusReason,
            ),
          JourneyPhase.live => _statusView(
              icon: Iconsax.crown_1_copy,
              tone: colors.gold,
              title: l10n.becomeProCardSwitchTitle,
              body: l10n.becomeProCardSwitchSubtitle,
              ctaLabel: l10n.becomeProCardSwitchTitle,
              onCta: _switchToProMode,
            ),
        },
      ),
    );
  }

  // --- Setup phase (the journey checklist) ----------------------------------

  Widget _setupView(BecomeProJourney journey) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final next = journey.nextStep;
    final nextState = next != null ? journey.stateOf(next) : null;
    final ctaLabel = journey.doneCount == 0
        ? l10n.providerJourneyCtaStart
        : nextState == JourneyStepState.failed
            ? l10n.providerJourneyCtaRetry
            : (next == JourneyStepId.review
                ? l10n.providerJourneyStepReview
                : l10n.providerJourneyCtaContinue);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Text(
                l10n.providerJourneyHeadline,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.providerJourneySubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.providerJourneyProgress(
                    journey.doneCount, journey.totalCount),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.gold,
                ),
              ),
              const SizedBox(height: 16),
              for (final step in journey.steps)
                _StepTile(
                  step: step,
                  title: _stepTitle(step.id),
                  desc: switch (step.state) {
                    JourneyStepState.processing =>
                      l10n.providerJourneyStepVerifying,
                    JourneyStepState.failed =>
                      l10n.providerJourneyStepNeedsRetry,
                    _ => _stepDesc(step.id),
                  },
                  onTap: switch (step.state) {
                    JourneyStepState.done ||
                    JourneyStepState.current ||
                    JourneyStepState.failed =>
                      () => _goToStep(step.id),
                    JourneyStepState.locked => () => AppSnackbar.show(
                          context,
                          message: l10n.providerJourneyStepLockedSelfie,
                        ),
                    JourneyStepState.processing ||
                    JourneyStepState.todo =>
                      null,
                  },
                ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Iconsax.shield_tick_copy,
                      size: 16, color: colors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.providerJourneyWhyVerify,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: [
              if (next != null)
                VihiPillButton(
                  label: ctaLabel,
                  full: true,
                  onPressed: () => _goToStep(next),
                )
              else if (journey.anyProcessing)
                _verifyingFooter()
              else
                const SizedBox.shrink(),
              if (journey.hasUnsubmittedProgress) ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: _resetting ? null : _startOver,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.textSecondary,
                  ),
                  child: Text(l10n.providerJourneyStartOver),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Shown in place of the CTA while a verification is processing server-side.
  Widget _verifyingFooter() {
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.info.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: colors.info),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.providerJourneyVerifyingTitle,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.providerJourneyVerifyingNote,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _stepTitle(JourneyStepId id) {
    final l10n = context.l10n;
    return switch (id) {
      JourneyStepId.services => l10n.providerJourneyStepServices,
      JourneyStepId.profile => l10n.providerJourneyStepProfile,
      JourneyStepId.selfie => l10n.providerJourneyStepSelfie,
      JourneyStepId.aadhaar => l10n.providerJourneyStepAadhaar,
      JourneyStepId.review => l10n.providerJourneyStepReview,
    };
  }

  String _stepDesc(JourneyStepId id) {
    final l10n = context.l10n;
    return switch (id) {
      JourneyStepId.services => l10n.providerJourneyStepServicesDesc,
      JourneyStepId.profile => l10n.providerJourneyStepProfileDesc,
      JourneyStepId.selfie => l10n.providerJourneyStepSelfieDesc,
      JourneyStepId.aadhaar => l10n.providerJourneyStepAadhaarDesc,
      JourneyStepId.review => l10n.providerJourneyStepReviewDesc,
    };
  }

  // --- Terminal phases (status page) ----------------------------------------

  Widget _statusView({
    required IconData icon,
    required Color tone,
    required String title,
    required String body,
    String reason = '',
    String? ctaLabel,
    VoidCallback? onCta,
  }) {
    final theme = Theme.of(context);
    final colors = context.colors;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            children: [
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tone.withValues(alpha: 0.14),
                  ),
                  child: Icon(icon, size: 36, color: tone),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                  height: 1.45,
                ),
              ),
              if (reason.trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${context.l10n.becomeProCardReasonLabel}: ',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: reason,
                          style: TextStyle(color: colors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (ctaLabel != null && onCta != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: VihiPillButton(label: ctaLabel, full: true, onPressed: onCta),
          ),
      ],
    );
  }
}

/// A single journey checklist row, styled by its state.
class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  final JourneyStep step;
  final String title;
  final String desc;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDone = step.state == JourneyStepState.done;
    final isCurrent = step.state == JourneyStepState.current;
    final isLocked = step.state == JourneyStepState.locked;
    final isProcessing = step.state == JourneyStepState.processing;
    final isFailed = step.state == JourneyStepState.failed;
    final highlight = isCurrent || isFailed;
    final accent = isDone
        ? colors.success
        : isFailed
            ? colors.error
            : isProcessing
                ? colors.info
                : isCurrent
                    ? colors.gold
                    : colors.textTertiary;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: highlight ? accent.withValues(alpha: 0.08) : colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: highlight ? accent.withValues(alpha: 0.5) : colors.border,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.14),
                  ),
                  child: isProcessing
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: accent,
                          ),
                        )
                      : Icon(
                          isDone
                              ? Icons.check_rounded
                              : isFailed
                                  ? Icons.priority_high_rounded
                                  : isLocked
                                      ? Iconsax.lock_copy
                                      : Icons.circle_outlined,
                          size: 16,
                          color: accent,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: isLocked
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        desc,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDone)
                  Icon(Icons.edit_outlined, size: 18, color: colors.textTertiary)
                else if (isCurrent)
                  Icon(Icons.chevron_right_rounded, color: colors.gold)
                else if (isFailed)
                  Icon(Icons.chevron_right_rounded, color: colors.error),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
