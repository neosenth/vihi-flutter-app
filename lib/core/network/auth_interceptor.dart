import 'package:connectrpc/connect.dart';

import 'token_refresh_service.dart';

/// Creates an auth interceptor that injects JWT tokens into requests
/// and handles automatic token refresh on 401 errors.
Interceptor createAuthInterceptor({
  required Future<String?> Function() getAccessToken,
  required TokenRefreshService tokenRefreshService,
}) {
  return <I extends Object, O extends Object>(AnyFn<I, O> next) {
    return (Request<I, O> req) async {
      // Get access token from storage
      final accessToken = await getAccessToken();
      final hadToken = accessToken != null && accessToken.isNotEmpty;

      if (hadToken) {
        // Add Authorization header
        req.headers['Authorization'] = 'Bearer $accessToken';
      }

      try {
        return await next(req);
      } on ConnectException catch (e) {
        // Handle 401 Unauthorized - try to refresh token. Only when we actually
        // sent a token: a guest (no token) calling a protected path legitimately
        // gets 401 — refreshing would fail and force a spurious logout, dropping
        // their guest session. Let the 401 propagate untouched instead.
        if (e.code == Code.unauthenticated && hadToken) {
          final refreshed = await tokenRefreshService.refreshToken();
          if (refreshed) {
            // Retry with new token
            final newToken = await getAccessToken();
            if (newToken != null && newToken.isNotEmpty) {
              req.headers['Authorization'] = 'Bearer $newToken';
              return await next(req);
            }
          }
          // If refresh failed, the service will have triggered logout
        }
        rethrow;
      }
    };
  };
}

/// Max length for logged request/response body (avoids log spam).
const int _kMaxLogBodyLength = 2000;
const List<String> _sensitiveLogKeys = <String>[
  'accessToken',
  'refreshToken',
  'authorization',
  'idToken',
  'token',
  'password',
];

String _redactSensitiveFragments(String input) {
  var out = input;
  for (final key in _sensitiveLogKeys) {
    final quoted = RegExp('("$key"\\s*:\\s*")([^"]+)(")', caseSensitive: false);
    out = out.replaceAllMapped(
      quoted,
      (m) => '${m.group(1)}<redacted>${m.group(3)}',
    );
    final bare = RegExp(
      '($key\\s*[:=]\\s*)([^,\\s\\}\\]]+)',
      caseSensitive: false,
    );
    out = out.replaceAllMapped(bare, (m) => '${m.group(1)}<redacted>');
  }
  out = out.replaceAllMapped(
    RegExp(r'Bearer\s+[A-Za-z0-9\-\._~\+/]+=*', caseSensitive: false),
    (_) => 'Bearer <redacted>',
  );
  return out;
}

String _bodySummary(Object? message) {
  if (message == null) return 'null';
  final s = _redactSensitiveFragments(message.toString());
  if (s.length <= _kMaxLogBodyLength) return s;
  return '${s.substring(0, _kMaxLogBodyLength)}... (${s.length} chars)';
}

/// Logging interceptor for debugging.
/// [enabled]: if false, no logging.
/// [logRequestResponse]: when true, log request and response bodies (procedure + duration always logged when enabled).
Interceptor createLoggingInterceptor({
  bool enabled = true,
  bool logRequestResponse = false,
}) {
  return <I extends Object, O extends Object>(AnyFn<I, O> next) {
    return (Request<I, O> req) async {
      if (!enabled) return await next(req);

      final startTime = DateTime.now();
      // ignore: avoid_print
      print('[API] → ${req.spec.procedure}');
      if (logRequestResponse && req is UnaryRequest<I, O>) {
        // ignore: avoid_print
        print('[API]   request: ${_bodySummary(req.message)}');
      }

      try {
        final response = await next(req);
        final duration = DateTime.now().difference(startTime).inMilliseconds;
        // ignore: avoid_print
        print('[API] ← ${req.spec.procedure} (${duration}ms)');
        if (logRequestResponse && response is UnaryResponse<I, O>) {
          // ignore: avoid_print
          print('[API]   response: ${_bodySummary(response.message)}');
        }
        return response;
      } catch (e) {
        final duration = DateTime.now().difference(startTime).inMilliseconds;
        // ignore: avoid_print
        print('[API] ✗ ${req.spec.procedure} (${duration}ms): $e');
        rethrow;
      }
    };
  };
}
