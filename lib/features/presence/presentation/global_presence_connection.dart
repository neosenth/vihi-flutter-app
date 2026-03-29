import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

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

  static const Duration _heartbeatInterval = Duration(seconds: 20);
  static const Duration _staleInboundThreshold = Duration(seconds: 45);
  static const Duration _watchSyncDebounce = Duration(milliseconds: 150);
  static const Duration _idleDisconnectGrace = Duration(seconds: 10);
  static const int _baseBackoffMs = 1000;
  static const int _maxBackoffMs = 30000;
  static const double _backoffJitterFraction = 0.2;

  final String currentUserId;
  final void Function(List<userv1.PresenceEntry> entries) onSnapshotReceived;
  final void Function(List<userv1.PresenceEntry> upserts, List<String> removed)
  onDeltaReceived;
  final VoidCallback onReconnectStarted;
  final Stream<void>? onConnectivityRestored;

  final ValueNotifier<GlobalPresenceConnectionState> _connectionStateNotifier =
      ValueNotifier(GlobalPresenceConnectionState.disconnected);

  StreamSubscription<userv1.PresenceEvent>? _subscription;
  StreamController<userv1.PresenceCommand>? _requestController;
  Timer? _heartbeatTimer;
  Timer? _staleInboundTimer;
  Timer? _watchSyncTimer;
  Timer? _idleDisconnectTimer;
  PresenceRepository? _repo;
  bool _lifecyclePaused = false;
  bool _disposed = false;
  bool _running = false;
  bool _ready = false;
  bool _hasConnectedOnce = false;
  int _backoffMs = _baseBackoffMs;
  Set<String> _desiredWatchSet = const {};
  Set<String> _serverWatchSet = const {};

  ValueListenable<GlobalPresenceConnectionState> get connectionState =>
      _connectionStateNotifier;

  void start(PresenceRepository repo) {
    _repo = repo;
    _ensureRunningIfNeeded();
  }

  void pause() {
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
    unawaited(_runLoop(repo));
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
    _cancelLiveWork();
    _setState(GlobalPresenceConnectionState.disconnected);
  }

  void _setState(GlobalPresenceConnectionState state) {
    if (_connectionStateNotifier.value != state) {
      _connectionStateNotifier.value = state;
    }
  }

  void _cancelLiveWork() {
    _subscription?.cancel();
    _subscription = null;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _staleInboundTimer?.cancel();
    _staleInboundTimer = null;
    final controller = _requestController;
    _requestController = null;
    if (controller != null && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  void _scheduleWatchSync() {
    _watchSyncTimer?.cancel();
    if (!_running || !_ready) return;
    _watchSyncTimer = Timer(_watchSyncDebounce, _flushWatchSet);
  }

  void _flushWatchSet({bool forceBootstrap = false}) {
    final controller = _requestController;
    if (!_running || !_ready || controller == null || controller.isClosed) {
      return;
    }

    try {
      final sortedDesired = _desiredWatchSet.toList()..sort();
      if (forceBootstrap) {
        controller.add(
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
        controller.add(
          userv1.PresenceCommand(
            watchRemove: userv1.WatchRemove(userIds: removed),
          ),
        );
      }
      if (added.isNotEmpty) {
        controller.add(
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

  void _startHeartbeatLoop() {
    _heartbeatTimer?.cancel();
    if (!_running) return;
    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (_) {
      final controller = _requestController;
      if (!_running || controller == null || controller.isClosed) return;
      try {
        controller.add(
          userv1.PresenceCommand(
            heartbeat: userv1.Heartbeat(
              clientTimeMs: Int64(DateTime.now().millisecondsSinceEpoch),
            ),
          ),
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[GlobalPresence] heartbeat failed: $e');
        }
      }
    });
  }

  void _resetStaleInboundTimer() {
    _staleInboundTimer?.cancel();
    if (!_running) return;
    _staleInboundTimer = Timer(_staleInboundThreshold, () {
      if (!_running) return;
      if (kDebugMode) {
        debugPrint(
          '[GlobalPresence] stale for ${_staleInboundThreshold.inSeconds}s, reconnecting',
        );
      }
      _subscription?.cancel();
      _subscription = null;
      final controller = _requestController;
      _requestController = null;
      if (controller != null && !controller.isClosed) {
        unawaited(controller.close());
      }
    });
  }

  void _markInboundActivity() {
    _backoffMs = _baseBackoffMs;
    _setState(GlobalPresenceConnectionState.connected);
    _resetStaleInboundTimer();
  }

  int _backoffDelayMs() {
    final jitter =
        _backoffMs * _backoffJitterFraction * (Random().nextDouble() - 0.5) * 2;
    return (_backoffMs + jitter.round()).clamp(500, _maxBackoffMs + 5000);
  }

  Future<bool> _waitForDelayOrConnectivityRestored(int delayMs) async {
    final stream = onConnectivityRestored;
    if (stream == null) {
      await Future<void>.delayed(Duration(milliseconds: delayMs));
      return false;
    }

    final completer = Completer<bool>();
    Timer? timer;
    StreamSubscription<void>? sub;

    timer = Timer(Duration(milliseconds: delayMs), () {
      if (!completer.isCompleted) completer.complete(false);
      final subscription = sub;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
    });

    sub = stream.listen((_) {
      timer?.cancel();
      if (!completer.isCompleted) completer.complete(true);
      final subscription = sub;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
    });

    return completer.future;
  }

  Future<void> _runLoop(PresenceRepository repo) async {
    while (_running && !_disposed && !_lifecyclePaused) {
      final attemptWasReconnect = _hasConnectedOnce;
      _ready = false;
      _serverWatchSet = const {};
      _setState(
        attemptWasReconnect
            ? GlobalPresenceConnectionState.reconnecting
            : GlobalPresenceConnectionState.connecting,
      );

      final requestController = StreamController<userv1.PresenceCommand>();
      _requestController = requestController;
      final done = Completer<void>();

      try {
        _subscription = repo.presenceStream(requestController.stream).listen(
          (event) {
            _markInboundActivity();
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
              case userv1.PresenceEvent_Event.keepalive:
              case userv1.PresenceEvent_Event.notSet:
                break;
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (kDebugMode) {
              debugPrint('[GlobalPresence] stream error: $error');
            }
            if (!done.isCompleted) done.complete();
          },
          onDone: () {
            if (!done.isCompleted) done.complete();
          },
          cancelOnError: true,
        );

        _startHeartbeatLoop();
        _resetStaleInboundTimer();

        await done.future;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[GlobalPresence] connection failure: $e');
        }
      } finally {
        _cancelLiveWork();
        _ready = false;
        _serverWatchSet = const {};
      }

      if (!_running || _disposed || _lifecyclePaused) break;
      if (_desiredWatchSet.isEmpty) {
        _running = false;
        _setState(GlobalPresenceConnectionState.disconnected);
        break;
      }

      if (_hasConnectedOnce) {
        onReconnectStarted();
      }

      final delayMs = _backoffDelayMs();
      final restored = await _waitForDelayOrConnectivityRestored(delayMs);
      if (!_running || _disposed || _lifecyclePaused) break;
      if (!restored) {
        _backoffMs = min(_backoffMs * 2, _maxBackoffMs);
      } else {
        _backoffMs = _baseBackoffMs;
      }
    }
  }
}
