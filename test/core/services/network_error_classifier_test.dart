import 'dart:async';
import 'dart:io';

import 'package:connectrpc/connect.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:vihi/core/services/network_error_classifier.dart';

void main() {
  group('isTransientNetworkError', () {
    test('true for SocketException / failed host lookup', () {
      expect(
        isTransientNetworkError(
          const SocketException('Failed host lookup: media.vihi.neosenth.com'),
        ),
        isTrue,
      );
    });

    test('true for ClientException wrapping a SocketException', () {
      // This is exactly the shape of the avatar crash from Crashlytics.
      expect(
        isTransientNetworkError(
          ClientException(
            'ClientException with SocketException: Failed host lookup',
          ),
        ),
        isTrue,
      );
    });

    test('true for timeout and dropped-connection messages', () {
      expect(isTransientNetworkError(TimeoutException('x')), isTrue);
      expect(
        isTransientNetworkError(Exception('Connection reset by peer')),
        isTrue,
      );
      expect(
        isTransientNetworkError(
          Exception('Connection closed before full header was received'),
        ),
        isTrue,
      );
    });

    test('true for ConnectException unavailable/unknown', () {
      expect(
        isTransientNetworkError(ConnectException(Code.unavailable, 'x')),
        isTrue,
      );
      expect(
        isTransientNetworkError(ConnectException(Code.unknown, 'x')),
        isTrue,
      );
    });

    test('false for non-network errors', () {
      expect(isTransientNetworkError(StateError('boom')), isFalse);
      expect(isTransientNetworkError(ArgumentError('bad arg')), isFalse);
      expect(
        isTransientNetworkError(
          ConnectException(Code.invalidArgument, 'bad etag'),
        ),
        isFalse,
      );
    });
  });
}
