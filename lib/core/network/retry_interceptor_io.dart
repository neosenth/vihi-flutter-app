import 'dart:async';
import 'dart:io';

import 'package:connectrpc/connect.dart';

/// IO implementation (mobile/desktop). Checks SocketException, OSError,
/// ConnectException, TimeoutException, and error message.
bool isRetryableError(Object error) {
  if (error is SocketException) return true;
  if (error is TimeoutException) return true;
  if (error is OSError) return true;
  if (error is ConnectException) {
    return error.code == Code.unavailable || error.code == Code.unknown;
  }
  final msg = error.toString().toLowerCase();
  return msg.contains('socket') ||
      msg.contains('connection timed out') ||
      msg.contains('connection refused') ||
      msg.contains('network is unreachable');
}
