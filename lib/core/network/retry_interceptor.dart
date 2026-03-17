import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:flutter/foundation.dart';

import 'retry_interceptor_stub.dart'
    if (dart.library.io) 'retry_interceptor_io.dart'
    as retry;

/// Retry delays for transient network errors (seconds).
const List<int> _retryDelays = [1, 2, 4];

/// Procedure method prefixes considered idempotent (safe to retry).
/// Get, List, Stream, Register are read-only or idempotent.
const List<String> _idempotentPrefixes = ['Get', 'List', 'Stream', 'Register'];

/// Creates an interceptor that retries unary RPCs on transient network errors.
/// Only retries idempotent procedures (Get*, List*, Stream*, Register*) to
/// avoid double-submit on mutating calls.
Interceptor createRetryInterceptor() {
  return <I extends Object, O extends Object>(AnyFn<I, O> next) {
    return (Request<I, O> req) async {
      // Only retry unary requests; stream consumers handle reconnection.
      if (req is! UnaryRequest<I, O>) {
        return next(req);
      }

      final procedure = req.spec.procedure;
      final methodName = procedure.contains('/')
          ? procedure.split('/').last
          : '';
      if (!_isIdempotent(methodName)) {
        return next(req);
      }

      for (var attempt = 0; attempt <= _retryDelays.length; attempt++) {
        try {
          return await next(req);
        } catch (e) {
          if (!retry.isRetryableError(e) || attempt >= _retryDelays.length) {
            rethrow;
          }
          final delaySeconds = _retryDelays[attempt];
          if (kDebugMode) {
            debugPrint(
              '[RetryInterceptor] ${req.spec.procedure} attempt ${attempt + 1} failed: $e, retrying in ${delaySeconds}s',
            );
          }
          await Future<void>.delayed(Duration(seconds: delaySeconds));
        }
      }
      throw StateError('Retry loop exhausted');
    };
  };
}

bool _isIdempotent(String methodName) {
  if (methodName.isEmpty) return false;
  final lower = methodName.toLowerCase();
  for (final prefix in _idempotentPrefixes) {
    if (lower.startsWith(prefix.toLowerCase())) return true;
  }
  return false;
}
