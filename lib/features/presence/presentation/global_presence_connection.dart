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
    required this.onReconnectStarted,
    this.onConnectivityRestored,
  });

  static const Duration _heartbeatInterval = Duration(seconds: 20);
  static const Duration _staleInboundThreshold = Duration(seconds: 45);
  static const Duration _watchSyncDebounce = Duration(milliseconds: 150);
  static const int _baseBackoffMs = 1000;
  static const int _maxBackoffMs = 30000;
  static const double _backoffJitterFraction = 0.2;

  final String currentUserId;
  final void Function(List<userv1.PresenceEntry> entries) onSnapshotReceived;
  final VoidCallback onReconnectStarted;
  final Stream<void>? onConnectivityRestored;

  final ValueNotifier<GlobalPresenceConnectionState> _connectionStateNotifier =
      ValueNotifier(GlobalPresenceConnectionState.disconnected);

  StreamSubscription<userv1.PresenceEvent>? _subscription;
  StreamController<userv1.PresenceCommand>? _requestController;
  Timer? _heartbeatTimer;
  Timer? _staleInboundTimer;
  Timer? _watchSyncTimer;
  bool _active = true;
  bool _hasConnectedOnce = false;
  int _backoffMs = _baseBackoffMs;
  Set<String> _watchedUserIds = const {};
  PresenceRepository? _repo;

  ValueListenable<GlobalPresenceConnectionState> get connectionState =>
      _connectionStateNotifier;

  void start(PresenceRepository repo) {
    _repo = repo;
    _active = true;
    unawaited(_runLoop(repo));
  }

  void pause() {
    _active = false;
    _cancelLiveWork();
    _setState(GlobalPresenceConnectionState.disconnected);
  }

  void resume() {
    final repo = _repo;
    if (repo == null || _active) return;
    _active = true;
    unawaited(_runLoop(repo));
  }

  void replaceWatchSet(Set<String> userIds) {
    final normalized = userIds
        .map((userId) => userId.trim())
        .where((userId) => userId.isNotEmpty && userId != currentUserId)
        .toSet();
    if (setEquals(_watchedUserIds, normalized)) return;
    _watchedUserIds = normalized;
    _scheduleWatchSync();
  }

  void dispose() {
    pause();
    _connectionStateNotifier.dispose();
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
    _watchSyncTimer?.cancel();
    _watchSyncTimer = null;
    final controller = _requestController;
    _requestController = null;
    if (controller != null && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  void _scheduleWatchSync() {
    _watchSyncTimer?.cancel();
    if (!_active) return;
    _watchSyncTimer = Timer(_watchSyncDebounce, _flushWatchSet);
  }

  void _flushWatchSet() {
    final controller = _requestController;
    if (!_active || controller == null || controller.isClosed) return;
    try {
      controller.add(
        userv1.PresenceCommand(
          watchReplace: userv1.WatchReplace(
            userIds: _watchedUserIds.toList()..sort(),
          ),
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[GlobalPresence] watch sync failed: $e');
      }
    }
  }

  void _startHeartbeatLoop() {
    _heartbeatTimer?.cancel();
    if (!_active) return;
    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (_) {
      final controller = _requestController;
      if (!_active || controller == null || controller.isClosed) return;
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
    if (!_active) return;
    _staleInboundTimer = Timer(_staleInboundThreshold, () {
      if (!_active) return;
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
    while (_active) {
      final attemptWasReconnect = _hasConnectedOnce;
      _setState(
        attemptWasReconnect
            ? GlobalPresenceConnectionState.reconnecting
            : GlobalPresenceConnectionState.connecting,
      );

      final requestController = StreamController<userv1.PresenceCommand>();
      _requestController = requestController;
      final done = Completer<void>();

      try {
        _subscription = repo
            .presenceStream(requestController.stream)
            .listen(
              (event) {
                _markInboundActivity();
                switch (event.whichEvent()) {
                  case userv1.PresenceEvent_Event.ready:
                    _hasConnectedOnce = true;
                    _flushWatchSet();
                    break;
                  case userv1.PresenceEvent_Event.snapshot:
                    onSnapshotReceived(event.snapshot.entries);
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
        _flushWatchSet();

        await done.future;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[GlobalPresence] connection failure: $e');
        }
      } finally {
        _cancelLiveWork();
      }

      if (!_active) break;

      if (_hasConnectedOnce) {
        onReconnectStarted();
      }

      final delayMs = _backoffDelayMs();
      final restored = await _waitForDelayOrConnectivityRestored(delayMs);
      if (!_active) break;
      if (!restored) {
        _backoffMs = min(_backoffMs * 2, _maxBackoffMs);
      } else {
        _backoffMs = _baseBackoffMs;
      }
    }
  }
}
