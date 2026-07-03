import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../shared/providers/app_mode_provider.dart';
import '../../../verification/presentation/providers/identity_verification_provider.dart';

/// The five steps of the become-a-pro journey, in order. The hub renders one
/// checklist row per step and the wizard fills [services] + [profile].
enum JourneyStepId { services, profile, selfie, aadhaar, review }

/// Per-step state for a checklist row.
/// - [processing]: an async verification is still being checked server-side
///   (the user can't advance; the hub polls until it resolves).
/// - [failed]: a verification reached a retryable failure (actionable).
enum JourneyStepState { done, current, todo, locked, processing, failed }

/// The overall phase of the application — decides whether the hub shows the
/// journey checklist (setup) or a terminal status card.
enum JourneyPhase { setup, pending, rejected, blocked, suspended, live }

class JourneyStep {
  const JourneyStep(this.id, this.state);
  final JourneyStepId id;
  final JourneyStepState state;
  bool get isDone => state == JourneyStepState.done;
  bool get isLocked => state == JourneyStepState.locked;
}

/// A pure, server-derived snapshot of the applicant's progress. No local state:
/// everything is computed from the provider draft + verification summary +
/// lifecycle status, so the journey resumes correctly across restarts/devices.
class BecomeProJourney {
  const BecomeProJourney({
    required this.phase,
    required this.steps,
    required this.nextStep,
    required this.statusReason,
    this.anyProcessing = false,
  });

  final JourneyPhase phase;
  final List<JourneyStep> steps; // always 5, in [JourneyStepId.values] order
  final JourneyStepId? nextStep; // first actionable incomplete step (setup only)
  final String statusReason; // rejected / blocked / suspended reason
  final bool anyProcessing; // a verification is mid-check → hub should poll

  int get doneCount => steps.where((s) => s.isDone).length;
  int get totalCount => steps.length;
  bool get allStepsDone => steps.every((s) => s.isDone);

  /// True while the applicant is mid-setup with at least one saved step — the
  /// signal for showing the "Start over" escape hatch.
  bool get hasUnsubmittedProgress =>
      phase == JourneyPhase.setup && doneCount > 0;

  JourneyStepState stateOf(JourneyStepId id) =>
      steps.firstWhere((s) => s.id == id).state;
}

/// Derives the become-a-pro journey from server truth.
final becomeProJourneyProvider = Provider<BecomeProJourney>((ref) {
  final profile = ref.watch(currentProviderProfileProvider);
  final status = ref.watch(providerStatusProvider);
  final verification = ref.watch(identityVerificationProvider);

  final phase = switch (status) {
    userv1.ProviderStatus.PROVIDER_STATUS_LIVE => JourneyPhase.live,
    userv1.ProviderStatus.PROVIDER_STATUS_PENDING_REVIEW => JourneyPhase.pending,
    userv1.ProviderStatus.PROVIDER_STATUS_REJECTED => JourneyPhase.rejected,
    userv1.ProviderStatus.PROVIDER_STATUS_BLOCKED => JourneyPhase.blocked,
    userv1.ProviderStatus.PROVIDER_STATUS_SUSPENDED => JourneyPhase.suspended,
    _ => JourneyPhase.setup,
  };

  // Once submitted (any terminal phase), the journey reads as fully complete.
  if (phase != JourneyPhase.setup) {
    return BecomeProJourney(
      phase: phase,
      steps: JourneyStepId.values
          .map((id) => JourneyStep(id, JourneyStepState.done))
          .toList(growable: false),
      nextStep: null,
      statusReason: profile?.statusReason.trim() ?? '',
    );
  }

  // Setup phase — derive each step's intrinsic state. Selfie/Aadhaar are async:
  // they can be VERIFIED (done), still being checked (processing), failed
  // (retryable), or not yet started (open).
  final servicesDone = profile != null && profile.categoryIds.isNotEmpty;
  final profileDone = profile != null &&
      profile.headline.trim().isNotEmpty &&
      profile.hasServiceArea() &&
      (profile.serviceArea.centerLat != 0 ||
          profile.serviceArea.centerLng != 0);
  final selfieDone = verification.selfieVerified;
  final aadhaarDone = verification.governmentIdVerified;

  // [open] = not done, actionable now (becomes [current] for the first such).
  JourneyStepState intrinsic(JourneyStepId id) {
    switch (id) {
      case JourneyStepId.services:
        return servicesDone ? JourneyStepState.done : _open;
      case JourneyStepId.profile:
        return profileDone ? JourneyStepState.done : _open;
      case JourneyStepId.selfie:
        if (selfieDone) return JourneyStepState.done;
        if (verification.selfieProcessing) return JourneyStepState.processing;
        if (verification.selfieFailed) return JourneyStepState.failed;
        return _open;
      case JourneyStepId.aadhaar:
        if (!selfieDone) return JourneyStepState.locked; // gated on selfie
        if (aadhaarDone) return JourneyStepState.done;
        if (verification.governmentIdProcessing) {
          return JourneyStepState.processing;
        }
        if (verification.governmentIdFailed) return JourneyStepState.failed;
        return _open;
      case JourneyStepId.review:
        return (servicesDone && profileDone && selfieDone && aadhaarDone)
            ? _open
            : JourneyStepState.locked;
    }
  }

  JourneyStepId? nextStep;
  final steps = <JourneyStep>[];
  for (final id in JourneyStepId.values) {
    final s = intrinsic(id);
    if (s == _open) {
      // First actionable step is the one the CTA drives to.
      if (nextStep == null) {
        nextStep = id;
        steps.add(JourneyStep(id, JourneyStepState.current));
      } else {
        steps.add(JourneyStep(id, JourneyStepState.todo));
      }
    } else {
      // A failed verification is also actionable (retry) — make it the CTA
      // target if nothing earlier is pending.
      if (s == JourneyStepState.failed) nextStep ??= id;
      steps.add(JourneyStep(id, s));
    }
  }

  return BecomeProJourney(
    phase: phase,
    steps: steps,
    nextStep: nextStep,
    statusReason: '',
    anyProcessing: verification.anyProcessing,
  );
});

/// Sentinel used during derivation for "not done, actionable now". Never stored
/// on a [JourneyStep] (resolved to [current] or [todo]).
const _open = JourneyStepState.current;
