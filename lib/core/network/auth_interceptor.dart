import 'package:connectrpc/connect.dart';

import '../storage/auth_storage.dart';

/// Creates an auth interceptor that injects JWT tokens into requests
Interceptor createAuthInterceptor(AuthStorage storage) {
  return <I extends Object, O extends Object>(AnyFn<I, O> next) {
    return (Request<I, O> req) async {
      // Get access token from storage
      final accessToken = await storage.getAccessToken();

      if (accessToken != null && accessToken.isNotEmpty) {
        // Add Authorization header
        req.headers['Authorization'] = 'Bearer $accessToken';
      }

      try {
        return await next(req);
      } on ConnectException catch (e) {
        // Handle 401 Unauthorized - could implement token refresh here
        if (e.code == Code.unauthenticated) {
          // Token might be expired, try to refresh
          final refreshed = await _tryRefreshToken(storage);
          if (refreshed) {
            // Retry with new token
            final newToken = await storage.getAccessToken();
            req.headers['Authorization'] = 'Bearer $newToken';
            return await next(req);
          }
        }
        rethrow;
      }
    };
  };
}

/// Attempt to refresh the access token using the refresh token
Future<bool> _tryRefreshToken(AuthStorage storage) async {
  // TODO: Implement token refresh logic
  // This would call the RefreshToken RPC
  // For now, return false to indicate refresh failed
  return false;
}

/// Logging interceptor for debugging
Interceptor createLoggingInterceptor({bool enabled = true}) {
  return <I extends Object, O extends Object>(AnyFn<I, O> next) {
    return (Request<I, O> req) async {
      if (!enabled) return await next(req);

      final startTime = DateTime.now();
      // ignore: avoid_print
      print('[API] → ${req.spec.procedure}');

      try {
        final response = await next(req);
        final duration = DateTime.now().difference(startTime).inMilliseconds;
        // ignore: avoid_print
        print('[API] ← ${req.spec.procedure} (${duration}ms)');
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
