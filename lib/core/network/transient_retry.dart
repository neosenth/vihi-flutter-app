import 'dart:async';

import '../services/network_error_classifier.dart';

/// Default backoff schedule (milliseconds) -- matches the retry interceptor.
const List<int> _defaultRetryDelaysMs = [1000, 2000, 4000];

/// Runs [action], retrying on transient network failures (dropped/reset/closed
/// connections, DNS blips, HTTP/2 idle closes).
///
/// Intended for **idempotent** operations only -- e.g. confirm-upload or
/// publish, which yield the same result when repeated. Do NOT use for
/// non-idempotent mutations (e.g. create-draft) without an idempotency key, or a
/// retry could duplicate the resource.
///
/// Rethrows immediately on a non-transient error (so genuine failures surface
/// fast) and after the retries are exhausted. Classification is shared with the
/// telemetry downgrade via [isTransientNetworkError].
Future<T> retryTransient<T>(
  Future<T> Function() action, {
  List<int> retryDelaysMs = _defaultRetryDelaysMs,
}) async {
  for (var attempt = 0; attempt <= retryDelaysMs.length; attempt++) {
    try {
      return await action();
    } catch (error) {
      if (attempt >= retryDelaysMs.length || !isTransientNetworkError(error)) {
        rethrow;
      }
      await Future<void>.delayed(Duration(milliseconds: retryDelaysMs[attempt]));
    }
  }
  throw StateError('retryTransient loop exhausted');
}
