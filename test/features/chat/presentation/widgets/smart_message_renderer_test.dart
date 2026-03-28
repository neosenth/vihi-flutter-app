import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/widgets/smart_message_renderer.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

Widget _harness(
  ChatMessage message, {
  void Function(gigv1.WorkflowCard, gigv1.WorkflowAction)?
  onWorkflowActionPressed,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SmartMessageRenderer(
          message: message,
          onWorkflowActionPressed: onWorkflowActionPressed,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders typed workflow cards and dispatches workflow actions', (
    tester,
  ) async {
    gigv1.WorkflowAction? tappedAction;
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
        title: 'MacBook repair',
        body: 'You were hired. Start the gig when you are ready.',
        stateLabel: 'Awaiting worker start',
        actions: [
          gigv1.WorkflowAction(
            actionType:
                gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_START_GIG,
            label: 'Start Gig',
            style: gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY,
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _harness(
        message,
        onWorkflowActionPressed: (_, action) => tappedAction = action,
      ),
    );

    expect(find.text('MacBook repair'), findsOneWidget);
    expect(find.text('Awaiting worker start'), findsOneWidget);
    expect(find.text('Start Gig'), findsOneWidget);

    await tester.tap(find.text('Start Gig'));
    await tester.pump();

    expect(
      tappedAction?.actionType,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_START_GIG,
    );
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
