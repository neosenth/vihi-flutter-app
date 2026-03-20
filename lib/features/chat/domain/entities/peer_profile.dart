/// Resolved identity of the other participant in a direct chat.
///
/// This is the single source of truth for who the peer is—their ID, display name, and avatar.
/// Always derived from the server [Participant] proto (via [ChatPeerResolverNotifier]), never from
/// navigation extras alone.
class PeerProfile {
  /// The peer's user ID (authoritative, from server).
  final String userId;

  /// Human-readable display name. Never empty — resolved via the shared display-name pipeline:
  /// fullName → username → truncatedId → l10n fallback.
  final String displayName;

  /// Avatar URL, or null when the server did not return one.
  final String? avatarUrl;

  const PeerProfile({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PeerProfile &&
          runtimeType == other.runtimeType &&
          userId == other.userId &&
          displayName == other.displayName &&
          avatarUrl == other.avatarUrl;

  @override
  int get hashCode => Object.hash(userId, displayName, avatarUrl);

  @override
  String toString() =>
      'PeerProfile(userId: $userId, displayName: $displayName, avatarUrl: $avatarUrl)';
}
