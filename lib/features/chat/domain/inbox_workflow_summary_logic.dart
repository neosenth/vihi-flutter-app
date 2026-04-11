import 'package:protobuf/protobuf.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

enum InboxFilter { all, unread, gigs }

({bool unreadOnly, chatpb.ConversationListScope scope})
conversationRequestForInboxFilter(InboxFilter filter) {
  switch (filter) {
    case InboxFilter.unread:
      return (
        unreadOnly: true,
        scope: chatpb.ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
      );
    case InboxFilter.gigs:
      return (
        unreadOnly: false,
        scope: chatpb.ConversationListScope.CONVERSATION_LIST_SCOPE_GIGS,
      );
    case InboxFilter.all:
      return (
        unreadOnly: false,
        scope: chatpb.ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
      );
  }
}

int compareInboxWorkflowSummaries(
  chatpb.ConversationWorkflowSummary left,
  chatpb.ConversationWorkflowSummary right,
) {
  final attentionCompare =
      (right.topRequiresAttention ? 1 : 0) -
      (left.topRequiresAttention ? 1 : 0);
  if (attentionCompare != 0) {
    return attentionCompare;
  }

  final updatedCompare = right.topUpdatedAt.toInt().compareTo(
    left.topUpdatedAt.toInt(),
  );
  if (updatedCompare != 0) {
    return updatedCompare;
  }

  final stateCompare = right.topWorkflowState.value.compareTo(
    left.topWorkflowState.value,
  );
  if (stateCompare != 0) {
    return stateCompare;
  }

  final liveCompare = right.liveWorkflowCount.compareTo(left.liveWorkflowCount);
  if (liveCompare != 0) {
    return liveCompare;
  }

  return right.ongoingWorkflowCount.compareTo(left.ongoingWorkflowCount);
}

chatpb.ConversationWorkflowSummary? mergeInboxWorkflowSummaries(
  chatpb.ConversationWorkflowSummary? current,
  chatpb.ConversationWorkflowSummary? incoming,
) {
  final hasCurrent = current != null && current.liveWorkflowCount > 0;
  final hasIncoming = incoming != null && incoming.liveWorkflowCount > 0;
  if (!hasCurrent) {
    return hasIncoming ? incoming.deepCopy() : null;
  }
  if (!hasIncoming) {
    return current.deepCopy();
  }

  final preferred = compareInboxWorkflowSummaries(current, incoming) > 0
      ? incoming
      : current;
  return chatpb.ConversationWorkflowSummary(
    liveWorkflowCount: current.liveWorkflowCount + incoming.liveWorkflowCount,
    ongoingWorkflowCount:
        current.ongoingWorkflowCount + incoming.ongoingWorkflowCount,
    attentionWorkflowCount:
        current.attentionWorkflowCount + incoming.attentionWorkflowCount,
    topWorkflowState: preferred.topWorkflowState,
    topRequiresAttention: preferred.topRequiresAttention,
    topUpdatedAt: preferred.topUpdatedAt,
  );
}

bool conversationMatchesInboxFilter({
  required InboxFilter filter,
  required chatpb.Conversation conversation,
  required int unreadCount,
}) {
  switch (filter) {
    case InboxFilter.unread:
      return unreadCount > 0;
    case InboxFilter.gigs:
      return conversation.hasWorkflowSummary() &&
          conversation.workflowSummary.liveWorkflowCount > 0;
    case InboxFilter.all:
      return true;
  }
}
