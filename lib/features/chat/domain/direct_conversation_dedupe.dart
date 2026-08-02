import 'package:flutter/foundation.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart';

import 'chat_participant_helpers.dart';

// Phase 6 — conversation canonicalization.
//
// chat-service guarantees ONE direct conversation per peer pair: the only
// insert path (`GetOrCreateConversation`) canonicalizes via a sorted pair plus
// `ON CONFLICT (type, direct_user_low, direct_user_high) DO NOTHING`, and a
// unique index has enforced it since the initial schema. This client-side
// dedupe therefore guards against a state the backend cannot produce.
//
// Rather than delete it blind (the inbox is high-visibility and we can't run a
// full integration test here), we instrument it: [debugDuplicateDirectPairSeen]
// fires in debug builds if the dedupe ever actually collapses two *distinct*
// conversations for the same peer — the impossible case. After a release with
// zero hits, this module and the inbox merge passes can be deleted safely.
@visibleForTesting
int debugDuplicateDirectPairCollapses = 0;

class DedupedDirectConversations {
  final List<Conversation> conversations;
  final Map<String, String> canonicalConversationIdByConversationId;

  const DedupedDirectConversations({
    required this.conversations,
    required this.canonicalConversationIdByConversationId,
  });
}

int _conversationActivityMs(Conversation conversation) {
  final lastMessageMs = conversation.lastMessage.createdAt.toInt();
  final updatedAtMs = conversation.updatedAt.toInt();
  final createdAtMs = conversation.createdAt.toInt();
  final activity = <int>[lastMessageMs, updatedAtMs, createdAtMs];
  activity.sort();
  return activity.last;
}

Conversation preferredDirectConversation(
  Conversation current,
  Conversation candidate,
) {
  final currentActivity = _conversationActivityMs(current);
  final candidateActivity = _conversationActivityMs(candidate);
  if (currentActivity != candidateActivity) {
    return candidateActivity > currentActivity ? candidate : current;
  }

  final currentUnread = current.unreadCount;
  final candidateUnread = candidate.unreadCount;
  if (currentUnread != candidateUnread) {
    return candidateUnread > currentUnread ? candidate : current;
  }

  final currentParticipants = current.participants.length;
  final candidateParticipants = candidate.participants.length;
  if (currentParticipants != candidateParticipants) {
    return candidateParticipants > currentParticipants ? candidate : current;
  }

  final currentCreated = current.createdAt.toInt();
  final candidateCreated = candidate.createdAt.toInt();
  if (currentCreated != candidateCreated) {
    return candidateCreated < currentCreated ? candidate : current;
  }

  return candidate.id.compareTo(current.id) < 0 ? candidate : current;
}

Conversation? findExistingDirectConversationForUser({
  required String currentUserId,
  required String otherUserId,
  required Iterable<Conversation> conversations,
}) {
  final normalizedCurrentUserId = currentUserId.trim();
  final normalizedOtherUserId = otherUserId.trim();
  if (normalizedCurrentUserId.isEmpty || normalizedOtherUserId.isEmpty) {
    return null;
  }

  Conversation? selected;
  for (final conversation in conversations) {
    if (conversation.type != ConversationType.CONVERSATION_TYPE_DIRECT) {
      continue;
    }
    final other = otherParticipantForDirectChat(
      normalizedCurrentUserId,
      conversation.participants,
    );
    if (other == null || other.userId.trim() != normalizedOtherUserId) {
      continue;
    }
    selected = selected == null
        ? conversation
        : preferredDirectConversation(selected, conversation);
  }
  return selected;
}

DedupedDirectConversations dedupeDirectConversations({
  required String currentUserId,
  required Iterable<Conversation> conversations,
}) {
  final normalizedCurrentUserId = currentUserId.trim();
  final canonicalByPeer = <String, Conversation>{};
  final canonicalByConversationId = <String, String>{};
  final passthrough = <Conversation>[];

  for (final conversation in conversations) {
    if (conversation.type != ConversationType.CONVERSATION_TYPE_DIRECT) {
      passthrough.add(conversation);
      canonicalByConversationId[conversation.id] = conversation.id;
      continue;
    }

    final other = otherParticipantForDirectChat(
      normalizedCurrentUserId,
      conversation.participants,
    );
    final peerUserId = other?.userId.trim() ?? '';
    if (peerUserId.isEmpty) {
      passthrough.add(conversation);
      canonicalByConversationId[conversation.id] = conversation.id;
      continue;
    }

    final existing = canonicalByPeer[peerUserId];
    if (existing == null) {
      canonicalByPeer[peerUserId] = conversation;
      canonicalByConversationId[conversation.id] = conversation.id;
      continue;
    }

    // Two distinct conversations for the same peer — the case the backend
    // canonicalization should now make impossible. Instrument for the soak.
    if (existing.id != conversation.id) {
      debugDuplicateDirectPairCollapses++;
      assert(() {
        debugPrint(
          '[dedupe] collapsed duplicate direct conversations for a peer '
          '(${existing.id} + ${conversation.id}) - backend canonicalization '
          'should prevent this. Investigate before deleting the dedupe layer.',
        );
        return true;
      }());
    }

    final preferred = preferredDirectConversation(existing, conversation);
    final hidden = identical(preferred, existing) ? conversation : existing;
    canonicalByPeer[peerUserId] = preferred;
    canonicalByConversationId[preferred.id] = preferred.id;
    canonicalByConversationId[hidden.id] = preferred.id;
  }

  return DedupedDirectConversations(
    conversations: [...passthrough, ...canonicalByPeer.values],
    canonicalConversationIdByConversationId: canonicalByConversationId,
  );
}
