import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/realtime_bidi_session.dart';

Future<void> _pumpAsync([int turns = 6]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test(
    'pause cancels the active rpc without surfacing errors or reconnecting',
    () async {
      final unhandledErrors = <Object>[];

      await runZonedGuarded(
        () async {
          final attemptControllers = <StreamController<String>>[];
          final signalReasons = <Object>[];
          final signals = <AbortSignal?>[];
          final streamErrors = <Object>[];
          var reconnects = 0;

          final session = RealtimeBidiSession<String, String>(
            debugLabel: '[TestRealtime]',
            buildInitialRequest: () => 'ping',
            baseBackoffMs: 10,
            maxBackoffMs: 10,
            openStream: (input, {signal}) {
              final controller = StreamController<String>.broadcast(sync: true);
              attemptControllers.add(controller);
              signals.add(signal);

              late final StreamSubscription<String> inputSubscription;
              inputSubscription = input.listen((request) {
                if (request == 'ping' && !controller.isClosed) {
                  controller.add('pong');
                }
              });

              signal?.future.then((reason) async {
                signalReasons.add(reason);
                await inputSubscription.cancel();
                if (!controller.isClosed) {
                  controller.addError(reason);
                  await controller.close();
                }
              });
              return controller.stream;
            },
            onEvent: (_) {},
            onAttemptStarted: (_) {},
            onConnected: (_) {},
            onReconnectScheduled: () {
              reconnects++;
            },
            onDisconnected: () {},
            onError: (error, _) {
              streamErrors.add(error);
            },
          );

          addTearDown(session.dispose);

          session.start();
          await _pumpAsync();

          expect(session.isActive, isTrue);
          expect(signals.single, isNotNull);
          expect(attemptControllers, hasLength(1));

          session.pause();
          await _pumpAsync();
          await Future<void>.delayed(const Duration(milliseconds: 40));
          await _pumpAsync();

          expect(session.isActive, isFalse);
          expect(signalReasons, hasLength(1));
          expect(streamErrors, isEmpty);
          expect(reconnects, 0);
          expect(attemptControllers, hasLength(1));
        },
        (error, _) {
          unhandledErrors.add(error);
        },
      );

      expect(unhandledErrors, isEmpty);
    },
  );

  test(
    'pause consumes canceled errors from response subscription cleanup',
    () async {
      final unhandledErrors = <Object>[];

      await runZonedGuarded(
        () async {
          final streamErrors = <Object>[];
          var reconnects = 0;

          final session = RealtimeBidiSession<String, String>(
            debugLabel: '[TestRealtime]',
            buildInitialRequest: () => 'ping',
            baseBackoffMs: 10,
            maxBackoffMs: 10,
            openStream: (input, {signal}) {
              final controller = StreamController<String>(
                sync: true,
                onCancel: () => Future<void>.error(
                  ConnectException(Code.canceled, '[TestRealtime] paused'),
                ),
              );

              late final StreamSubscription<String> inputSubscription;
              inputSubscription = input.listen((request) {
                if (request == 'ping' && !controller.isClosed) {
                  controller.add('pong');
                }
              });
              signal?.future.then((_) {
                unawaited(inputSubscription.cancel());
              });

              return controller.stream;
            },
            onEvent: (_) {},
            onAttemptStarted: (_) {},
            onConnected: (_) {},
            onReconnectScheduled: () {
              reconnects++;
            },
            onDisconnected: () {},
            onError: (error, _) {
              streamErrors.add(error);
            },
          );

          addTearDown(session.dispose);

          session.start();
          await _pumpAsync();

          expect(session.isActive, isTrue);

          session.pause();
          await _pumpAsync();
          await Future<void>.delayed(const Duration(milliseconds: 40));
          await _pumpAsync();

          expect(session.isActive, isFalse);
          expect(streamErrors, isEmpty);
          expect(reconnects, 0);
        },
        (error, _) {
          unhandledErrors.add(error);
        },
      );

      expect(unhandledErrors, isEmpty);
    },
  );

  test(
    'pause handles unexpected cleanup errors without leaking globally',
    () async {
      final unhandledErrors = <Object>[];

      await runZonedGuarded(
        () async {
          final streamErrors = <Object>[];
          var reconnects = 0;

          final session = RealtimeBidiSession<String, String>(
            debugLabel: '[TestRealtime]',
            buildInitialRequest: () => 'ping',
            baseBackoffMs: 10,
            maxBackoffMs: 10,
            openStream: (input, {signal}) {
              final controller = StreamController<String>(
                sync: true,
                onCancel: () =>
                    Future<void>.error(StateError('cleanup failed')),
              );

              late final StreamSubscription<String> inputSubscription;
              inputSubscription = input.listen((request) {
                if (request == 'ping' && !controller.isClosed) {
                  controller.add('pong');
                }
              });
              signal?.future.then((_) {
                unawaited(inputSubscription.cancel());
              });

              return controller.stream;
            },
            onEvent: (_) {},
            onAttemptStarted: (_) {},
            onConnected: (_) {},
            onReconnectScheduled: () {
              reconnects++;
            },
            onDisconnected: () {},
            onError: (error, _) {
              streamErrors.add(error);
            },
          );

          addTearDown(session.dispose);

          session.start();
          await _pumpAsync();

          expect(session.isActive, isTrue);

          session.pause();
          await _pumpAsync();
          await Future<void>.delayed(const Duration(milliseconds: 40));
          await _pumpAsync();

          expect(session.isActive, isFalse);
          expect(streamErrors, isEmpty);
          expect(reconnects, 0);
        },
        (error, _) {
          unhandledErrors.add(error);
        },
      );

      expect(unhandledErrors, isEmpty);
    },
  );

  test('sends periodic heartbeats while connected and stops on pause', () async {
    final unhandledErrors = <Object>[];

    await runZonedGuarded(
      () async {
        final received = <String>[];

        final session = RealtimeBidiSession<String, String>(
          debugLabel: '[TestRealtime]',
          buildInitialRequest: () => 'ping',
          heartbeatInterval: const Duration(milliseconds: 20),
          buildHeartbeatRequest: () => 'hb',
          baseBackoffMs: 10,
          maxBackoffMs: 10,
          openStream: (input, {signal}) {
            final controller = StreamController<String>.broadcast(sync: true);
            input.listen((request) {
              received.add(request);
              // Respond to the initial ping so the session marks itself
              // connected, which starts the heartbeat timer.
              if (request == 'ping' && !controller.isClosed) {
                controller.add('pong');
              }
            });
            return controller.stream;
          },
          onEvent: (_) {},
          onAttemptStarted: (_) {},
          onConnected: (_) {},
          onReconnectScheduled: () {},
          onDisconnected: () {},
          onError: (_, _) {},
        );

        addTearDown(session.dispose);

        session.start();
        await _pumpAsync();
        await Future<void>.delayed(const Duration(milliseconds: 90));
        await _pumpAsync();

        final heartbeats = received.where((r) => r == 'hb').length;
        expect(heartbeats, greaterThanOrEqualTo(2));

        session.pause();
        await _pumpAsync();
        final countAfterPause = received.length;
        await Future<void>.delayed(const Duration(milliseconds: 60));
        await _pumpAsync();
        // No further heartbeats once paused.
        expect(received.length, countAfterPause);
      },
      (error, _) {
        unhandledErrors.add(error);
      },
    );

    expect(unhandledErrors, isEmpty);
  });

  test(
    'restart cancels the active rpc without surfacing errors and starts over',
    () async {
      final unhandledErrors = <Object>[];

      await runZonedGuarded(
        () async {
          final attemptControllers = <StreamController<String>>[];
          final signalReasons = <Object>[];
          final streamErrors = <Object>[];
          var reconnects = 0;
          var connected = 0;

          final session = RealtimeBidiSession<String, String>(
            debugLabel: '[TestRealtime]',
            buildInitialRequest: () => 'ping',
            baseBackoffMs: 10,
            maxBackoffMs: 10,
            openStream: (input, {signal}) {
              final controller = StreamController<String>.broadcast(sync: true);
              attemptControllers.add(controller);

              late final StreamSubscription<String> inputSubscription;
              inputSubscription = input.listen((request) {
                if (request == 'ping' && !controller.isClosed) {
                  controller.add('pong');
                }
              });

              signal?.future.then((reason) async {
                signalReasons.add(reason);
                await inputSubscription.cancel();
                if (!controller.isClosed) {
                  controller.addError(reason);
                  await controller.close();
                }
              });
              return controller.stream;
            },
            onEvent: (_) {},
            onAttemptStarted: (_) {},
            onConnected: (_) {
              connected++;
            },
            onReconnectScheduled: () {
              reconnects++;
            },
            onDisconnected: () {},
            onError: (error, _) {
              streamErrors.add(error);
            },
          );

          addTearDown(session.dispose);

          session.start();
          await _pumpAsync();

          expect(session.isActive, isTrue);
          expect(attemptControllers, hasLength(1));
          expect(connected, 1);

          session.restart(resetBackoff: true);
          await _pumpAsync();
          await Future<void>.delayed(const Duration(milliseconds: 40));
          await _pumpAsync();

          expect(session.isActive, isTrue);
          expect(signalReasons, hasLength(1));
          expect(signalReasons.single.toString(), contains('restarted'));
          expect(streamErrors, isEmpty);
          expect(reconnects, 0);
          expect(attemptControllers, hasLength(2));
          expect(connected, 2);
        },
        (error, _) {
          unhandledErrors.add(error);
        },
      );

      expect(unhandledErrors, isEmpty);
    },
  );
}
