import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/widgets/smart_message_renderer.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

Widget _harness(
  ChatMessage message, {
  chatv1.ConversationWorkflowProjection? activeProjection,
  void Function(gigv1.WorkflowCard, gigv1.WorkflowAction)?
  onWorkflowActionPressed,
  void Function(gigv1.WorkflowCard)? onGigTitlePressed,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SmartMessageRenderer(
          message: message,
          activeProjection: activeProjection,
          onWorkflowActionPressed: onWorkflowActionPressed,
          onGigTitlePressed: onGigTitlePressed,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'renders gig title separately and dispatches title tap plus active actions',
    (tester) async {
      gigv1.WorkflowAction? tappedAction;
      gigv1.WorkflowCard? tappedTitleCard;
      final message = ChatMessage(
        id: 'workflow-1',
        text: '',
        isMe: false,
        time: DateTime.now(),
        type: MessageType.smart,
        smartCard: gigv1.WorkflowCard(
          workflowInstanceId: 'wf-1',
          gigId: 'gig-1',
          quoteId: 'quote-1',
          conversationId: 'conv-1',
          projectionKey: 'workflow:wf-1:viewer:user-1:active',
          version: Int64(1),
          gigTitle: 'MacBook repair and diagnostics',
          title: 'Quote accepted',
          body: 'You were hired. Start the gig when you are ready.',
          stateLabel: 'Awaiting worker start',
        ),
        workflowInstanceId: 'wf-1',
        smartProjectionKey: 'workflow:wf-1:viewer:user-1:active',
        smartVersion: 1,
      );
      final activeProjection = chatv1.ConversationWorkflowProjection(
        conversationId: 'conv-1',
        workflowInstanceId: 'wf-1',
        workflowVersion: Int64(2),
        ribbonItem: gigv1.WorkflowRibbonItem(
          workflowInstanceId: 'wf-1',
          gigId: 'gig-1',
          quoteId: 'quote-1',
          title: 'MacBook repair and diagnostics',
          stateLabel: 'Awaiting worker start',
        ),
        activeCard: gigv1.WorkflowCard(
          workflowInstanceId: 'wf-1',
          gigId: 'gig-1',
          quoteId: 'quote-1',
          conversationId: 'conv-1',
          projectionKey: 'workflow:wf-1:viewer:user-1:active',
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
          activeProjection: activeProjection,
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

  testWidgets('hides inline actions for stale milestone cards', (tester) async {
    final message = ChatMessage(
      id: 'workflow-2',
      text: '',
      isMe: false,
      time: DateTime.now(),
      type: MessageType.smart,
      smartCard: gigv1.WorkflowCard(
        workflowInstanceId: 'wf-2',
        gigId: 'gig-2',
        quoteId: 'quote-2',
        conversationId: 'conv-2',
        projectionKey: 'workflow:wf-2:milestone:1',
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
      smartProjectionKey: 'workflow:wf-2:milestone:1',
      smartVersion: 1,
    );
    final activeProjection = chatv1.ConversationWorkflowProjection(
      conversationId: 'conv-2',
      workflowInstanceId: 'wf-2',
      workflowVersion: Int64(3),
      activeCard: gigv1.WorkflowCard(
        workflowInstanceId: 'wf-2',
        gigId: 'gig-2',
        quoteId: 'quote-2',
        conversationId: 'conv-2',
        projectionKey: 'workflow:wf-2:viewer:user-1:active',
        version: Int64(3),
        gigTitle: 'Home cleaning',
        title: 'In progress',
        body: 'Work has started.',
        stateLabel: 'In progress',
      ),
    );

    await tester.pumpWidget(
      _harness(message, activeProjection: activeProjection),
    );

    expect(find.text('Home cleaning'), findsOneWidget);
    expect(find.text('Hire'), findsNothing);
    expect(find.text('Quote accepted'), findsOneWidget);
  });

  testWidgets('ignores smart messages without a workflow card', (tester) async {
    final message = ChatMessage(
      id: 'legacy-smart',
      text: '',
      isMe: false,
      time: DateTime.now(),
      type: MessageType.smart,
    );

    await tester.pumpWidget(_harness(message));

    expect(find.byType(InkWell), findsNothing);
    expect(find.text('Start Gig'), findsNothing);
  });
}
