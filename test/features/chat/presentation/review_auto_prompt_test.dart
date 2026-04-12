import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/review_auto_prompt.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

void main() {
  group('reviewAutoPromptCandidateForMessage', () {
    test('returns candidate for inbound completed workflow message', () {
      final message = ChatMessage(
        id: 'msg-1',
        isMe: false,
        time: DateTime(2026, 1, 1, 10),
        type: MessageType.workflowEvent,
        workflowInstanceId: 'workflow-1',
        workflowVersion: 4,
        workflowCardSnapshot: gigv1.WorkflowCard(
          workflowInstanceId: 'workflow-1',
          gigId: 'gig-1',
          workflowState: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
          version: fixnum.Int64(4),
          actions: [
            gigv1.WorkflowAction(
              actionType: gigv1
                  .GigWorkflowActionType
                  .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
              label: 'Leave a Review',
            ),
          ],
        ),
      );

      final candidate = reviewAutoPromptCandidateForMessage(
        message: message,
        workflowViews: const <chatpb.ConversationWorkflowView>[],
      );

      expect(candidate, isNotNull);
      expect(candidate!.gigId, 'gig-1');
      expect(candidate.workflowKey, 'workflow-1:4');
    });

    test('falls back to workflow view when card snapshot is thin', () {
      final message = ChatMessage(
        id: 'msg-2',
        isMe: false,
        time: DateTime(2026, 1, 1, 10, 5),
        type: MessageType.workflowEvent,
        workflowInstanceId: 'workflow-2',
        workflowVersion: 6,
        workflowCardSnapshot: gigv1.WorkflowCard(
          workflowInstanceId: 'workflow-2',
          version: fixnum.Int64(6),
        ),
      );

      final candidate = reviewAutoPromptCandidateForMessage(
        message: message,
        workflowViews: [
          chatpb.ConversationWorkflowView(
            workflowInstanceId: 'workflow-2',
            gigId: 'gig-2',
            workflowVersion: fixnum.Int64(6),
            ribbonItem: gigv1.WorkflowRibbonItem(
              workflowInstanceId: 'workflow-2',
              gigId: 'gig-2',
              workflowState:
                  gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
              version: fixnum.Int64(6),
              primaryAction: gigv1.WorkflowAction(
                actionType: gigv1
                    .GigWorkflowActionType
                    .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
                label: 'Leave a Review',
              ),
            ),
            detailCard: gigv1.WorkflowCard(
              workflowInstanceId: 'workflow-2',
              gigId: 'gig-2',
              workflowState:
                  gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
              version: fixnum.Int64(6),
            ),
          ),
        ],
      );

      expect(candidate, isNotNull);
      expect(candidate!.gigId, 'gig-2');
      expect(candidate.workflowKey, 'workflow-2:6');
    });

    test('returns null for outgoing or non-review workflow messages', () {
      final outgoing = ChatMessage(
        id: 'msg-3',
        isMe: true,
        time: DateTime(2026, 1, 1, 10, 10),
        type: MessageType.workflowEvent,
        workflowInstanceId: 'workflow-3',
      );
      final noReview = ChatMessage(
        id: 'msg-4',
        isMe: false,
        time: DateTime(2026, 1, 1, 10, 11),
        type: MessageType.workflowEvent,
        workflowInstanceId: 'workflow-4',
        workflowCardSnapshot: gigv1.WorkflowCard(
          workflowInstanceId: 'workflow-4',
          gigId: 'gig-4',
          workflowState: gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
          version: fixnum.Int64(7),
        ),
      );

      expect(
        reviewAutoPromptCandidateForMessage(
          message: outgoing,
          workflowViews: const <chatpb.ConversationWorkflowView>[],
        ),
        isNull,
      );
      expect(
        reviewAutoPromptCandidateForMessage(
          message: noReview,
          workflowViews: const <chatpb.ConversationWorkflowView>[],
        ),
        isNull,
      );
    });
  });

  group('reviewAutoPromptCandidateForUnreadMessages', () {
    test('prefers newest unread reviewable workflow message', () {
      final candidate = reviewAutoPromptCandidateForUnreadMessages(
        messages: [
          ChatMessage(
            id: 'old',
            isMe: false,
            readByMe: false,
            time: DateTime(2026, 1, 1, 10),
            type: MessageType.workflowEvent,
            workflowInstanceId: 'workflow-old',
            workflowVersion: 2,
            workflowCardSnapshot: gigv1.WorkflowCard(
              workflowInstanceId: 'workflow-old',
              gigId: 'gig-old',
              workflowState:
                  gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
              version: fixnum.Int64(2),
              actions: [
                gigv1.WorkflowAction(
                  actionType: gigv1
                      .GigWorkflowActionType
                      .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
                ),
              ],
            ),
          ),
          ChatMessage(
            id: 'new',
            isMe: false,
            readByMe: false,
            time: DateTime(2026, 1, 1, 11),
            type: MessageType.workflowEvent,
            workflowInstanceId: 'workflow-new',
            workflowVersion: 3,
            workflowCardSnapshot: gigv1.WorkflowCard(
              workflowInstanceId: 'workflow-new',
              gigId: 'gig-new',
              workflowState:
                  gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
              version: fixnum.Int64(3),
              actions: [
                gigv1.WorkflowAction(
                  actionType: gigv1
                      .GigWorkflowActionType
                      .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
                ),
              ],
            ),
          ),
        ],
        workflowViews: const <chatpb.ConversationWorkflowView>[],
      );

      expect(candidate, isNotNull);
      expect(candidate!.gigId, 'gig-new');
      expect(candidate.workflowKey, 'workflow-new:3');
    });

    test('ignores read workflow messages on initial scan', () {
      final candidate = reviewAutoPromptCandidateForUnreadMessages(
        messages: [
          ChatMessage(
            id: 'read',
            isMe: false,
            readByMe: true,
            time: DateTime(2026, 1, 1, 12),
            type: MessageType.workflowEvent,
            workflowInstanceId: 'workflow-read',
            workflowVersion: 5,
            workflowCardSnapshot: gigv1.WorkflowCard(
              workflowInstanceId: 'workflow-read',
              gigId: 'gig-read',
              workflowState:
                  gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED,
              version: fixnum.Int64(5),
              actions: [
                gigv1.WorkflowAction(
                  actionType: gigv1
                      .GigWorkflowActionType
                      .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
                ),
              ],
            ),
          ),
        ],
        workflowViews: const <chatpb.ConversationWorkflowView>[],
      );

      expect(candidate, isNull);
    });
  });
}
