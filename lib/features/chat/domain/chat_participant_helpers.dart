import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

/// Returns the participant whose [chatpb.Participant.userId] differs from [currentUserId].
///
/// Returns `null` when:
/// - [participants] is empty
/// - All participants have the same userId as [currentUserId] (self-only, data issue)
/// - No participant has a non-empty userId
///
/// Callers **must** handle the null return:
/// - UI: show a shimmer or empty avatar; do not crash.
/// - Presence: use [PresenceUnknown].
/// - Navigation: disable profile tap.
///
/// For future group chats (participants.length > 2), this returns the first non-self
/// participant. Group avatar/name handling is intentionally deferred.
chatpb.Participant? otherParticipantForDirectChat(
  String currentUserId,
  List<chatpb.Participant> participants,
) {
  for (final p in participants) {
    if (p.userId.isEmpty) continue;
    if (p.userId != currentUserId) return p;
  }
  return null;
}
