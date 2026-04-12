import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/widgets/smart_message_renderer.dart';
import 'package:vihi/shared/widgets/vihi_pressable.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

Widget _harness(
  ChatMessage message, {
  chatv1.ConversationWorkflowView? activeView,
  bool isLatestWorkflowCard = false,
  bool actionsLocked = false,
  String peerFirstName = 'Aman',
  void Function(gigv1.WorkflowCard, gigv1.WorkflowAction)?
  onWorkflowActionPressed,
  void Function(gigv1.WorkflowCard)? onGigTitlePressed,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SmartMessageRenderer(
          message: message,
          activeView: activeView,
          isLatestWorkflowCard: isLatestWorkflowCard,
          actionsLocked: actionsLocked,
          peerFirstName: peerFirstName,
          onWorkflowActionPressed: onWorkflowActionPressed,
          onGigTitlePressed: onGigTitlePressed,
        ),
      ),
    ),
  );
}

ChatMessage _workflowEventMessage({
  required int version,
  required gigv1.GigWorkflowState state,
  required gigv1.GigWorkflowViewerRole viewerRole,
}) {
  return ChatMessage(
    id: 'workflow-$version',
    text: '',
    isMe: false,
    time: DateTime.now(),
    type: MessageType.workflowEvent,
    workflowCardSnapshot: gigv1.WorkflowCard(
      workflowInstanceId: 'wf-1',
      gigId: 'gig-1',
      quoteId: 'quote-1',
      conversationId: 'conv-1',
      viewerRole: viewerRole,
      workflowState: state,
      version: Int64(version),
      gigTitle: 'MacBook repair and diagnostics',
      title: 'Backend title',
      body: 'Backend body',
      stateLabel: 'Backend state',
      price: Int64(1000),
      currency: 'INR',
    ),
    workflowInstanceId: 'wf-1',
    workflowEventId: 'evt-$version',
    workflowVersion: version,
    conversationSeq: version,
  );
}

chatv1.ConversationWorkflowView _workflowView({
  required int version,
  required gigv1.GigWorkflowState state,
  required gigv1.GigWorkflowViewerRole viewerRole,
  required List<gigv1.WorkflowAction> actions,
}) {
  return chatv1.ConversationWorkflowView(
    conversationId: 'conv-1',
    workflowInstanceId: 'wf-1',
    viewerId: 'user-1',
    workflowVersion: Int64(version),
    ribbonItem: gigv1.WorkflowRibbonItem(
      workflowInstanceId: 'wf-1',
      gigId: 'gig-1',
      quoteId: 'quote-1',
      viewerRole: viewerRole,
      workflowState: state,
      title: 'MacBook repair and diagnostics',
      stateLabel: 'Backend state',
      requiresAttention: true,
    ),
    detailCard: gigv1.WorkflowCard(
      workflowInstanceId: 'wf-1',
      gigId: 'gig-1',
      quoteId: 'quote-1',
      conversationId: 'conv-1',
      viewerRole: viewerRole,
      workflowState: state,
      version: Int64(version),
      gigTitle: 'MacBook repair and diagnostics',
      title: 'Backend title',
      body: 'Backend body',
      stateLabel: 'Backend state',
      requiresAttention: true,
      price: Int64(1000),
      currency: 'INR',
      actions: actions,
    ),
  );
}

void main() {
  testWidgets(
    'latest workflow card renders mapped copy and equal action widths',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      gigv1.WorkflowAction? tappedAction;
      gigv1.WorkflowCard? tappedTitleCard;
      final message = _workflowEventMessage(
        version: 2,
        state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE,
        viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
      );
      final activeView = _workflowView(
        version: 2,
        state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE,
        viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
        actions: [
          gigv1.WorkflowAction(
            actionType:
                gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_HIRE,
            label: 'Hire',
            style: gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY,
          ),
          gigv1.WorkflowAction(
            actionType:
                gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REJECT,
            label: 'Reject',
            style: gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_DESTRUCTIVE,
          ),
        ],
      );

      await tester.pumpWidget(
        _harness(
          message,
          activeView: activeView,
          isLatestWorkflowCard: true,
          onWorkflowActionPressed: (_, action) => tappedAction = action,
          onGigTitlePressed: (card) => tappedTitleCard = card,
        ),
      );

      expect(find.text('MacBook repair and diagnostics'), findsOneWidget);
      expect(find.text('Quote Accepted'), findsOneWidget);
      expect(
        find.text(
          "You accepted Aman's quote. Choose what you'd like to do next.",
        ),
        findsOneWidget,
      );
      expect(find.text('₹10'), findsOneWidget);
      expect(find.byIcon(Icons.open_in_new_rounded), findsOneWidget);
      expect(find.text('Hire'), findsOneWidget);
      expect(find.text('Reject'), findsOneWidget);

      final hireButton = find.ancestor(
        of: find.text('Hire'),
        matching: find.byType(VihiPressable),
      );
      final rejectButton = find.ancestor(
        of: find.text('Reject'),
        matching: find.byType(VihiPressable),
      );
      final card = find.byKey(
        const ValueKey<String>('smart-message-card:wf-1:2'),
      );
      expect(card, findsOneWidget);
      expect(
        (tester.getSize(hireButton).width - tester.getSize(rejectButton).width)
                .abs() <
            1,
        isTrue,
      );
      expect((tester.getSize(card).width - 320).abs() < 1, isTrue);

      await tester.tap(find.text('MacBook repair and diagnostics'));
      await tester.pump();
      expect(tappedTitleCard?.workflowInstanceId, 'wf-1');

      await tester.tap(find.text('Hire'));
      await tester.pump();
      expect(
        tappedAction?.actionType,
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_HIRE,
      );
    },
  );

  testWidgets(
    'stale workflow history card stays informational when view is newer',
    (tester) async {
      final message = _workflowEventMessage(
        version: 1,
        state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
        viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
      );
      final activeView = _workflowView(
        version: 3,
        state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
        viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
        actions: [
          gigv1.WorkflowAction(
            actionType: gigv1
                .GigWorkflowActionType
                .GIG_WORKFLOW_ACTION_TYPE_ACCEPT_COMPLETION,
            label: 'Accept Completion',
          ),
        ],
      );

      await tester.pumpWidget(
        _harness(message, activeView: activeView, isLatestWorkflowCard: false),
      );

      expect(find.text('Completion Requested'), findsOneWidget);
      expect(
        find.text(
          'Aman requested completion and is waiting for you to approve.',
        ),
        findsOneWidget,
      );
      expect(find.text('Approve Completion'), findsNothing);
    },
  );

  testWidgets('locked latest workflow card hides inline actions', (
    tester,
  ) async {
    final message = _workflowEventMessage(
      version: 5,
      state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
      viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
    );
    final activeView = _workflowView(
      version: 5,
      state: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
      viewerRole: gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
      actions: [
        gigv1.WorkflowAction(
          actionType: gigv1
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
          label: 'Rate and Review',
        ),
      ],
    );

    await tester.pumpWidget(
      _harness(
        message,
        activeView: activeView,
        isLatestWorkflowCard: true,
        actionsLocked: true,
      ),
    );

    expect(find.text('Leave a Review'), findsNothing);
  });
}
