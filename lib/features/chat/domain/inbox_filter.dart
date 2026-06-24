import 'package:vihi_api/chat/v1/chat.pb.dart';

/// Inbox conversation filter tabs.
enum InboxFilter { all, unread }

/// Server-side request shape derived from an [InboxFilter].
class InboxFilterRequest {
  const InboxFilterRequest({required this.unreadOnly, required this.scope});

  final bool unreadOnly;
  final ConversationListScope scope;
}

InboxFilterRequest conversationRequestForInboxFilter(InboxFilter filter) {
  switch (filter) {
    case InboxFilter.unread:
      return const InboxFilterRequest(
        unreadOnly: true,
        scope: ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
      );
    case InboxFilter.all:
      return const InboxFilterRequest(
        unreadOnly: false,
        scope: ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
      );
  }
}

/// Client-side predicate matching a conversation against the active filter.
bool conversationMatchesInboxFilter({
  required InboxFilter filter,
  required Conversation conversation,
  required int unreadCount,
}) {
  switch (filter) {
    case InboxFilter.unread:
      return unreadCount > 0;
    case InboxFilter.all:
      return true;
  }
}
