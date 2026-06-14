import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;

import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../core/services/network_error_classifier.dart';
import '../../../../core/services/realtime_bidi_session.dart';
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

  /// A self-healing stream reconnects on its own, so transient drops are not
  /// surfaced to the user until this many consecutive attempts have failed.
  static const int _maxSilentStreamErrors = 3;

  /// Count of consecutive failed attempts; reset on any successful connect/event.
  int _consecutiveStreamErrors = 0;

  final StreamController<notification.NotificationStreamEvent>
  _eventController =
      StreamController<notification.NotificationStreamEvent>.broadcast();

  String _currentUserId = '';
  RealtimeBidiSession<
    notification.NotificationStreamCommand,
    notification.StreamNotificationsResponse
  >?
  _session;
  bool _disposing = false;

  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);

  Stream<notification.NotificationStreamEvent> get events =>
      _eventController.stream;

  @override
  NotificationsRealtimeState build() {
    ref.onDispose(_dispose);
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
    Future.microtask(_startStream);
    return const NotificationsRealtimeState();
  }

  void _dispose() {
    _disposing = true;
    _session?.dispose();
    _session = null;
    _eventController.close();
  }

  void _startSession(String userId) {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      reset();
      return;
    }

    _currentUserId = normalizedUserId;
    _setStateIfActive(state.copyWith(streamConnected: false, clearError: true));
    _startStream();
  }

  void reset() {
    _session?.pause();
    _currentUserId = '';
    _setStateIfActive(const NotificationsRealtimeState());
  }

  void _setStateIfActive(NotificationsRealtimeState nextState) {
    if (_disposing) return;
    state = nextState;
  }

  void _ensureSession() {
    if (_session != null) return;
    _session =
        RealtimeBidiSession<
          notification.NotificationStreamCommand,
          notification.StreamNotificationsResponse
        >(
          debugLabel: '[NotificationsRealtime]',
          connectAttemptTimeout: _connectAttemptTimeout,
          onConnectivityRestored: ref
              .read(networkRecoveryServiceProvider)
              .onConnectivityRestored,
          openStream: (input, {signal}) =>
              _repo.notificationStream(input, signal: signal),
          buildInitialRequest: () => notification.NotificationStreamCommand(
            ping: notification.Ping(
              clientTimeMs: Int64(DateTime.now().millisecondsSinceEpoch),
            ),
          ),
          // Keep quiet streams alive past the edge proxy's per-stream idle
          // timeout (Envoy default 5 min); HTTP/2 PINGs don't reset stream idle.
          heartbeatInterval: const Duration(minutes: 4),
          buildHeartbeatRequest: () => notification.NotificationStreamCommand(
            ping: notification.Ping(
              clientTimeMs: Int64(DateTime.now().millisecondsSinceEpoch),
            ),
          ),
          onAttemptStarted: (_) {
            _setStateIfActive(
              state.copyWith(streamConnected: false, clearError: true),
            );
          },
          onConnected: (_) {
            _consecutiveStreamErrors = 0;
            _setStateIfActive(
              state.copyWith(
                streamConnected: true,
                connectionEpoch: state.connectionEpoch + 1,
                clearError: true,
              ),
            );
          },
          onReconnectScheduled: () {
            _setStateIfActive(state.copyWith(streamConnected: false));
          },
          onDisconnected: () {
            if (_currentUserId.isNotEmpty) {
              _setStateIfActive(state.copyWith(streamConnected: false));
            }
          },
          onConnectTimeout: () {
            // A connect timeout is transient -- the session retries with
            // backoff. Stay silent until repeated attempts have failed.
            _consecutiveStreamErrors++;
            final surface = _consecutiveStreamErrors >= _maxSilentStreamErrors;
            _setStateIfActive(
              state.copyWith(
                streamConnected: false,
                error: surface ? 'Notification stream timed out' : null,
                clearError: !surface,
              ),
            );
          },
          onError: (error, _) {
            if (kDebugMode) {
              debugPrint('[NotificationsRealtime] stream error: $error');
            }
            // Transient network drops auto-recover; only surface a user-facing
            // error for a non-transient failure or after repeated failures.
            _consecutiveStreamErrors++;
            final surface =
                !isTransientNetworkError(error) ||
                _consecutiveStreamErrors >= _maxSilentStreamErrors;
            _setStateIfActive(
              state.copyWith(
                streamConnected: false,
                error: surface ? error.toString() : null,
                clearError: !surface,
              ),
            );
          },
          onEvent: (streamItem) {
            _consecutiveStreamErrors = 0;
            _setStateIfActive(
              state.copyWith(
                streamConnected: true,
                unreadCount: streamItem.unreadCount,
                clearError: true,
              ),
            );
            final event = streamItem.event;
            if (event.whichPayload() ==
                notification.NotificationStreamEvent_Payload.notSet) {
              return;
            }
            if (!_eventController.isClosed) {
              _eventController.add(event);
            }
          },
        );
  }

  void _startStream() {
    if (_currentUserId.isEmpty) return;
    _ensureSession();
    _session?.restart(resetBackoff: true);
  }

  void onAppPaused() {
    if (_disposing) return;
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      shutdown();
      return;
    }
    _session?.pause();
    if (_currentUserId.isNotEmpty) {
      _setStateIfActive(state.copyWith(streamConnected: false));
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
    _startStream();
  }

  Future<void> syncAfterForegroundGap() async {
    if (_currentUserId.isEmpty) return;
    _startStream();
  }

  void shutdown() {
    _disposing = true;
    _session?.dispose();
    _session = null;
    _currentUserId = '';
  }
}

final notificationsRealtimeSessionProvider =
    NotifierProvider<
      NotificationsRealtimeSessionNotifier,
      NotificationsRealtimeState
    >(NotificationsRealtimeSessionNotifier.new);
