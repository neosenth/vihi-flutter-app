import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/widgets/smart_message_renderer.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

Widget _harness(
  ChatMessage message, {
  chatv1.ConversationWorkflowView? activeView,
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
          actionsLocked: actionsLocked,
          onWorkflowActionPressed: onWorkflowActionPressed,
          onGigTitlePressed: onGigTitlePressed,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'renders live anchor from current workflow view and dispatches actions',
    (tester) async {
      gigv1.WorkflowAction? tappedAction;
      gigv1.WorkflowCard? tappedTitleCard;
      final message = ChatMessage(
        id: 'workflow-1',
        text: '',
        isMe: false,
        time: DateTime.now(),
        type: MessageType.workflowLiveAnchor,
        workflowInstanceId: 'wf-1',
        workflowAnchorKey: 'workflow:wf-1:viewer:user-1:anchor',
        workflowVersion: 2,
      );
      final activeView = chatv1.ConversationWorkflowView(
        conversationId: 'conv-1',
        workflowInstanceId: 'wf-1',
        viewerId: 'user-1',
        workflowVersion: Int64(2),
        ribbonItem: gigv1.WorkflowRibbonItem(
          workflowInstanceId: 'wf-1',
          gigId: 'gig-1',
          quoteId: 'quote-1',
          title: 'MacBook repair and diagnostics',
          stateLabel: 'Awaiting worker start',
        ),
        detailCard: gigv1.WorkflowCard(
          workflowInstanceId: 'wf-1',
          gigId: 'gig-1',
          quoteId: 'quote-1',
          conversationId: 'conv-1',
          version: Int64(2),
          gigTitle: 'MacBook repair and diagnostics',
          title: 'Start requested',
          body: 'Start the gig when you are ready.',
          stateLabel: 'Awaiting worker start',
          actions: [
            gigv1.WorkflowAction(
              actionType: gigv1
                  .GigWorkflowActionType
                  .GIG_WORKFLOW_ACTION_TYPE_START_GIG,
              label: 'Start Gig',
              style: gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY,
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _harness(
          message,
          activeView: activeView,
          onWorkflowActionPressed: (_, action) => tappedAction = action,
          onGigTitlePressed: (card) => tappedTitleCard = card,
        ),
      );

      expect(find.text('MacBook repair and diagnostics'), findsOneWidget);
      expect(find.text('Start requested'), findsOneWidget);
      expect(find.text('Start Gig'), findsOneWidget);

      await tester.tap(find.text('MacBook repair and diagnostics'));
      await tester.pump();
      expect(tappedTitleCard?.workflowInstanceId, 'wf-1');

      await tester.tap(find.text('Start Gig'));
      await tester.pump();
      expect(
        tappedAction?.actionType,
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_START_GIG,
      );
    },
  );

  testWidgets(
    'renders immutable workflow event snapshot without live actions',
    (tester) async {
      final message = ChatMessage(
        id: 'workflow-2',
        text: '',
        isMe: false,
        time: DateTime.now(),
        type: MessageType.workflowEvent,
        workflowCardSnapshot: gigv1.WorkflowCard(
          workflowInstanceId: 'wf-2',
          gigId: 'gig-2',
          quoteId: 'quote-2',
          conversationId: 'conv-2',
          version: Int64(1),
          gigTitle: 'Home cleaning',
          title: 'Quote accepted',
          body: 'The quote was accepted.',
          stateLabel: 'Accepted',
          actions: [
            gigv1.WorkflowAction(
              actionType:
                  gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_HIRE,
              label: 'Hire',
            ),
          ],
        ),
        workflowInstanceId: 'wf-2',
        workflowEventId: 'evt-1',
        workflowVersion: 1,
      );
      final activeView = chatv1.ConversationWorkflowView(
        conversationId: 'conv-2',
        workflowInstanceId: 'wf-2',
        viewerId: 'user-1',
        workflowVersion: Int64(3),
        detailCard: gigv1.WorkflowCard(
          workflowInstanceId: 'wf-2',
          gigId: 'gig-2',
          quoteId: 'quote-2',
          conversationId: 'conv-2',
          version: Int64(3),
          gigTitle: 'Home cleaning',
          title: 'In progress',
          body: 'Work has started.',
          stateLabel: 'In progress',
        ),
      );

      await tester.pumpWidget(_harness(message, activeView: activeView));

      expect(find.text('Home cleaning'), findsOneWidget);
      expect(find.text('Hire'), findsNothing);
      expect(find.text('Quote accepted'), findsOneWidget);
    },
  );

  testWidgets('hides live anchor actions when locked', (tester) async {
    final message = ChatMessage(
      id: 'workflow-3',
      text: '',
      isMe: false,
      time: DateTime.now(),
      type: MessageType.workflowLiveAnchor,
      workflowInstanceId: 'wf-3',
    );
    final activeView = chatv1.ConversationWorkflowView(
      conversationId: 'conv-3',
      workflowInstanceId: 'wf-3',
      viewerId: 'user-1',
      workflowVersion: Int64(5),
      detailCard: gigv1.WorkflowCard(
        workflowInstanceId: 'wf-3',
        gigId: 'gig-3',
        quoteId: 'quote-3',
        conversationId: 'conv-3',
        version: Int64(5),
        gigTitle: 'AC service',
        title: 'Awaiting approval',
        stateLabel: 'Awaiting approval',
        actions: [
          gigv1.WorkflowAction(
            actionType:
                gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_START_GIG,
            label: 'Approve start',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _harness(message, activeView: activeView, actionsLocked: true),
    );

    expect(find.text('Approve start'), findsNothing);
  });
}
