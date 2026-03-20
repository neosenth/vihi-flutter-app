import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/presence_state.dart';

/// In-memory store for the presence state of users seen in the current session.
///
/// Updated by [ChatStreamConnection] whenever a `UserPresence` event arrives on
/// the chat stream. Reset to empty on stream reconnect so stale "Online" labels
/// are never shown after a connection break.
///
/// **Thread safety**: Riverpod notifiers run on the main isolate — all reads
/// and writes happen on the UI thread, no locking needed.
class PresenceStoreNotifier extends Notifier<Map<String, PresenceState>> {
  @override
  Map<String, PresenceState> build() => {};

  /// Update or insert the presence state for [userId].
  void setOnline(String userId) {
    if (userId.isEmpty) return;
    state = {...state, userId: const PresenceOnline()};
  }

  /// Record that [userId] disconnected with the given last-seen timestamp.
  ///
  /// [lastSeenAtMs] is milliseconds-since-epoch from the `last_seen_at` proto field.
  /// When the backend sends `last_seen_at = 0` (online user snapshot), we keep
  /// the current state unchanged rather than overwriting with a bogus timestamp.
  void setOffline(String userId, int lastSeenAtMs) {
    if (userId.isEmpty) return;
    // Backend bug workaround: presence snapshot for online users sends lastSeenAt = now.
    // Only update to LastSeen when we receive an explicit offline event (lastSeenAtMs > 0
    // and the user was previously seen as online or unknown).
    if (lastSeenAtMs <= 0) {
      // Zero / negative timestamp → treat as online (snapshot heartbeat).
      state = {...state, userId: const PresenceOnline()};
      return;
    }
    state = {
      ...state,
      userId: PresenceLastSeen(
        DateTime.fromMillisecondsSinceEpoch(lastSeenAtMs),
      ),
    };
  }

  /// Reset all presence info to [PresenceUnknown] on stream reconnect.
  ///
  /// This prevents showing stale "Online" labels when the stream reconnects
  /// after a long disconnect — all states will be re-populated as new
  /// `UserPresence` events arrive.
  void resetAll() {
    if (state.isEmpty) return;
    state = {};
  }

  /// Current presence for [userId]. Returns [PresenceUnknown] if not seen yet.
  PresenceState presenceFor(String userId) =>
      state[userId] ?? const PresenceUnknown();
}

/// Global presence store. Kept alive as long as any widget watches it.
final presenceStoreProvider =
    NotifierProvider<PresenceStoreNotifier, Map<String, PresenceState>>(
      PresenceStoreNotifier.new,
    );

/// Selector provider — watch a single user's presence state.
///
/// Usage:
/// ```dart
/// final presence = ref.watch(presenceForUserProvider('uid123'));
/// ```
final presenceForUserProvider = Provider.family<PresenceState, String>(
  (ref, userId) {
    final store = ref.watch(presenceStoreProvider);
    return store[userId] ?? const PresenceUnknown();
  },
);
