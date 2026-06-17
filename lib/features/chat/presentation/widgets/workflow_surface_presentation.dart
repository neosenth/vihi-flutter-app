import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/util/currency_catalog.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../l10n/app_localizations.dart';

String workflowPeerFirstName(
  AppLocalizations l10n,
  String displayName, {
  String? userId,
}) {
  return userFirstNameOrUsername(
    displayName: displayName,
    userId: userId ?? '',
    fallback: l10n.workflowPeerFallbackName,
  );
}

String workflowActionLabel(
  AppLocalizations l10n,
  gigv1.WorkflowAction action, {
  String? amountLabel,
}) {
  switch (action.actionType) {
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REQUEST_START:
      return l10n.workflowActionRequestStart;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_APPROVE_START:
      return l10n.workflowActionApproveStart;
    case gigv1
        .GigWorkflowActionType
        .GIG_WORKFLOW_ACTION_TYPE_REQUEST_COMPLETION:
      return l10n.workflowActionImFinished;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_COMPLETION:
      return amountLabel == null || amountLabel.trim().isEmpty
          ? l10n.workflowActionPay
          : l10n.workflowActionPayAmount(amountLabel.trim());
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW:
      return l10n.workflowActionLeaveReview;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_OPEN_GIG:
      return l10n.workflowActionViewGig;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REJECT:
      return l10n.workflowActionDeclineQuote;
    case gigv1
        .GigWorkflowActionType
        .GIG_WORKFLOW_ACTION_TYPE_CONFIRM_COMPLETION_OTP:
      return l10n.workflowActionEnterCode;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REPORT_NOT_PAID:
      return l10n.workflowActionReportNotPaid;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_PROPOSE_PRICE:
      return l10n.workflowActionProposePrice;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_PRICE:
      return l10n.workflowActionAcceptPrice;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_DECLINE_PRICE:
      return l10n.workflowActionDeclinePrice;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_CANCEL_PRICE:
      return l10n.workflowActionCancelPrice;
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_PAY_ADVANCE:
      return amountLabel == null || amountLabel.trim().isEmpty
          ? l10n.workflowActionPayAdvance
          : l10n.workflowActionPayAdvanceAmount(amountLabel.trim());
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RAISE_DISPUTE:
      return l10n.workflowActionRaiseDispute;
    default:
      return action.label.trim().isEmpty
          ? l10n.workflowActionContinue
          : action.label.trim();
  }
}

/// Whether [eventType] is a price-negotiation milestone that renders as its own
/// dedicated card instead of a generic workflow-state card.
bool isWorkflowPriceEvent(String? eventType) {
  switch (eventType) {
    case 'workflow.price_proposed':
    case 'workflow.price_accepted':
    case 'workflow.price_declined':
    case 'workflow.price_cancelled':
      return true;
    default:
      return false;
  }
}

String workflowPriceEventHeadline(AppLocalizations l10n, String eventType) {
  switch (eventType) {
    case 'workflow.price_proposed':
      return l10n.workflowPriceEventProposedTitle;
    case 'workflow.price_accepted':
      return l10n.workflowPriceEventAcceptedTitle;
    case 'workflow.price_declined':
      return l10n.workflowPriceEventDeclinedTitle;
    case 'workflow.price_cancelled':
      return l10n.workflowPriceEventCancelledTitle;
    default:
      return l10n.workflowHeadlineUpdate;
  }
}

String workflowPriceEventBody(
  AppLocalizations l10n,
  String eventType, {
  required String peerFirstName,
  String amountLabel = '',
}) {
  final amount = amountLabel.trim();
  switch (eventType) {
    case 'workflow.price_proposed':
      return amount.isEmpty
          ? l10n.workflowPriceEventProposedBodyPlain(peerFirstName)
          : l10n.workflowPriceEventProposedBody(peerFirstName, amount);
    case 'workflow.price_accepted':
      return amount.isEmpty
          ? l10n.workflowPriceEventAcceptedBodyPlain
          : l10n.workflowPriceEventAcceptedBody(amount);
    case 'workflow.price_declined':
      return l10n.workflowPriceEventDeclinedBody;
    case 'workflow.price_cancelled':
      return l10n.workflowPriceEventCancelledBody;
    default:
      return l10n.workflowBodyFallback;
  }
}

IconData workflowPriceEventIcon(String eventType) {
  switch (eventType) {
    case 'workflow.price_accepted':
      return Icons.price_check_rounded;
    case 'workflow.price_declined':
    case 'workflow.price_cancelled':
      return Icons.money_off_rounded;
    default:
      return Icons.sell_rounded;
  }
}

/// Reuses an existing stage palette to tint a price-event card: accepted reads
/// green, declined/cancelled red, proposed keeps the current stage hue.
gigv1.GigWorkflowState workflowPriceEventPaletteState(
  String eventType,
  gigv1.GigWorkflowState fallback,
) {
  switch (eventType) {
    case 'workflow.price_accepted':
      return gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED;
    case 'workflow.price_declined':
    case 'workflow.price_cancelled':
      return gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_PRO;
    default:
      return fallback;
  }
}

String workflowHeadline(AppLocalizations l10n, gigv1.GigWorkflowState state) {
  switch (state) {
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
      return l10n.workflowHeadlineQuoteAccepted;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_ADVANCE_PAYMENT:
      return l10n.workflowHeadlineAwaitingAdvance;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_DISPUTE_RAISED:
      return l10n.workflowHeadlineDisputeRaised;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START:
      return l10n.workflowHeadlineHireConfirmed;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL:
      return l10n.workflowHeadlineStartRequested;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
      return l10n.workflowHeadlineInProgress;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      return l10n.workflowHeadlineWorkFinished;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
      return l10n.workflowHeadlineCompleted;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_CLIENT:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_PRO:
      return l10n.workflowHeadlineCancelled;
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_CLIENT:
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_PRO:
      return l10n.workflowHeadlineCancellationRequested;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
      return l10n.workflowHeadlineSuperseded;
    default:
      return l10n.workflowHeadlineUpdate;
  }
}

String workflowBody({
  required AppLocalizations l10n,
  required gigv1.GigWorkflowState state,
  required gigv1.GigWorkflowViewerRole viewerRole,
  required String peerFirstName,
  required bool hasReviewAction,
  String priceLabel = '',
  bool notPaidReported = false,
}) {
  final trimmedPrice = priceLabel.trim();
  final isClient =
      viewerRole == gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT;
  final isPro =
      viewerRole == gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO;
  switch (state) {
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
      return isClient
          ? l10n.workflowBodyAwaitingHireClient(peerFirstName)
          : l10n.workflowBodyAwaitingHirePro(peerFirstName);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_ADVANCE_PAYMENT:
      return isClient
          ? (trimmedPrice.isEmpty
                ? l10n.workflowBodyAwaitingAdvanceClient(peerFirstName)
                : l10n.workflowBodyAwaitingAdvanceClientWithPrice(
                    peerFirstName,
                    trimmedPrice,
                  ))
          : l10n.workflowBodyAwaitingAdvancePro(peerFirstName);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_DISPUTE_RAISED:
      return l10n.workflowBodyDisputeRaised(peerFirstName);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START:
      return isPro
          ? l10n.workflowBodyAwaitingStartPro(peerFirstName)
          : l10n.workflowBodyAwaitingStartClient(peerFirstName);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL:
      return isClient
          ? l10n.workflowBodyStartApprovalClient(peerFirstName)
          : l10n.workflowBodyStartApprovalPro(peerFirstName);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
      return isPro
          ? l10n.workflowBodyInProgressPro(peerFirstName)
          : l10n.workflowBodyInProgressClient(peerFirstName);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      if (notPaidReported) {
        return isClient
            ? l10n.workflowBodyNotPaidClient(peerFirstName)
            : l10n.workflowBodyNotPaidPro(peerFirstName);
      }
      if (isClient) {
        return trimmedPrice.isEmpty
            ? l10n.workflowBodyFinishedClient(peerFirstName)
            : l10n.workflowBodyFinishedClientWithPrice(
                peerFirstName,
                trimmedPrice,
              );
      }
      return l10n.workflowBodyFinishedPro(peerFirstName);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
      return hasReviewAction
          ? l10n.workflowBodyCompletedReview
          : l10n.workflowBodyCompleted;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_CLIENT:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_PRO:
      return l10n.workflowBodyCancelled;
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_CLIENT:
      return isClient
          ? l10n.workflowBodyCancellationRequestedSelf
          : l10n.workflowBodyCancellationRequestedPeer(peerFirstName);
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_PRO:
      return isPro
          ? l10n.workflowBodyCancellationRequestedSelf
          : l10n.workflowBodyCancellationRequestedPeer(peerFirstName);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
      return l10n.workflowBodySuperseded(peerFirstName);
    default:
      // Unknown (newer) workflow state: render a localized generic prompt
      // instead of trusting backend display copy.
      return l10n.workflowBodyFallback;
  }
}

String workflowRibbonSubtitle({
  required AppLocalizations l10n,
  required gigv1.GigWorkflowState state,
  required gigv1.GigWorkflowViewerRole viewerRole,
  required String peerFirstName,
  required bool hasReviewAction,
  String priceLabel = '',
  bool notPaidReported = false,
}) {
  return workflowBody(
    l10n: l10n,
    state: state,
    viewerRole: viewerRole,
    peerFirstName: peerFirstName,
    hasReviewAction: hasReviewAction,
    priceLabel: priceLabel,
    notPaidReported: notPaidReported,
  );
}

IconData workflowIllustrationIcon(gigv1.GigWorkflowState state) {
  switch (state) {
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_ADVANCE_PAYMENT:
      return Icons.lock_rounded;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_DISPUTE_RAISED:
      return Icons.gavel_rounded;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL:
      return Icons.business_center_rounded;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      return Icons.hourglass_top_rounded;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
      return Icons.check_circle_rounded;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_CLIENT:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_PRO:
      return Icons.cancel_rounded;
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_CLIENT:
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_PRO:
      return Icons.support_agent_rounded;
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
      return Icons.do_not_disturb_alt_rounded;
    default:
      return Icons.work_outline_rounded;
  }
}

/// Corner-radius tokens for the workflow surfaces, so the card, ribbon button,
/// dialog, and inline notices stay visually consistent.
class WorkflowRadii {
  WorkflowRadii._();
  static const double card = 24;
  static const double dialog = 28;
  static const double notice = 14;
  static const double pill = 999;
  static const double thumb = 12;
}

/// One workflow stage's colors. Stage hue (accent/ribbon/icon) is shared across
/// brightness; surface/border/text tokens adapt to light vs dark.
@immutable
class WorkflowStagePalette {
  const WorkflowStagePalette({
    required this.cardBackground,
    required this.cardBorder,
    required this.ribbonBackground,
    required this.accent,
    required this.iconTint,
    required this.headline,
    required this.body,
    required this.surface,
    required this.noticeBackground,
    required this.noticeBorder,
    required this.noticeForeground,
  });

  final Color cardBackground;
  final Color cardBorder;
  final Color ribbonBackground;
  final Color accent;
  final Color iconTint;

  /// Primary text on the card (headline, gig title).
  final Color headline;

  /// Secondary text on the card (body copy, captions).
  final Color body;

  /// Opaque surface for the details dialog container.
  final Color surface;

  /// Amber-style inline notice (completion code, price proposal, proof hint).
  final Color noticeBackground;
  final Color noticeBorder;
  final Color noticeForeground;
}

/// Stage hue triplet (background tint, border, solid accent) — these are the
/// values asserted by the golden test and reused to derive both brightness
/// variants.
class _StageHue {
  const _StageHue(this.lightBackground, this.lightBorder, this.accent);
  final Color lightBackground;
  final Color lightBorder;
  final Color accent;
}

const _hueWarm = _StageHue(
  Color(0xFFF9EEE6),
  Color(0xFFF2D8C7),
  Color(0xFFF16D34),
);
const _hueBlue = _StageHue(
  Color(0xFFEAF2FF),
  Color(0xFFD3E2FF),
  Color(0xFF1976F3),
);
const _hueGreen = _StageHue(
  Color(0xFFF0F8EC),
  Color(0xFFD8EACF),
  Color(0xFF2BAA45),
);
const _hueRed = _StageHue(
  Color(0xFFFFF3F2),
  Color(0xFFF6D1CC),
  Color(0xFFB42318),
);
const _hueGrey = _StageHue(
  Color(0xFFF5F5F5),
  Color(0xFFE3E3E3),
  Color(0xFF6B7280),
);
const _hueNeutral = _StageHue(
  Color(0xFFF7F4F0),
  Color(0xFFE6DDD2),
  AppColors.primary,
);

WorkflowStagePalette _paletteFromHue(_StageHue hue, Brightness brightness) {
  if (brightness == Brightness.dark) {
    // Tint the dark surface toward the stage hue without washing out text.
    final tint = Color.alphaBlend(hue.accent.withValues(alpha: 0.16), const Color(0xFF1B1D21));
    final border = Color.alphaBlend(hue.accent.withValues(alpha: 0.40), const Color(0xFF2A2D33));
    return WorkflowStagePalette(
      cardBackground: tint,
      cardBorder: border,
      ribbonBackground: hue.accent,
      accent: hue.accent,
      iconTint: hue.accent,
      headline: const Color(0xFFF3F4F6),
      body: const Color(0xFFC2C7D0),
      surface: const Color(0xFF202329),
      noticeBackground: Color.alphaBlend(
        const Color(0xFFFFC107).withValues(alpha: 0.16),
        const Color(0xFF202329),
      ),
      noticeBorder: const Color(0xFF5C4D1E),
      noticeForeground: const Color(0xFFF1D98C),
    );
  }
  return WorkflowStagePalette(
    cardBackground: hue.lightBackground,
    cardBorder: hue.lightBorder,
    ribbonBackground: hue.accent,
    accent: hue.accent,
    iconTint: hue.accent,
    headline: const Color(0xFF152033),
    body: const Color(0xFF4B5563),
    surface: Colors.white,
    noticeBackground: const Color(0xFFFFF8E1),
    noticeBorder: const Color(0xFFF5E3A6),
    noticeForeground: const Color(0xFF8A6D1A),
  );
}

WorkflowStagePalette workflowPalette(
  gigv1.GigWorkflowState state, {
  Brightness brightness = Brightness.light,
}) {
  switch (state) {
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL:
      return _paletteFromHue(_hueWarm, brightness);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_ADVANCE_PAYMENT:
      return _paletteFromHue(_hueWarm, brightness);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_DISPUTE_RAISED:
      return _paletteFromHue(_hueRed, brightness);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      return _paletteFromHue(_hueBlue, brightness);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
      return _paletteFromHue(_hueGreen, brightness);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_CLIENT:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_PRO:
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_CLIENT:
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_PRO:
      return _paletteFromHue(_hueRed, brightness);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
      return _paletteFromHue(_hueGrey, brightness);
    default:
      return _paletteFromHue(_hueNeutral, brightness);
  }
}

String workflowPriceLabel(int amount, String currency) {
  if (amount <= 0) {
    return '—';
  }
  return formatMinorCurrencyAmountWithCatalog(amount, currency);
}

/// A compact escrow-status descriptor for the ribbon/dialog chip, or null when
/// there is no money state worth surfacing (unspecified / none). Tracks the
/// advance through escrow: pending → held → paid out (plus refund/fail).
({String label, Color color, IconData icon})? workflowEscrowChip(
  AppLocalizations l10n,
  gigv1.PaymentStatus status,
) {
  switch (status) {
    case gigv1.PaymentStatus.PAYMENT_STATUS_ADVANCE_PENDING:
      return (
        label: l10n.escrowChipPending,
        color: AppColors.warning,
        icon: Icons.hourglass_top_rounded,
      );
    case gigv1.PaymentStatus.PAYMENT_STATUS_ADVANCE_PAID:
    case gigv1.PaymentStatus.PAYMENT_STATUS_ESCROW_HELD:
      return (
        label: l10n.escrowChipHeld,
        color: AppColors.primary,
        icon: Icons.lock_rounded,
      );
    case gigv1.PaymentStatus.PAYMENT_STATUS_PAYOUT_PENDING:
      return (
        label: l10n.escrowChipReleasing,
        color: AppColors.primary,
        icon: Icons.sync_rounded,
      );
    case gigv1.PaymentStatus.PAYMENT_STATUS_PAID_OUT:
      return (
        label: l10n.escrowChipPaidOut,
        color: AppColors.success,
        icon: Icons.verified_rounded,
      );
    case gigv1.PaymentStatus.PAYMENT_STATUS_REFUNDED:
      return (
        label: l10n.escrowChipRefunded,
        color: AppColors.textSecondary,
        icon: Icons.undo_rounded,
      );
    case gigv1.PaymentStatus.PAYMENT_STATUS_FAILED:
      return (
        label: l10n.escrowChipFailed,
        color: AppColors.error,
        icon: Icons.error_outline_rounded,
      );
    default:
      return null;
  }
}

/// A small pill rendering a [workflowEscrowChip] descriptor. Renders nothing
/// when [status] has no surfaceable money state.
class WorkflowEscrowChip extends StatelessWidget {
  const WorkflowEscrowChip({
    super.key,
    required this.status,
    this.onColoredSurface = false,
  });

  final gigv1.PaymentStatus status;

  /// When true, render a white pill (for the colored ribbon background) instead
  /// of the translucent-tinted pill used on light surfaces (dialog/card).
  final bool onColoredSurface;

  @override
  Widget build(BuildContext context) {
    final chip = workflowEscrowChip(
      AppLocalizations.of(context)!,
      status,
    );
    if (chip == null) return const SizedBox.shrink();
    final background = onColoredSurface
        ? Colors.white.withValues(alpha: 0.92)
        : chip.color.withValues(alpha: 0.12);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(WorkflowRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(chip.icon, size: 13, color: chip.color),
          const SizedBox(width: 4),
          Text(
            chip.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: chip.color,
            ),
          ),
        ],
      ),
    );
  }
}

String workflowStagePriceLabel({
  required AppLocalizations l10n,
  required gigv1.GigWorkflowState state,
  required gigv1.GigWorkflowViewerRole viewerRole,
  required int amount,
  required String currency,
}) {
  if (amount <= 0) {
    return '';
  }
  final price = workflowPriceLabel(amount, currency);
  switch (state) {
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
      return l10n.workflowPriceQuote(price);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
      return l10n.workflowPriceFinal(price);
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
      return viewerRole ==
              gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO
          ? l10n.workflowPriceYourQuote(price)
          : l10n.workflowPriceThisQuote(price);
    default:
      return l10n.workflowPriceGeneric(price);
  }
}
