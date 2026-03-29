import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/widgets/smart_message_renderer.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

Widget _harness(
  ChatMessage message, {
  chatv1.ConversationWorkflowView? activeView,
  bool isLatestWorkflowCard = false,
  bool actionsLocked = false,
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
          onWorkflowActionPressed: onWorkflowActionPressed,
          onGigTitlePressed: onGigTitlePressed,
        ),
      ),
    ),
  );
}

ChatMessage _workflowEventMessage({
  required int version,
  String title = 'Quote accepted',
  String body = 'This quote was accepted.',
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
      version: Int64(version),
      gigTitle: 'MacBook repair and diagnostics',
      title: title,
      body: body,
      stateLabel: 'Awaiting hire',
    ),
    workflowInstanceId: 'wf-1',
    workflowEventId: 'evt-$version',
    workflowVersion: version,
    conversationSeq: version,
  );
}

chatv1.ConversationWorkflowView _workflowView({
  required int version,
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
      title: 'MacBook repair and diagnostics',
      stateLabel: 'Awaiting hire',
      requiresAttention: true,
    ),
    detailCard: gigv1.WorkflowCard(
      workflowInstanceId: 'wf-1',
      gigId: 'gig-1',
      quoteId: 'quote-1',
      conversationId: 'conv-1',
      version: Int64(version),
      gigTitle: 'MacBook repair and diagnostics',
      title: 'MacBook repair and diagnostics',
      body: 'Choose whether to hire or reject this path.',
      stateLabel: 'Awaiting hire',
      requiresAttention: true,
      actions: actions,
    ),
  );
}

void main() {
  testWidgets(
    'latest workflow card merges current view actions and keeps milestone headline',
    (tester) async {
      gigv1.WorkflowAction? tappedAction;
      gigv1.WorkflowCard? tappedTitleCard;
      final message = _workflowEventMessage(version: 2);
      final activeView = _workflowView(
        version: 2,
        actions: [
          gigv1.WorkflowAction(
            actionType:
                gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_HIRE,
            label: 'Hire',
            style: gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY,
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
      expect(find.text('Quote accepted'), findsOneWidget);
      expect(find.text('Choose whether to hire or reject this path.'), findsOneWidget);
      expect(find.text('Hire'), findsOneWidget);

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
    'stale workflow history card stays informational when active view is newer',
    (tester) async {
      final message = _workflowEventMessage(
        version: 1,
        title: 'Quote accepted',
        body: 'This quote was accepted.',
      );
      final activeView = _workflowView(
        version: 3,
        actions: [
          gigv1.WorkflowAction(
            actionType: gigv1
                .GigWorkflowActionType
                .GIG_WORKFLOW_ACTION_TYPE_REQUEST_START,
            label: 'Request Start',
          ),
        ],
      );

      await tester.pumpWidget(
        _harness(
          message,
          activeView: activeView,
          isLatestWorkflowCard: false,
        ),
      );

      expect(find.text('Quote accepted'), findsOneWidget);
      expect(find.text('This quote was accepted.'), findsOneWidget);
      expect(find.text('Request Start'), findsNothing);
    },
  );

  testWidgets('locked latest workflow card hides inline actions', (tester) async {
    final message = _workflowEventMessage(version: 5, title: 'Gig completed');
    final activeView = _workflowView(
      version: 5,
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

    expect(find.text('Rate and Review'), findsNothing);
  });
}
