import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/widgets/workflow_surface_presentation.dart';
import 'package:vihi/l10n/app_localizations_en.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

void main() {
  final l10n = AppLocalizationsEn();

  test('workflowPeerFirstName prefers the first token', () {
    expect(workflowPeerFirstName(l10n, 'Aman Sharma'), 'Aman');
    expect(workflowPeerFirstName(l10n, 'rohit.sharma'), 'rohit.sharma');
  });

  test('workflowActionLabel remaps chat action copy', () {
    expect(
      workflowActionLabel(
        l10n,
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_REQUEST_START,
          label: 'Request Start',
        ),
      ),
      'Start work',
    );
    expect(
      workflowActionLabel(
        l10n,
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_APPROVE_START,
          label: 'Approve Start',
        ),
      ),
      'Approve start',
    );
    expect(
      workflowActionLabel(
        l10n,
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_REQUEST_COMPLETION,
          label: 'Request completion',
        ),
      ),
      "I'm finished",
    );
    expect(
      workflowActionLabel(
        l10n,
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_ACCEPT_COMPLETION,
          label: 'Accept Completion',
        ),
        amountLabel: '₹10',
      ),
      'Pay ₹10',
    );
    expect(
      workflowActionLabel(
        l10n,
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
          label: 'Rate and Review',
        ),
      ),
      'Leave review',
    );
  });

  test('workflowBody uses names and avoids banned workflow terminology', () {
    final body = workflowBody(
      l10n: l10n,
      state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
      viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
      peerFirstName: 'Aman',
      hasReviewAction: false,
    );

    expect(
      body,
      'Aman says the work is finished. Check it, then pay to complete the gig.',
    );
    expect(body.toLowerCase(), isNot(matches(RegExp(r'\bworker\b'))));
    expect(body.toLowerCase(), isNot(matches(RegExp(r'\bposter\b'))));
    expect(body.toLowerCase(), isNot(matches(RegExp(r'\bclient\b'))));
    expect(body.toLowerCase(), isNot(matches(RegExp(r'\bpro\b'))));
    expect(body.toLowerCase(), isNot(matches(RegExp(r'\bworkflow\b'))));
  });

  test('workflowPalette matches the redesigned stage colors', () {
    final warm = workflowPalette(
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL,
    );
    final blue = workflowPalette(
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
    );
    final green = workflowPalette(
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
    );

    expect(warm.ribbonBackground, const Color(0xFFF16D34));
    expect(blue.ribbonBackground, const Color(0xFF1976F3));
    expect(green.ribbonBackground, const Color(0xFF2BAA45));
    // Light is the default; surface and text are light-mode tokens.
    expect(warm.surface, const Color(0xFFFFFFFF));
    expect(warm.headline, const Color(0xFF152033));
  });

  test('workflowPalette adapts surfaces to dark mode but keeps stage hue', () {
    final light = workflowPalette(
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS,
    );
    final dark = workflowPalette(
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS,
      brightness: Brightness.dark,
    );

    // Stage hue (accent/ribbon) is shared across brightness.
    expect(dark.accent, light.accent);
    expect(dark.ribbonBackground, const Color(0xFF1976F3));
    // Surface and text flip for dark.
    expect(dark.surface, isNot(light.surface));
    expect(dark.cardBackground, isNot(light.cardBackground));
    expect(dark.headline, const Color(0xFFF3F4F6));
    expect(dark.body, isNot(const Color(0xFF4B5563)));
  });

  test('workflowPriceLabel uses catalog-backed currency symbols', () {
    expect(workflowPriceLabel(1000, 'inr'), '₹10');
    expect(workflowPriceLabel(1000, 'usd'), '\$10');
  });

  test('workflowStagePriceLabel adds context around the amount', () {
    expect(
      workflowStagePriceLabel(
        l10n: l10n,
        state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE,
        viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
        amount: 1000,
        currency: 'inr',
      ),
      'Quote price: ₹10',
    );
    expect(
      workflowStagePriceLabel(
        l10n: l10n,
        state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
        viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO,
        amount: 1000,
        currency: 'inr',
      ),
      'Final price: ₹10',
    );
  });
}
