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

      if (accessToken != null && accessToken.isNotEmpty) {
        // Add Authorization header
        req.headers['Authorization'] = 'Bearer $accessToken';
      }

      try {
        return await next(req);
      } on ConnectException catch (e) {
        // Handle 401 Unauthorized - try to refresh token
        if (e.code == Code.unauthenticated) {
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
