/// Sealed class representing the known presence state of a user.
///
/// - [PresenceOnline]: the user is currently connected (live stream event received).
/// - [PresenceLastSeen]: the user went offline; [at] is when they disconnected.
/// - [PresenceUnknown]: no presence event received yet (initial state, or after stream reconnect).
///
/// The UI must handle all three cases explicitly:
/// - Online → show "Online" subtitle.
/// - LastSeen → show "Last seen {relativeTime}".
/// - Unknown → show nothing (do NOT hardcode "Online" or "Offline").
sealed class PresenceState {
  const PresenceState();
}

/// The user is currently connected to the chat stream.
final class PresenceOnline extends PresenceState {
  const PresenceOnline();

  @override
  String toString() => 'PresenceOnline';
}

/// The user was last seen online at [at].
///
/// Only set when a `UserPresence(isOnline: false)` event is received — the backend
/// emits this with the disconnect timestamp when the stream closes.
final class PresenceLastSeen extends PresenceState {
  final DateTime at;

  const PresenceLastSeen(this.at);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PresenceLastSeen &&
          runtimeType == other.runtimeType &&
          at == other.at;

  @override
  int get hashCode => at.hashCode;

  @override
  String toString() => 'PresenceLastSeen(at: $at)';
}

/// No presence information is available.
///
/// This is the default state for all users on app start and is re-set for all users
/// whenever the chat stream reconnects (to avoid showing stale "Online" state).
final class PresenceUnknown extends PresenceState {
  const PresenceUnknown();

  @override
  String toString() => 'PresenceUnknown';
}
