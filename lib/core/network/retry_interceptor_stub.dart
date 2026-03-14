import 'dart:async';

import 'package:connectrpc/connect.dart';

/// Stub implementation for web (no dart:io). Checks ConnectException,
/// TimeoutException, and error message for network-related failures.
bool isRetryableError(Object error) {
  if (error is TimeoutException) return true;
  if (error is ConnectException) {
    return error.code == Code.unavailable || error.code == Code.unknown;
  }
  final msg = error.toString().toLowerCase();
  return msg.contains('socket') ||
      msg.contains('connection timed out') ||
      msg.contains('connection refused') ||
      msg.contains('network is unreachable');
}
