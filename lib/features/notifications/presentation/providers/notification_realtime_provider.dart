import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/notification_repository.dart';

class NotificationsRealtimeState {
  const NotificationsRealtimeState({
    this.unreadCount = 0,
    this.streamConnected = false,
    this.connectionEpoch = 0,
    this.error,
  });

  final int unreadCount;
  final bool streamConnected;
  final int connectionEpoch;
  final String? error;

  NotificationsRealtimeState copyWith({
    int? unreadCount,
    bool? streamConnected,
    int? connectionEpoch,
    String? error,
    bool clearError = false,
  }) {
    return NotificationsRealtimeState(
      unreadCount: unreadCount ?? this.unreadCount,
      streamConnected: streamConnected ?? this.streamConnected,
      connectionEpoch: connectionEpoch ?? this.connectionEpoch,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class NotificationsRealtimeSessionNotifier
    extends Notifier<NotificationsRealtimeState> {
  static const Duration _connectAttemptTimeout = Duration(seconds: 20);
  static const int _baseStreamBackoffMs = 1000;
  static const int _maxStreamBackoffMs = 30000;
  static const double _streamBackoffJitterFraction = 0.2;

  final StreamController<notification.NotificationStreamEvent>
  _eventController =
      StreamController<notification.NotificationStreamEvent>.broadcast();

  StreamSubscription<notification.StreamNotificationsResponse>? _streamSub;
  StreamController<notification.NotificationStreamCommand>?
  _streamRequestController;
  StreamSubscription<void>? _connectivityRestoredSub;
  Timer? _streamRetryTimer;
  Timer? _connectAttemptTimer;
  int _streamRetryCount = 0;
  bool _streamRetryScheduled = false;
  String _currentUserId = '';
  int _sessionGeneration = 0;
  Object? _streamToken;

  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);

  Stream<notification.NotificationStreamEvent> get events =>
      _eventController.stream;

  @override
  NotificationsRealtimeState build() {
    ref.onDispose(_dispose);
    _connectivityRestoredSub ??= ref
        .read(networkRecoveryServiceProvider)
        .onConnectivityRestored
        .listen((_) => _onConnectivityRestored());
    ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
      final userId =
          next
              .whenOrNull(
                data: (AuthState authState) =>
                    authState.status == AuthStatus.authenticated
                    ? authState.user?.id
                    : null,
              )
              ?.trim() ??
          '';
      if (userId.isEmpty) {
        reset();
        return;
      }
      if (userId != _currentUserId) {
        _startSession(userId);
      }
    });

    final initialUserId =
        ref
            .read(authStateProvider)
            .whenOrNull(
              data: (AuthState authState) =>
                  authState.status == AuthStatus.authenticated
                  ? authState.user?.id
                  : null,
            )
            ?.trim() ??
        '';
    if (initialUserId.isEmpty) {
      _currentUserId = '';
      return const NotificationsRealtimeState();
    }
    _currentUserId = initialUserId;
    _sessionGeneration++;
    final generation = _sessionGeneration;
    Future.microtask(
      () => _startStream(userId: initialUserId, generation: generation),
    );
    return const NotificationsRealtimeState();
  }

  void _dispose() {
    _cancelLiveWork();
    _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = null;
    _eventController.close();
  }

  void _cancelActiveStream() {
    _streamToken = Object();
    _streamSub?.cancel();
    _streamSub = null;
    _connectAttemptTimer?.cancel();
    _connectAttemptTimer = null;
    final requestController = _streamRequestController;
    _streamRequestController = null;
    if (requestController != null && !requestController.isClosed) {
      unawaited(requestController.close());
    }
  }

  void _cancelLiveWork() {
    _cancelActiveStream();
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _streamRetryScheduled = false;
  }

  bool _isSessionActive({required String userId, required int generation}) {
    return userId.isNotEmpty &&
        _currentUserId == userId &&
        _sessionGeneration == generation;
  }

  bool _isStreamAttemptActive({
    required String userId,
    required int generation,
    required Object token,
  }) {
    return _isSessionActive(userId: userId, generation: generation) &&
        identical(_streamToken, token);
  }

  void _startSession(String userId) {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      reset();
      return;
    }

    _cancelLiveWork();
    _currentUserId = normalizedUserId;
    _sessionGeneration++;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    state = state.copyWith(streamConnected: false, clearError: true);

    final generation = _sessionGeneration;
    Future.microtask(
      () => _startStream(userId: normalizedUserId, generation: generation),
    );
  }

  void reset() {
    _cancelLiveWork();
    _currentUserId = '';
    _sessionGeneration++;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    state = const NotificationsRealtimeState();
  }

  void _stopRetryTimer() {
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _streamRetryScheduled = false;
  }

  int _streamRetryDelayMs() {
    final exponent = (_streamRetryCount - 1).clamp(0, 5);
    final baseMs = (_baseStreamBackoffMs * (1 << exponent)).clamp(
      _baseStreamBackoffMs,
      _maxStreamBackoffMs,
    );
    final jitter =
        baseMs *
        _streamBackoffJitterFraction *
        (Random().nextDouble() - 0.5) *
        2;
    return (baseMs + jitter.round()).clamp(500, _maxStreamBackoffMs + 5000);
  }

  void _startStream({required String userId, required int generation}) {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    _cancelActiveStream();
    _stopRetryTimer();

    final token = Object();
    _streamToken = token;
    final requestController =
        StreamController<notification.NotificationStreamCommand>();
    _streamRequestController = requestController;
    var firstFrameReceived = false;

    _connectAttemptTimer = Timer(_connectAttemptTimeout, () {
      if (!_isStreamAttemptActive(
            userId: userId,
            generation: generation,
            token: token,
          ) ||
          firstFrameReceived) {
        return;
      }
      if (kDebugMode) {
        debugPrint(
          '[NotificationsRealtime] connect timed out after ${_connectAttemptTimeout.inSeconds}s',
        );
      }
      state = state.copyWith(
        streamConnected: false,
        error: 'Notification stream timed out',
      );
      _cancelActiveStream();
      _scheduleStreamRetry(userId: userId, generation: generation);
    });

    try {
      _streamSub = _repo
          .notificationStream(requestController.stream)
          .listen(
            (streamItem) {
              if (!_isStreamAttemptActive(
                userId: userId,
                generation: generation,
                token: token,
              )) {
                return;
              }
              if (!firstFrameReceived) {
                firstFrameReceived = true;
                _connectAttemptTimer?.cancel();
                _connectAttemptTimer = null;
                _streamRetryCount = 0;
                _streamRetryScheduled = false;
                state = state.copyWith(
                  streamConnected: true,
                  unreadCount: streamItem.unreadCount,
                  connectionEpoch: state.connectionEpoch + 1,
                  clearError: true,
                );
              } else {
                state = state.copyWith(
                  streamConnected: true,
                  unreadCount: streamItem.unreadCount,
                  clearError: true,
                );
              }

              final event = streamItem.event;
              if (event.whichPayload() ==
                  notification.NotificationStreamEvent_Payload.notSet) {
                return;
              }
              if (!_eventController.isClosed) {
                _eventController.add(event);
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!_isStreamAttemptActive(
                userId: userId,
                generation: generation,
                token: token,
              )) {
                return;
              }
              if (kDebugMode) {
                debugPrint('[NotificationsRealtime] stream error: $error');
              }
              state = state.copyWith(
                streamConnected: false,
                error: error.toString(),
              );
              _cancelActiveStream();
              _scheduleStreamRetry(userId: userId, generation: generation);
            },
            onDone: () {
              if (!_isStreamAttemptActive(
                userId: userId,
                generation: generation,
                token: token,
              )) {
                return;
              }
              state = state.copyWith(streamConnected: false);
              _cancelActiveStream();
              _scheduleStreamRetry(userId: userId, generation: generation);
            },
            cancelOnError: false,
          );
    } catch (error) {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      if (kDebugMode) {
        debugPrint('[NotificationsRealtime] start error: $error');
      }
      state = state.copyWith(streamConnected: false, error: error.toString());
      _cancelActiveStream();
      _scheduleStreamRetry(userId: userId, generation: generation);
    }
  }

  void _scheduleStreamRetry({required String userId, required int generation}) {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (_streamRetryScheduled) return;

    _streamRetryScheduled = true;
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _streamRetryCount++;
    final delayMs = _streamRetryDelayMs();
    if (kDebugMode) {
      debugPrint(
        '[NotificationsRealtime] reconnecting in ${delayMs}ms (retry $_streamRetryCount)',
      );
    }
    _streamRetryTimer = Timer(Duration(milliseconds: delayMs), () {
      _streamRetryScheduled = false;
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      _startStream(userId: userId, generation: generation);
    });
  }

  void onAppPaused() {
    _cancelActiveStream();
    _stopRetryTimer();
    if (_currentUserId.isNotEmpty) {
      state = state.copyWith(streamConnected: false);
    }
  }

  void onAppResumed() {
    final auth = ref.read(authStateProvider);
    final isAuthenticated =
        auth.whenOrNull(
          data: (AuthState authState) =>
              authState.status == AuthStatus.authenticated &&
              ((authState.user?.id ?? '').trim().isNotEmpty),
        ) ??
        false;
    if (!isAuthenticated) {
      reset();
      return;
    }
    if (_currentUserId.isEmpty) return;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    _startStream(userId: _currentUserId, generation: _sessionGeneration);
  }

  Future<void> syncAfterForegroundGap() async {
    if (_currentUserId.isEmpty) return;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    _startStream(userId: _currentUserId, generation: _sessionGeneration);
  }

  void _onConnectivityRestored() {
    final auth = ref.read(authStateProvider);
    final isAuthenticated =
        auth.whenOrNull(
          data: (AuthState authState) =>
              authState.status == AuthStatus.authenticated &&
              ((authState.user?.id ?? '').trim().isNotEmpty),
        ) ??
        false;
    if (!isAuthenticated) {
      reset();
      return;
    }
    if (_currentUserId.isEmpty) return;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    _startStream(userId: _currentUserId, generation: _sessionGeneration);
  }
}

final notificationsRealtimeSessionProvider =
    NotifierProvider<
      NotificationsRealtimeSessionNotifier,
      NotificationsRealtimeState
    >(NotificationsRealtimeSessionNotifier.new);
