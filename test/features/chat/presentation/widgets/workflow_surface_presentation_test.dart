import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/widgets/workflow_surface_presentation.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

void main() {
  test('workflowPeerFirstName prefers the first token', () {
    expect(workflowPeerFirstName('Aman Sharma'), 'Aman');
    expect(workflowPeerFirstName('rohit.sharma'), 'rohit.sharma');
  });

  test('workflowActionLabel remaps chat action copy', () {
    expect(
      workflowActionLabel(
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_REQUEST_START,
          label: 'Request Start',
        ),
      ),
      'Start',
    );
    expect(
      workflowActionLabel(
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_APPROVE_START,
          label: 'Approve Start',
        ),
      ),
      'Accept Request',
    );
    expect(
      workflowActionLabel(
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
          label: 'Rate and Review',
        ),
      ),
      'Leave a Review',
    );
  });

  test('workflowBody uses names and avoids banned workflow terminology', () {
    final body = workflowBody(
      state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
      viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
      peerFirstName: 'Aman',
      hasReviewAction: false,
      fallbackBody: 'The pro requested completion for this workflow.',
    );

    expect(
      body,
      'Aman requested completion and is waiting for you to approve.',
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
  });

  test('workflowPriceLabel uses catalog-backed currency symbols', () {
    expect(workflowPriceLabel(1000, 'inr'), '₹10');
    expect(workflowPriceLabel(1000, 'usd'), '\$10');
  });
}
