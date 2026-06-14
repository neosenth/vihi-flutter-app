import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/network/transient_retry.dart';

void main() {
  group('retryTransient', () {
    test('retries a transient failure then succeeds', () async {
      var calls = 0;
      final result = await retryTransient<int>(
        () async {
          calls++;
          if (calls < 3) {
            throw const SocketException('Connection reset by peer');
          }
          return 42;
        },
        retryDelaysMs: const [1, 1, 1],
      );
      expect(result, 42);
      expect(calls, 3);
    });

    test('does not retry a non-transient error', () async {
      var calls = 0;
      await expectLater(
        retryTransient<int>(
          () async {
            calls++;
            throw StateError('boom');
          },
          retryDelaysMs: const [1, 1, 1],
        ),
        throwsA(isA<StateError>()),
      );
      expect(calls, 1);
    });

    test('rethrows after exhausting retries', () async {
      var calls = 0;
      await expectLater(
        retryTransient<int>(
          () async {
            calls++;
            throw const SocketException('Failed host lookup');
          },
          retryDelaysMs: const [1, 1],
        ),
        throwsA(isA<SocketException>()),
      );
      expect(calls, 3); // initial attempt + 2 retries
    });
  });
}
