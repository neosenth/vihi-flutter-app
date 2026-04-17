import 'dart:async';

import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/notifications/data/repositories/notification_repository.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_realtime_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
import 'package:vihi_api/user/v1/user.pb.dart';

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeConnectivityPlatform extends ConnectivityPlatform {
  final StreamController<List<ConnectivityResult>> _controller =
      StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    return const <ConnectivityResult>[ConnectivityResult.wifi];
  }

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _controller.stream;

  Future<void> dispose() async {
    await _controller.close();
  }
}

class _FakeNotificationRepository extends NotificationRepository {
  _FakeNotificationRepository({
    required Iterable<int> unreadCounts,
    Object? cancelCleanupError,
  }) : _cancelCleanupError = cancelCleanupError,
       _queuedUnreadCounts = List<int>.from(unreadCounts),
       super(_NoopTransport());

  final Object? _cancelCleanupError;
  final List<int> _queuedUnreadCounts;
  final List<notification.NotificationStreamCommand> commands =
      <notification.NotificationStreamCommand>[];
  final List<AbortSignal?> signals = <AbortSignal?>[];
  final List<Object> cancelReasons = <Object>[];
  final List<StreamController<notification.StreamNotificationsResponse>>
  _attemptControllers =
      <StreamController<notification.StreamNotificationsResponse>>[];
  StreamSubscription<notification.NotificationStreamCommand>?
  _inputSubscription;
  int openCalls = 0;

  @override
  Stream<notification.StreamNotificationsResponse> notificationStream(
    Stream<notification.NotificationStreamCommand> input, {
    AbortSignal? signal,
  }) {
    openCalls++;
    final controller =
        StreamController<notification.StreamNotificationsResponse>(
          sync: true,
          onCancel: () {
            final error = _cancelCleanupError;
            if (error == null) return null;
            return Future<void>.error(error);
          },
        );
    _attemptControllers.add(controller);
    signals.add(signal);
    _inputSubscription?.cancel();
    _inputSubscription = input.listen(commands.add);
    final unreadCount = _queuedUnreadCounts.isNotEmpty
        ? _queuedUnreadCounts.removeAt(0)
        : 0;
    scheduleMicrotask(() {
      controller.add(
        notification.StreamNotificationsResponse(unreadCount: unreadCount),
      );
    });
    signal?.future.then((reason) {
      cancelReasons.add(reason);
      unawaited(_inputSubscription?.cancel());
      if (!controller.isClosed) {
        controller.addError(reason);
        unawaited(controller.close());
      }
    });
    return controller.stream;
  }

  void failCurrent([Object error = 'stream failure']) {
    if (_attemptControllers.isEmpty) return;
    _attemptControllers.last.addError(error);
  }

  Future<void> dispose() async {
    await _inputSubscription?.cancel();
    for (final controller in _attemptControllers) {
      if (!controller.isClosed) {
        unawaited(controller.close());
      }
    }
  }
}

class _StaticAuthNotifier extends AuthStateNotifier {
  _StaticAuthNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

Future<void> _pumpAsync([int turns = 6]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ConnectivityPlatform originalConnectivityPlatform;
  late _FakeConnectivityPlatform fakeConnectivityPlatform;

  setUp(() {
    originalConnectivityPlatform = ConnectivityPlatform.instance;
    fakeConnectivityPlatform = _FakeConnectivityPlatform();
    ConnectivityPlatform.instance = fakeConnectivityPlatform;
  });

  tearDown(() async {
    ConnectivityPlatform.instance = originalConnectivityPlatform;
    await fakeConnectivityPlatform.dispose();
  });

  test('establishes on initial sync and sends one initial ping', () async {
    final repo = _FakeNotificationRepository(unreadCounts: const <int>[7]);
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(repo),
        authStateProvider.overrideWith(
          () => _StaticAuthNotifier(
            AuthState(
              status: AuthStatus.authenticated,
              user: User(id: 'viewer-1'),
            ),
          ),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repo.dispose();
    });

    container.read(notificationsRealtimeSessionProvider);
    await _pumpAsync();

    final state = container.read(notificationsRealtimeSessionProvider);
    expect(repo.openCalls, 1);
    expect(repo.commands, hasLength(1));
    expect(
      repo.commands.single.whichCommand(),
      notification.NotificationStreamCommand_Command.ping,
    );
    expect(state.streamConnected, isTrue);
    expect(state.unreadCount, 7);
    expect(state.connectionEpoch, 1);
  });

  test('reconnects after forced stream error', () async {
    final repo = _FakeNotificationRepository(unreadCounts: const <int>[2, 5]);
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(repo),
        authStateProvider.overrideWith(
          () => _StaticAuthNotifier(
            AuthState(
              status: AuthStatus.authenticated,
              user: User(id: 'viewer-1'),
            ),
          ),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repo.dispose();
    });

    container.read(notificationsRealtimeSessionProvider);
    await _pumpAsync();
    expect(
      container.read(notificationsRealtimeSessionProvider).connectionEpoch,
      1,
    );

    repo.failCurrent();
    await _pumpAsync();
    expect(
      container.read(notificationsRealtimeSessionProvider).streamConnected,
      isFalse,
    );

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    await _pumpAsync();

    final state = container.read(notificationsRealtimeSessionProvider);
    expect(repo.openCalls, 2);
    expect(
      repo.commands.where(
        (command) =>
            command.whichCommand() ==
            notification.NotificationStreamCommand_Command.ping,
      ),
      hasLength(2),
    );
    expect(state.streamConnected, isTrue);
    expect(state.unreadCount, 5);
    expect(state.connectionEpoch, 2);
  });

  test('pauses without reconnecting and restarts on app resume', () async {
    final repo = _FakeNotificationRepository(unreadCounts: const <int>[3, 8]);
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(repo),
        authStateProvider.overrideWith(
          () => _StaticAuthNotifier(
            AuthState(
              status: AuthStatus.authenticated,
              user: User(id: 'viewer-1'),
            ),
          ),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repo.dispose();
    });

    container.read(notificationsRealtimeSessionProvider);
    await _pumpAsync();

    expect(repo.openCalls, 1);
    expect(repo.signals.single, isNotNull);
    expect(
      container.read(notificationsRealtimeSessionProvider).streamConnected,
      isTrue,
    );

    container.read(notificationsRealtimeSessionProvider.notifier).onAppPaused();
    await _pumpAsync();

    expect(repo.cancelReasons, hasLength(1));
    expect(
      container.read(notificationsRealtimeSessionProvider).streamConnected,
      isFalse,
    );
    expect(container.read(notificationsRealtimeSessionProvider).error, isNull);

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    await _pumpAsync();
    expect(repo.openCalls, 1);

    container
        .read(notificationsRealtimeSessionProvider.notifier)
        .onAppResumed();
    await _pumpAsync();

    final state = container.read(notificationsRealtimeSessionProvider);
    expect(repo.openCalls, 2);
    expect(
      repo.commands.where(
        (command) =>
            command.whichCommand() ==
            notification.NotificationStreamCommand_Command.ping,
      ),
      hasLength(2),
    );
    expect(state.streamConnected, isTrue);
    expect(state.unreadCount, 8);
    expect(state.connectionEpoch, 2);
  });

  test(
    'app pause consumes production-like cancellation cleanup errors',
    () async {
      final unhandledErrors = <Object>[];

      await runZonedGuarded(
        () async {
          final repo = _FakeNotificationRepository(
            unreadCounts: const <int>[4, 9],
            cancelCleanupError: ConnectException(
              Code.canceled,
              '[NotificationsRealtime] paused',
            ),
          );
          final container = ProviderContainer(
            overrides: [
              notificationRepositoryProvider.overrideWithValue(repo),
              authStateProvider.overrideWith(
                () => _StaticAuthNotifier(
                  AuthState(
                    status: AuthStatus.authenticated,
                    user: User(id: 'viewer-1'),
                  ),
                ),
              ),
            ],
          );
          addTearDown(() async {
            container.dispose();
            await repo.dispose();
          });

          container.read(notificationsRealtimeSessionProvider);
          await _pumpAsync();

          expect(repo.openCalls, 1);
          expect(
            container
                .read(notificationsRealtimeSessionProvider)
                .streamConnected,
            isTrue,
          );

          container
              .read(notificationsRealtimeSessionProvider.notifier)
              .onAppPaused();
          await _pumpAsync();
          await Future<void>.delayed(const Duration(milliseconds: 40));
          await _pumpAsync();

          final pausedState = container.read(
            notificationsRealtimeSessionProvider,
          );
          expect(repo.cancelReasons, hasLength(1));
          expect(pausedState.streamConnected, isFalse);
          expect(pausedState.error, isNull);

          await Future<void>.delayed(const Duration(milliseconds: 1500));
          await _pumpAsync();
          expect(repo.openCalls, 1);

          container
              .read(notificationsRealtimeSessionProvider.notifier)
              .onAppResumed();
          await _pumpAsync();

          final resumedState = container.read(
            notificationsRealtimeSessionProvider,
          );
          expect(repo.openCalls, 2);
          expect(
            repo.commands.where(
              (command) =>
                  command.whichCommand() ==
                  notification.NotificationStreamCommand_Command.ping,
            ),
            hasLength(2),
          );
          expect(resumedState.streamConnected, isTrue);
          expect(resumedState.error, isNull);
          expect(resumedState.unreadCount, 9);
          expect(resumedState.connectionEpoch, 2);
        },
        (error, _) {
          unhandledErrors.add(error);
        },
      );

      expect(unhandledErrors, isEmpty);
    },
  );

  test(
    'foreground sync restart consumes production-like cancellation errors',
    () async {
      final unhandledErrors = <Object>[];

      await runZonedGuarded(
        () async {
          final repo = _FakeNotificationRepository(
            unreadCounts: const <int>[6, 10],
            cancelCleanupError: ConnectException(
              Code.canceled,
              '[NotificationsRealtime] restarted',
            ),
          );
          final container = ProviderContainer(
            overrides: [
              notificationRepositoryProvider.overrideWithValue(repo),
              authStateProvider.overrideWith(
                () => _StaticAuthNotifier(
                  AuthState(
                    status: AuthStatus.authenticated,
                    user: User(id: 'viewer-1'),
                  ),
                ),
              ),
            ],
          );
          addTearDown(() async {
            container.dispose();
            await repo.dispose();
          });

          container.read(notificationsRealtimeSessionProvider);
          await _pumpAsync();

          expect(repo.openCalls, 1);
          expect(
            container
                .read(notificationsRealtimeSessionProvider)
                .streamConnected,
            isTrue,
          );

          await container
              .read(notificationsRealtimeSessionProvider.notifier)
              .syncAfterForegroundGap();
          await _pumpAsync();
          await Future<void>.delayed(const Duration(milliseconds: 40));
          await _pumpAsync();

          final state = container.read(notificationsRealtimeSessionProvider);
          expect(repo.cancelReasons, hasLength(1));
          expect(repo.cancelReasons.single.toString(), contains('restarted'));
          expect(repo.openCalls, 2);
          expect(
            repo.commands.where(
              (command) =>
                  command.whichCommand() ==
                  notification.NotificationStreamCommand_Command.ping,
            ),
            hasLength(2),
          );
          expect(state.streamConnected, isTrue);
          expect(state.error, isNull);
          expect(state.unreadCount, 10);
          expect(state.connectionEpoch, 2);
        },
        (error, _) {
          unhandledErrors.add(error);
        },
      );

      expect(unhandledErrors, isEmpty);
    },
  );
}
