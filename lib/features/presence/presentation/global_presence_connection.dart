import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../core/services/app_shutdown_coordinator.dart';
import '../../../core/services/realtime_bidi_session.dart';
import '../data/repositories/presence_repository.dart';

enum GlobalPresenceConnectionState {
  connecting,
  connected,
  reconnecting,
  disconnected,
}

class GlobalPresenceConnection {
  GlobalPresenceConnection({
    required this.currentUserId,
    required this.onSnapshotReceived,
    required this.onDeltaReceived,
    required this.onReconnectStarted,
    this.onConnectivityRestored,
  });

  static const Duration _connectAttemptTimeout = Duration(seconds: 20);
  static const Duration _watchSyncDebounce = Duration(milliseconds: 150);
  static const Duration _idleDisconnectGrace = Duration(seconds: 10);

  final String currentUserId;
  final void Function(List<userv1.PresenceEntry> entries) onSnapshotReceived;
  final void Function(List<userv1.PresenceEntry> upserts, List<String> removed)
  onDeltaReceived;
  final VoidCallback onReconnectStarted;
  final Stream<void>? onConnectivityRestored;

  final ValueNotifier<GlobalPresenceConnectionState> _connectionStateNotifier =
      ValueNotifier(GlobalPresenceConnectionState.disconnected);

  Timer? _watchSyncTimer;
  Timer? _idleDisconnectTimer;
  PresenceRepository? _repo;
  RealtimeBidiSession<userv1.PresenceCommand, userv1.PresenceEvent>? _session;
  bool _lifecyclePaused = false;
  bool _disposed = false;
  bool _running = false;
  bool _ready = false;
  bool _hasConnectedOnce = false;
  Set<String> _desiredWatchSet = const {};
  Set<String> _serverWatchSet = const {};

  ValueListenable<GlobalPresenceConnectionState> get connectionState =>
      _connectionStateNotifier;

  void start(PresenceRepository repo) {
    _repo = repo;
    _ensureRunningIfNeeded();
  }

  void pause() {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      dispose();
      return;
    }
    _lifecyclePaused = true;
    _idleDisconnectTimer?.cancel();
    _stopRunning();
  }

  void resume() {
    if (_disposed) return;
    _lifecyclePaused = false;
    _ensureRunningIfNeeded();
  }

  void replaceWatchSet(Set<String> userIds) {
    final normalized = userIds
        .map((userId) => userId.trim())
        .where((userId) => userId.isNotEmpty && userId != currentUserId)
        .toSet();

    final changed = !setEquals(_desiredWatchSet, normalized);
    _desiredWatchSet = normalized;

    if (_desiredWatchSet.isEmpty) {
      _scheduleIdleDisconnect();
    } else {
      _idleDisconnectTimer?.cancel();
      _ensureRunningIfNeeded();
    }

    if (changed && _ready) {
      _scheduleWatchSync();
    }
  }

  void dispose() {
    _disposed = true;
    _idleDisconnectTimer?.cancel();
    _stopRunning();
    _session?.dispose();
    _session = null;
    _connectionStateNotifier.dispose();
  }

  void _ensureRunningIfNeeded() {
    if (_disposed || _lifecyclePaused || _running) return;
    final repo = _repo;
    if (repo == null || _desiredWatchSet.isEmpty) {
      _setState(GlobalPresenceConnectionState.disconnected);
      return;
    }
    _running = true;
    _ensureSession(repo);
    _session?.start();
  }

  void _scheduleIdleDisconnect() {
    _idleDisconnectTimer?.cancel();
    if (_disposed || _lifecyclePaused || !_running) return;
    _idleDisconnectTimer = Timer(_idleDisconnectGrace, () {
      if (_desiredWatchSet.isNotEmpty || _disposed || _lifecyclePaused) return;
      _stopRunning();
    });
  }

  void _stopRunning() {
    _running = false;
    _ready = false;
    _serverWatchSet = const {};
    _watchSyncTimer?.cancel();
    _watchSyncTimer = null;
    _session?.pause();
    _setState(GlobalPresenceConnectionState.disconnected);
  }

  void _setState(GlobalPresenceConnectionState state) {
    if (_connectionStateNotifier.value != state) {
      _connectionStateNotifier.value = state;
    }
  }

  void _ensureSession(PresenceRepository repo) {
    if (_session != null) return;
    _session =
        RealtimeBidiSession<userv1.PresenceCommand, userv1.PresenceEvent>(
          debugLabel: '[GlobalPresence]',
          connectAttemptTimeout: _connectAttemptTimeout,
          onConnectivityRestored: onConnectivityRestored,
          openStream: (input, {signal}) =>
              repo.presenceStream(input, signal: signal),
          buildInitialRequest: () => userv1.PresenceCommand(
            ping: userv1.Ping(
              clientTimeMs: Int64(DateTime.now().millisecondsSinceEpoch),
            ),
          ),
          // Keep quiet streams alive past the edge proxy's per-stream idle
          // timeout (Envoy default 5 min); HTTP/2 PINGs don't reset stream idle.
          heartbeatInterval: const Duration(minutes: 4),
          buildHeartbeatRequest: () => userv1.PresenceCommand(
            ping: userv1.Ping(
              clientTimeMs: Int64(DateTime.now().millisecondsSinceEpoch),
            ),
          ),
          onAttemptStarted: (isReconnect) {
            _setState(
              isReconnect
                  ? GlobalPresenceConnectionState.reconnecting
                  : GlobalPresenceConnectionState.connecting,
            );
          },
          onConnected: (_) {
            _setState(GlobalPresenceConnectionState.connected);
          },
          onReconnectScheduled: () {
            _setState(GlobalPresenceConnectionState.reconnecting);
            if (_hasConnectedOnce) {
              onReconnectStarted();
            }
          },
          onDisconnected: () {
            if (!_disposed && !_running) {
              _setState(GlobalPresenceConnectionState.disconnected);
            }
          },
          onError: (error, _) {
            if (kDebugMode) {
              debugPrint('[GlobalPresence] stream error: $error');
            }
          },
          onEvent: (event) {
            switch (event.whichEvent()) {
              case userv1.PresenceEvent_Event.ready:
                _ready = true;
                _hasConnectedOnce = true;
                _flushWatchSet(forceBootstrap: true);
                break;
              case userv1.PresenceEvent_Event.snapshot:
                onSnapshotReceived(event.snapshot.entries);
                break;
              case userv1.PresenceEvent_Event.delta:
                onDeltaReceived(
                  event.delta.upserts,
                  event.delta.removedUserIds,
                );
                break;
              case userv1.PresenceEvent_Event.pong:
              case userv1.PresenceEvent_Event.notSet:
                break;
            }
          },
        );
  }

  void _scheduleWatchSync() {
    _watchSyncTimer?.cancel();
    if (!_running || !_ready) return;
    _watchSyncTimer = Timer(_watchSyncDebounce, _flushWatchSet);
  }

  void _flushWatchSet({bool forceBootstrap = false}) {
    if (!_running || !_ready || _session == null) {
      return;
    }

    try {
      final sortedDesired = _desiredWatchSet.toList()..sort();
      if (forceBootstrap) {
        _session?.send(
          userv1.PresenceCommand(
            watchReplace: userv1.WatchReplace(userIds: sortedDesired),
          ),
        );
        _serverWatchSet = Set<String>.from(_desiredWatchSet);
        return;
      }

      final added = _desiredWatchSet.difference(_serverWatchSet).toList()
        ..sort();
      final removed = _serverWatchSet.difference(_desiredWatchSet).toList()
        ..sort();
      if (added.isEmpty && removed.isEmpty) return;

      if (removed.isNotEmpty) {
        _session?.send(
          userv1.PresenceCommand(
            watchRemove: userv1.WatchRemove(userIds: removed),
          ),
        );
      }
      if (added.isNotEmpty) {
        _session?.send(
          userv1.PresenceCommand(watchAdd: userv1.WatchAdd(userIds: added)),
        );
      }
      _serverWatchSet = Set<String>.from(_desiredWatchSet);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[GlobalPresence] watch sync failed: $e');
      }
    }
  }
}
