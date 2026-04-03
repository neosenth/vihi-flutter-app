import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../domain/presence_state.dart';

PresenceState _presenceStateFromProto(userv1.PresenceEntry entry) {
  switch (entry.state) {
    case userv1.PresenceState.PRESENCE_STATE_ONLINE:
      return const PresenceOnline();
    case userv1.PresenceState.PRESENCE_STATE_OFFLINE:
      if (entry.lastActiveAtMs.toInt() > 0) {
        return PresenceLastSeen(
          DateTime.fromMillisecondsSinceEpoch(entry.lastActiveAtMs.toInt()),
        );
      }
      return const PresenceUnknown();
    case userv1.PresenceState.PRESENCE_STATE_UNKNOWN:
    case userv1.PresenceState.PRESENCE_STATE_UNSPECIFIED:
      return const PresenceUnknown();
  }

  return const PresenceUnknown();
}

/// In-memory store for the global activity status of watched users.
///
/// Updated by the app-wide presence stream in `features/presence`, not by the
/// chat stream. The store intentionally keeps last-seen timestamps while the
/// stream is reconnecting, but downgrades any live "Online" states back to
/// unknown so we never show stale online badges.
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

  /// Record that [userId] disconnected with the given last-active timestamp.
  void setOffline(String userId, int lastSeenAtMs) {
    if (userId.isEmpty) return;
    if (lastSeenAtMs <= 0) {
      state = {...state, userId: const PresenceUnknown()};
      return;
    }
    state = {
      ...state,
      userId: PresenceLastSeen(
        DateTime.fromMillisecondsSinceEpoch(lastSeenAtMs),
      ),
    };
  }

  /// Merge a visibility-authorized presence snapshot from the global stream.
  void applyEntries(Iterable<userv1.PresenceEntry> entries) {
    applyDeltaUpserts(entries);
  }

  void applySnapshot(Iterable<userv1.PresenceEntry> entries) {
    final next = <String, PresenceState>{};
    for (final entry in entries) {
      final userId = entry.userId.trim();
      if (userId.isEmpty) continue;
      next[userId] = _presenceStateFromProto(entry);
    }
    if (next.length == state.length &&
        next.entries.every((entry) => state[entry.key] == entry.value)) {
      return;
    }
    state = next;
  }

  void applyDeltaUpserts(Iterable<userv1.PresenceEntry> entries) {
    bool changed = false;
    final next = Map<String, PresenceState>.from(state);
    for (final entry in entries) {
      final userId = entry.userId.trim();
      if (userId.isEmpty) continue;
      final resolved = _presenceStateFromProto(entry);
      if (next[userId] == resolved) continue;
      next[userId] = resolved;
      changed = true;
    }
    if (!changed) return;
    state = next;
  }

  void removeUsers(Iterable<String> userIds) {
    final next = Map<String, PresenceState>.from(state);
    bool changed = false;
    for (final userId
        in userIds.map((id) => id.trim()).where((id) => id.isNotEmpty)) {
      if (next.remove(userId) != null) {
        changed = true;
      }
    }
    if (!changed) return;
    state = next;
  }

  /// Keep only currently watched users so old screens do not leak stale state.
  void retainOnly(Set<String> watchedUserIds) {
    if (state.isEmpty) return;
    final normalized = watchedUserIds
        .map((userId) => userId.trim())
        .where((userId) => userId.isNotEmpty)
        .toSet();
    final next = <String, PresenceState>{};
    for (final entry in state.entries) {
      if (normalized.contains(entry.key)) {
        next[entry.key] = entry.value;
      }
    }
    if (next.length == state.length &&
        next.keys.toSet().containsAll(state.keys)) {
      return;
    }
    state = next;
  }

  /// Downgrade live online users to unknown while keeping last-seen timestamps.
  void downgradeOnlineToUnknown() {
    if (state.isEmpty) return;
    bool changed = false;
    final next = <String, PresenceState>{};
    for (final entry in state.entries) {
      if (entry.value is PresenceOnline) {
        changed = true;
        next[entry.key] = const PresenceUnknown();
      } else {
        next[entry.key] = entry.value;
      }
    }
    if (!changed) return;
    state = next;
  }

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
final presenceForUserProvider = Provider.family<PresenceState, String>((
  ref,
  userId,
) {
  final store = ref.watch(presenceStoreProvider);
  return store[userId] ?? const PresenceUnknown();
});
