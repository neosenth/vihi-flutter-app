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
}
