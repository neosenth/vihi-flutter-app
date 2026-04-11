import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/inbox_workflow_summary_logic.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigpb;

chatpb.ConversationWorkflowSummary _summary({
  required int live,
  required int ongoing,
  required int attention,
  required gigpb.GigWorkflowState state,
  required bool requiresAttention,
  required int updatedAt,
}) {
  return chatpb.ConversationWorkflowSummary(
    liveWorkflowCount: live,
    ongoingWorkflowCount: ongoing,
    attentionWorkflowCount: attention,
    topWorkflowState: state,
    topRequiresAttention: requiresAttention,
    topUpdatedAt: Int64(updatedAt),
  );
}

void main() {
  test('maps inbox filters to server request fields', () {
    expect(conversationRequestForInboxFilter(InboxFilter.all), (
      unreadOnly: false,
      scope: chatpb.ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
    ));
    expect(conversationRequestForInboxFilter(InboxFilter.unread), (
      unreadOnly: true,
      scope: chatpb.ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
    ));
    expect(conversationRequestForInboxFilter(InboxFilter.gigs), (
      unreadOnly: false,
      scope: chatpb.ConversationListScope.CONVERSATION_LIST_SCOPE_GIGS,
    ));
  });

  test('merges workflow summaries and keeps the strongest top marker', () {
    final current = _summary(
      live: 1,
      ongoing: 1,
      attention: 0,
      state: gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS,
      requiresAttention: false,
      updatedAt: 100,
    );
    final incoming = _summary(
      live: 2,
      ongoing: 2,
      attention: 1,
      state: gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
      requiresAttention: true,
      updatedAt: 200,
    );

    final merged = mergeInboxWorkflowSummaries(current, incoming);
    expect(merged, isNotNull);
    expect(merged!.liveWorkflowCount, 3);
    expect(merged.ongoingWorkflowCount, 3);
    expect(merged.attentionWorkflowCount, 1);
    expect(
      merged.topWorkflowState,
      gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
    );
    expect(merged.topRequiresAttention, isTrue);
    expect(merged.topUpdatedAt.toInt(), 200);
  });

  test('matches conversations against unread and gigs filters', () {
    final gigsConversation = chatpb.Conversation(
      id: 'conv-gigs',
      workflowSummary: _summary(
        live: 1,
        ongoing: 1,
        attention: 0,
        state: gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS,
        requiresAttention: false,
        updatedAt: 200,
      ),
    );
    final plainConversation = chatpb.Conversation(id: 'conv-plain');

    expect(
      conversationMatchesInboxFilter(
        filter: InboxFilter.unread,
        conversation: plainConversation,
        unreadCount: 1,
      ),
      isTrue,
    );
    expect(
      conversationMatchesInboxFilter(
        filter: InboxFilter.unread,
        conversation: plainConversation,
        unreadCount: 0,
      ),
      isFalse,
    );
    expect(
      conversationMatchesInboxFilter(
        filter: InboxFilter.gigs,
        conversation: gigsConversation,
        unreadCount: 0,
      ),
      isTrue,
    );
    expect(
      conversationMatchesInboxFilter(
        filter: InboxFilter.gigs,
        conversation: plainConversation,
        unreadCount: 0,
      ),
      isFalse,
    );
  });
}
