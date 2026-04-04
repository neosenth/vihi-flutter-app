import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/util/user_display_name.dart';

String workflowPeerFirstName(String displayName, {String? userId}) {
  return userFirstNameOrUsername(
    displayName: displayName,
    userId: userId ?? '',
    fallback: 'They',
  );
}

String workflowActionLabel(gigv1.WorkflowAction action) {
  switch (action.actionType) {
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REQUEST_START:
      return 'Start';
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_APPROVE_START:
      return 'Accept Request';
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_COMPLETION:
      return 'Approve Completion';
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW:
      return 'Leave a Review';
    case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_OPEN_GIG:
      return 'View Gig';
    default:
      return action.label.trim().isEmpty ? 'Continue' : action.label.trim();
  }
}

String workflowHeadline(gigv1.GigWorkflowState state) {
  switch (state) {
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
      return 'Quote Accepted';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START:
      return 'Hired';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL:
      return 'Start Requested';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
      return 'Gig Started';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      return 'Completion Requested';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
      return 'Gig Completed';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_CLIENT:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_PRO:
      return 'Gig Cancelled';
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_CLIENT:
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_PRO:
      return 'Cancellation Requested';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
      return 'Gig Closed';
    default:
      return 'Gig Update';
  }
}

String workflowBody({
  required gigv1.GigWorkflowState state,
  required gigv1.GigWorkflowViewerRole viewerRole,
  required String peerFirstName,
  required bool hasReviewAction,
  String fallbackBody = '',
}) {
  switch (state) {
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
      if (viewerRole ==
          gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT) {
        return "You accepted $peerFirstName's quote. Choose what you'd like to do next.";
      }
      return "$peerFirstName accepted your quote and can hire you next.";
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START:
      if (viewerRole ==
          gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO) {
        return "You've been hired. Request to start the gig when you're ready.";
      }
      return "$peerFirstName has been hired and can request to start when ready.";
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL:
      if (viewerRole ==
          gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT) {
        return "$peerFirstName requested to start the gig. Approve when you're ready.";
      }
      return "Start requested. Waiting for $peerFirstName to approve.";
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
      if (viewerRole ==
          gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO) {
        return "Work is in progress. Request completion when you're ready.";
      }
      return "$peerFirstName accepted your start request.";
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      if (viewerRole ==
          gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT) {
        return "$peerFirstName requested completion and is waiting for you to approve.";
      }
      return "Completion requested. Waiting for $peerFirstName to approve.";
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
      return hasReviewAction
          ? 'The gig is complete. Leave a review when you are ready.'
          : 'The gig is complete.';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_CLIENT:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_PRO:
      return 'This gig was cancelled.';
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_CLIENT:
      return viewerRole ==
              gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT
          ? 'Cancellation requested. Waiting for support to review it.'
          : '$peerFirstName requested to cancel this gig. Waiting for support to review it.';
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_PRO:
      return viewerRole ==
              gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO
          ? 'Cancellation requested. Waiting for support to review it.'
          : '$peerFirstName requested to cancel this gig. Waiting for support to review it.';
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
      return 'Another quote path was chosen for this gig.';
    default:
      return _sanitizeWorkflowFallback(
        fallbackBody,
        viewerRole: viewerRole,
        peerFirstName: peerFirstName,
      );
  }
}

String workflowRibbonSubtitle({
  required gigv1.GigWorkflowState state,
  required gigv1.GigWorkflowViewerRole viewerRole,
  required String peerFirstName,
  required bool hasReviewAction,
  String fallbackBody = '',
}) {
  return workflowBody(
    state: state,
    viewerRole: viewerRole,
    peerFirstName: peerFirstName,
    hasReviewAction: hasReviewAction,
    fallbackBody: fallbackBody,
  );
}

IconData workflowIllustrationIcon(gigv1.GigWorkflowState state) {
  switch (state) {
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

@immutable
class WorkflowStagePalette {
  const WorkflowStagePalette({
    required this.cardBackground,
    required this.cardBorder,
    required this.ribbonBackground,
    required this.accent,
    required this.iconTint,
  });

  final Color cardBackground;
  final Color cardBorder;
  final Color ribbonBackground;
  final Color accent;
  final Color iconTint;
}

WorkflowStagePalette workflowPalette(gigv1.GigWorkflowState state) {
  switch (state) {
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL:
      return const WorkflowStagePalette(
        cardBackground: Color(0xFFF9EEE6),
        cardBorder: Color(0xFFF2D8C7),
        ribbonBackground: Color(0xFFF16D34),
        accent: Color(0xFFF16D34),
        iconTint: Color(0xFFF16D34),
      );
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      return const WorkflowStagePalette(
        cardBackground: Color(0xFFEAF2FF),
        cardBorder: Color(0xFFD3E2FF),
        ribbonBackground: Color(0xFF1976F3),
        accent: Color(0xFF1976F3),
        iconTint: Color(0xFF1976F3),
      );
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
      return const WorkflowStagePalette(
        cardBackground: Color(0xFFF0F8EC),
        cardBorder: Color(0xFFD8EACF),
        ribbonBackground: Color(0xFF2BAA45),
        accent: Color(0xFF2BAA45),
        iconTint: Color(0xFF2BAA45),
      );
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_CLIENT:
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_PRO:
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_CLIENT:
    case gigv1
        .GigWorkflowState
        .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_PRO:
      return const WorkflowStagePalette(
        cardBackground: Color(0xFFFFF3F2),
        cardBorder: Color(0xFFF6D1CC),
        ribbonBackground: Color(0xFFB42318),
        accent: Color(0xFFB42318),
        iconTint: Color(0xFFB42318),
      );
    case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
      return const WorkflowStagePalette(
        cardBackground: Color(0xFFF5F5F5),
        cardBorder: Color(0xFFE3E3E3),
        ribbonBackground: Color(0xFF6B7280),
        accent: Color(0xFF6B7280),
        iconTint: Color(0xFF6B7280),
      );
    default:
      return const WorkflowStagePalette(
        cardBackground: Color(0xFFF7F4F0),
        cardBorder: Color(0xFFE6DDD2),
        ribbonBackground: Color(0xFFF16D34),
        accent: AppColors.primary,
        iconTint: AppColors.primary,
      );
  }
}

String workflowPriceLabel(int amount, String currency) {
  final normalized = currency.trim().toUpperCase();
  final prefix = switch (normalized) {
    'USD' => '\$',
    'EUR' => 'EUR ',
    _ => '₹',
  };
  return '$prefix$amount';
}

String _sanitizeWorkflowFallback(
  String text, {
  required gigv1.GigWorkflowViewerRole viewerRole,
  required String peerFirstName,
}) {
  var value = text.trim();
  if (value.isEmpty) {
    return 'Open the gig for the latest update.';
  }

  value = value.replaceAll(
    RegExp(r'\bworkflow\b', caseSensitive: false),
    'gig',
  );
  if (viewerRole ==
      gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT) {
    value = value.replaceAll(
      RegExp(r'\bposter\b', caseSensitive: false),
      'you',
    );
    value = value.replaceAll(
      RegExp(r'\bclient\b', caseSensitive: false),
      'you',
    );
    value = value.replaceAll(
      RegExp(r'\bworker\b', caseSensitive: false),
      peerFirstName,
    );
    value = value.replaceAll(
      RegExp(r'\bpro\b', caseSensitive: false),
      peerFirstName,
    );
    value = value.replaceAll(
      RegExp(r'\bengineer\b', caseSensitive: false),
      peerFirstName,
    );
  } else if (viewerRole ==
      gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO) {
    value = value.replaceAll(
      RegExp(r'\bworker\b', caseSensitive: false),
      'you',
    );
    value = value.replaceAll(RegExp(r'\bpro\b', caseSensitive: false), 'you');
    value = value.replaceAll(
      RegExp(r'\bengineer\b', caseSensitive: false),
      'you',
    );
    value = value.replaceAll(
      RegExp(r'\bposter\b', caseSensitive: false),
      peerFirstName,
    );
    value = value.replaceAll(
      RegExp(r'\bclient\b', caseSensitive: false),
      peerFirstName,
    );
  }
  return value;
}
