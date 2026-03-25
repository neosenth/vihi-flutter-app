// Pure helpers for inbox unread display and stream-delta rules (unit-tested).

/// When true, do not increment [InboxState.unreadDeltas] for an inbound stream message.
bool shouldSuppressUnreadIncrementForOpenChat({
  required String conversationId,
  required String senderId,
  required bool isFromMe,
  String? openConversationId,
  String? openOtherUserId,
}) {
  if (isFromMe) return false;
  final ocid = openConversationId?.trim();
  if (ocid != null && ocid.isNotEmpty && ocid == conversationId) {
    return true;
  }
  final ouid = openOtherUserId?.trim();
  if (ouid != null &&
      ouid.isNotEmpty &&
      senderId.isNotEmpty &&
      ouid == senderId) {
    return true;
  }
  return false;
}

/// Merged unread count for one conversation (matches [inboxMergedProvider] / disk persist).
int inboxMergedUnreadCount({
  required String conversationId,
  required bool isStreamOnlyConversation,
  required int baseUnread,
  required int unreadDelta,
  required Set<String> optimisticClearedUnreadIds,
}) {
  if (optimisticClearedUnreadIds.contains(conversationId)) return 0;
  if (isStreamOnlyConversation) return unreadDelta;
  return baseUnread + unreadDelta;
}
