import 'dart:async';
import 'dart:math';

import 'package:connectrpc/connect.dart'
    show AbortSignal, CancelableSignal, Code, ConnectException;
import 'package:flutter/foundation.dart';

/// Shared lifecycle driver for long-lived foreground bidi streams.
///
/// Contract: every realtime stream should emit a control/data frame, or answer
/// the initial ping sent here, within 1 second of subscription so the app can
/// deterministically establish liveness before the 20 second connect timeout.
class RealtimeBidiSession<Req, Res> {
  RealtimeBidiSession({
    required this.debugLabel,
    required Stream<Res> Function(Stream<Req> input, {AbortSignal? signal})
    openStream,
    required void Function(Res event) onEvent,
    required void Function(bool isReconnect) onAttemptStarted,
    required void Function(bool isReconnect) onConnected,
    required void Function() onReconnectScheduled,
    required void Function() onDisconnected,
    this.buildInitialRequest,
    this.onError,
    this.onConnectTimeout,
    this.onConnectivityRestored,
    this.connectAttemptTimeout = const Duration(seconds: 20),
    this.baseBackoffMs = 1000,
    this.maxBackoffMs = 30000,
    this.backoffJitterFraction = 0.2,
    this.stableConnectionDelay = Duration.zero,
    this.heartbeatInterval = Duration.zero,
    this.buildHeartbeatRequest,
  }) : _openStream = openStream,
       _onEvent = onEvent,
       _onAttemptStarted = onAttemptStarted,
       _onConnected = onConnected,
       _onReconnectScheduled = onReconnectScheduled,
       _onDisconnected = onDisconnected,
       _backoffMs = baseBackoffMs;

  final String debugLabel;
  final Stream<Res> Function(Stream<Req> input, {AbortSignal? signal})
  _openStream;
  final void Function(Res event) _onEvent;
  final void Function(bool isReconnect) _onAttemptStarted;
  final void Function(bool isReconnect) _onConnected;
  final void Function() _onReconnectScheduled;
  final void Function() _onDisconnected;
  final Req? Function()? buildInitialRequest;
  final void Function(Object error, StackTrace stackTrace)? onError;
  final VoidCallback? onConnectTimeout;
  final Stream<void>? onConnectivityRestored;
  final Duration connectAttemptTimeout;
  final int baseBackoffMs;
  final int maxBackoffMs;
  final double backoffJitterFraction;
  final Duration stableConnectionDelay;

  /// When > [Duration.zero] and [buildHeartbeatRequest] is set, a heartbeat
  /// request is sent on this interval while connected. This produces periodic
  /// stream data frames so an idle stream is not closed by an edge proxy's
  /// per-stream idle timeout (Envoy's default is 5 minutes) during quiet
  /// periods. HTTP/2 PING frames reset connection idle but NOT stream idle, so
  /// this app-level heartbeat is what keeps quiet streams alive.
  final Duration heartbeatInterval;
  final Req? Function()? buildHeartbeatRequest;

  StreamSubscription<Res>? _subscription;
  StreamController<Req>? _requestController;
  Completer<void>? _attemptDoneCompleter;
  Timer? _connectAttemptTimer;
  Timer? _stableConnectionTimer;
  Timer? _heartbeatTimer;
  Future<void>? _runTask;
  _ActiveRealtimeAttempt? _activeAttempt;
  bool _active = false;
  bool _disposed = false;
  bool _hasConnectedOnce = false;
  int _loopGeneration = 0;
  int _backoffMs;

  bool get isActive => _active;

  bool get hasConnectedOnce => _hasConnectedOnce;

  void start() {
    if (_disposed || _active) return;
    _active = true;
    _ensureLoopRunning();
  }

  void pause() {
    if (_disposed || !_active) return;
    _active = false;
    _loopGeneration++;
    _cancelLiveWork(cancelReason: '$debugLabel paused');
    _onDisconnected();
  }

  void resume() {
    if (_disposed || _active) return;
    _active = true;
    _ensureLoopRunning();
  }

  void restart({bool resetBackoff = false}) {
    if (_disposed) return;
    if (resetBackoff) {
      _backoffMs = baseBackoffMs;
    }
    if (!_active) {
      _active = true;
      _ensureLoopRunning();
      return;
    }
    _loopGeneration++;
    _cancelLiveWork(cancelReason: '$debugLabel restarted');
    _ensureLoopRunning();
  }

  void send(Req request) {
    if (!_active) return;
    final controller = _requestController;
    if (controller == null || controller.isClosed) return;
    try {
      controller.add(request);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('$debugLabel request send error: $error');
      }
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _active = false;
    _loopGeneration++;
    _cancelLiveWork(cancelReason: '$debugLabel disposed');
  }

  int _backoffDelayMs() {
    final jitter =
        _backoffMs * backoffJitterFraction * (Random().nextDouble() - 0.5) * 2;
    return (_backoffMs + jitter.round()).clamp(500, maxBackoffMs + 5000);
  }

  bool _isCurrentGeneration(int generation) {
    return !_disposed && _loopGeneration == generation;
  }

  void _cancelLiveWork({Object? cancelReason}) {
    final attempt = _activeAttempt;
    if (attempt != null) {
      attempt.cancel(cancelReason ?? '$debugLabel stopped');
    }
    _activeAttempt = null;
    final done = _attemptDoneCompleter;
    if (done != null && !done.isCompleted) {
      done.complete();
    }
    _attemptDoneCompleter = null;
    _connectAttemptTimer?.cancel();
    _connectAttemptTimer = null;
    _stableConnectionTimer?.cancel();
    _stableConnectionTimer = null;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _cancelSubscription(_subscription);
    _subscription = null;
    final controller = _requestController;
    _requestController = null;
    if (controller != null && !controller.isClosed) {
      _closeRequestController(controller);
    }
  }

  void _cancelSubscription(StreamSubscription<Res>? subscription) {
    if (subscription == null) return;
    try {
      _ignoreCleanupFuture(subscription.cancel(), 'subscription cancel');
    } catch (error, stackTrace) {
      _handleCleanupError('subscription cancel', error, stackTrace);
    }
  }

  void _closeRequestController(StreamController<Req> controller) {
    try {
      _ignoreCleanupFuture(controller.close(), 'request controller close');
    } catch (error, stackTrace) {
      _handleCleanupError('request controller close', error, stackTrace);
    }
  }

  void _ignoreCleanupFuture(Future<dynamic> future, String operation) {
    unawaited(
      future.then<void>((_) {}).catchError((
        Object error,
        StackTrace stackTrace,
      ) {
        _handleCleanupError(operation, error, stackTrace);
      }),
    );
  }

  void _handleCleanupError(
    String operation,
    Object error,
    StackTrace stackTrace,
  ) {
    if (kDebugMode && !_isExpectedCleanupCancellation(error)) {
      debugPrint('$debugLabel cleanup error during $operation: $error');
    }
  }

  bool _isExpectedCleanupCancellation(Object error) {
    if (error is ConnectException && error.code == Code.canceled) {
      return true;
    }
    final message = error.toString();
    return message.contains('[canceled]') && message.contains(debugLabel);
  }

  void _ensureLoopRunning() {
    if (!_active || _disposed || _runTask != null) {
      return;
    }
    final generation = _loopGeneration;
    _runTask = _runLoop(generation).whenComplete(() {
      _runTask = null;
      if (_active && !_disposed) {
        _ensureLoopRunning();
      }
    });
  }

  void _sendInitialRequest() {
    final request = buildInitialRequest?.call();
    if (request == null) return;
    send(request);
  }

  void _startHeartbeat(int generation) {
    _heartbeatTimer?.cancel();
    final builder = buildHeartbeatRequest;
    if (heartbeatInterval <= Duration.zero || builder == null) {
      _heartbeatTimer = null;
      return;
    }
    _heartbeatTimer = Timer.periodic(heartbeatInterval, (_) {
      if (!_active || !_isCurrentGeneration(generation)) return;
      final request = builder();
      if (request != null) send(request);
    });
  }

  Future<bool> _waitForDelayOrConnectivityRestored(int delayMs) async {
    final stream = onConnectivityRestored;
    if (stream == null) {
      await Future<void>.delayed(Duration(milliseconds: delayMs));
      return false;
    }
    final completer = Completer<bool>();
    StreamSubscription<void>? sub;
    sub = stream.listen((_) {
      if (!completer.isCompleted) {
        completer.complete(true);
        unawaited(sub?.cancel());
      }
    });
    Future<void>.delayed(Duration(milliseconds: delayMs)).then((_) {
      if (!completer.isCompleted) completer.complete(false);
    });
    final result = await completer.future;
    await sub.cancel();
    return result;
  }

  Future<void> _runLoop(int generation) async {
    while (_active && _isCurrentGeneration(generation)) {
      final attemptWasReconnect = _hasConnectedOnce;
      _onAttemptStarted(attemptWasReconnect);
      _cancelLiveWork(cancelReason: '$debugLabel starting new attempt');
      final attempt = _ActiveRealtimeAttempt();
      _activeAttempt = attempt;
      _requestController = StreamController<Req>();
      try {
        final done = Completer<void>();
        _attemptDoneCompleter = done;
        var firstFrameReceived = false;
        _connectAttemptTimer = Timer(connectAttemptTimeout, () {
          if (!_active ||
              !_isCurrentGeneration(generation) ||
              firstFrameReceived) {
            return;
          }
          if (kDebugMode) {
            debugPrint(
              '$debugLabel connect timed out after ${connectAttemptTimeout.inSeconds}s',
            );
          }
          onConnectTimeout?.call();
          _cancelLiveWork(cancelReason: '$debugLabel connect timeout');
          if (!done.isCompleted) {
            done.complete();
          }
        });
        final responseStream = _openStream(
          _requestController!.stream,
          signal: attempt.signal,
        );
        _subscription = responseStream.listen(
          (event) {
            if (!_active || !_isCurrentGeneration(generation)) {
              return;
            }
            if (!firstFrameReceived) {
              firstFrameReceived = true;
              _connectAttemptTimer?.cancel();
              _connectAttemptTimer = null;
              _hasConnectedOnce = true;
              _onConnected(attemptWasReconnect);
              _startHeartbeat(generation);
              if (stableConnectionDelay == Duration.zero) {
                _backoffMs = baseBackoffMs;
              } else {
                _stableConnectionTimer = Timer(stableConnectionDelay, () {
                  if (_active &&
                      _isCurrentGeneration(generation) &&
                      _subscription != null &&
                      firstFrameReceived) {
                    _backoffMs = baseBackoffMs;
                  }
                  _stableConnectionTimer = null;
                });
              }
            }
            _onEvent(event);
          },
          onError: (Object error, StackTrace stackTrace) {
            final isExpectedClose = _isExpectedAttemptClosure(
              generation: generation,
              attempt: attempt,
            );
            if (kDebugMode) {
              final message = isExpectedClose
                  ? '$debugLabel closed during local shutdown: $error'
                  : '$debugLabel error: $error';
              debugPrint(message);
            }
            if (!isExpectedClose) {
              onError?.call(error, stackTrace);
            }
            if (!done.isCompleted) done.complete();
          },
          onDone: () {
            if (!done.isCompleted) done.complete();
          },
          cancelOnError: true,
        );
        _sendInitialRequest();
        await done.future;
      } catch (error, stackTrace) {
        final isExpectedClose = _isExpectedAttemptClosure(
          generation: generation,
          attempt: attempt,
        );
        if (kDebugMode) {
          final message = isExpectedClose
              ? '$debugLabel shut down cleanly during local cancellation'
              : '$debugLabel exception: $error $stackTrace';
          debugPrint(message);
        }
        if (!isExpectedClose) {
          onError?.call(error, stackTrace);
        }
      }
      _attemptDoneCompleter = null;
      _cancelLiveWork(cancelReason: '$debugLabel attempt finished');
      if (!_active || !_isCurrentGeneration(generation)) break;

      _onReconnectScheduled();
      final delayMs = _backoffDelayMs();
      if (kDebugMode) {
        debugPrint(
          '$debugLabel reconnecting in ${delayMs}ms (backoff ${_backoffMs}ms)',
        );
      }
      final connectivityRestored = await _waitForDelayOrConnectivityRestored(
        delayMs,
      );
      if (!_active || !_isCurrentGeneration(generation)) break;
      if (connectivityRestored) {
        _backoffMs = baseBackoffMs;
      } else if (_backoffMs < maxBackoffMs) {
        _backoffMs = (_backoffMs * 2).clamp(0, maxBackoffMs);
      }
    }
    if (_isCurrentGeneration(generation)) {
      _onDisconnected();
    }
  }

  bool _isExpectedAttemptClosure({
    required int generation,
    required _ActiveRealtimeAttempt attempt,
  }) {
    return attempt.canceledLocally ||
        !_active ||
        _disposed ||
        !_isCurrentGeneration(generation);
  }
}

final class _ActiveRealtimeAttempt {
  _ActiveRealtimeAttempt() : signal = CancelableSignal();

  final CancelableSignal signal;
  bool canceledLocally = false;

  void cancel([Object? reason]) {
    canceledLocally = true;
    signal.cancel(reason);
  }
}
