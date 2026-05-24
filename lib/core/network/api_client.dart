import 'package:connectrpc/connect.dart';
import 'package:connectrpc/http2.dart';
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as protocol;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../services/app_shutdown_coordinator.dart';
import '../storage/auth_storage.dart';
import 'auth_interceptor.dart';
import 'media_cdn_config.dart';
import 'network_recovery_notifier.dart';
import 'retry_interceptor.dart';
import 'media_token_provider.dart';
import 'token_refresh_service.dart';

// Global callback for logout - will be set by the app
Future<void> Function()? _globalLogoutCallback;

/// Set the global logout callback
void setGlobalLogoutCallback(Future<void> Function() callback) {
  _globalLogoutCallback = callback;
}

const Duration _http2PingInterval = Duration(seconds: 60);
const Duration _http2PingTimeout = Duration(seconds: 20);
const Duration _http2IdleConnectionTimeout = Duration(minutes: 15);

HttpClient _createConfiguredHttpClient() {
  return createHttpClient(
    transport: Http2ClientTransport(
      pingInterval: _http2PingInterval,
      pingTimeout: _http2PingTimeout,
      idleConnectionTimeout: _http2IdleConnectionTimeout,
    ),
  );
}

/// Provider for base transport without auth (used for token refresh)
final baseTransportProvider = Provider<Transport>((ref) {
  final config = ref.watch(appConfigProvider);

  final httpClient = _createConfiguredHttpClient();

  return protocol.Transport(
    baseUrl: config.apiBaseUrl,
    codec: const ProtoCodec(),
    httpClient: httpClient,
    interceptors: [],
  );
});

/// Provider for TokenRefreshService
final tokenRefreshServiceProvider = Provider<TokenRefreshService>((ref) {
  final storage = ref.watch(authStorageProvider);
  final baseTransport = ref.watch(baseTransportProvider);

  return TokenRefreshService(
    storage: storage,
    getTransport: () => baseTransport,
    onLogout: () async {
      if (_globalLogoutCallback != null) {
        await _globalLogoutCallback!();
      }
    },
  );
});

/// Provider for the ConnectRPC transport with auth interceptor
final transportProvider = Provider<Transport>((ref) {
  final config = ref.watch(appConfigProvider);
  final storage = ref.watch(authStorageProvider);
  final networkRecovery = ref.watch(networkRecoveryServiceProvider);
  final tokenRefreshService = ref.watch(tokenRefreshServiceProvider);

  // Create HTTP/2 client (required for bidirectional streaming e.g. MessageStream)
  final httpClient = _createConfiguredHttpClient();

  // Create interceptors (order: retry wraps auth wraps cookie wraps logging)
  final interceptors = <Interceptor>[
    createRetryInterceptor(),
    createConnectivityReachabilityInterceptor(networkRecovery.markReachable),
    createAuthInterceptor(
      getAccessToken: () => storage.getAccessToken(),
      tokenRefreshService: tokenRefreshService,
    ),
    createMediaCookieInterceptor(
      storage,
      onToken: (t) {
        if (!ref.mounted) return;
        ref.read(mediaTokenProvider.notifier).setToken(t);
      },
    ),
  ];

  if (config.enableLogging || config.enableApiRequestLogging) {
    interceptors.add(
      createLoggingInterceptor(
        enabled: true,
        logRequestResponse: config.enableApiRequestLogging,
      ),
    );
  }

  // Create transport with Connect protocol
  return protocol.Transport(
    baseUrl: config.apiBaseUrl,
    codec: const ProtoCodec(),
    httpClient: httpClient,
    interceptors: interceptors,
  );
});

/// Interceptor to capture media tokens from Set-Cookie headers
Interceptor createConnectivityReachabilityInterceptor(
  void Function() onReachable,
) {
  return <I extends Object, O extends Object>(AnyFn<I, O> next) {
    return (Request<I, O> req) async {
      final response = await next(req);
      if (!AppShutdownCoordinator.instance.isShuttingDown) {
        onReachable();
      }
      return response;
    };
  };
}

/// Interceptor to capture media tokens from Set-Cookie headers
Interceptor createMediaCookieInterceptor(
  AuthStorage storage, {
  required void Function(String token) onToken,
}) {
  return <I extends Object, O extends Object>(AnyFn<I, O> next) {
    return (Request<I, O> req) async {
      final response = await next(req);
      if (AppShutdownCoordinator.instance.isShuttingDown) {
        return response;
      }
      final setCookie = response.headers['set-cookie'];

      if (setCookie != null) {
        final token = extractMediaTokenFromSetCookie(setCookie);
        if (token != null && token.isNotEmpty) {
          // Store it for video player to use
          await storage.setMediaToken(token);
          if (AppShutdownCoordinator.instance.isShuttingDown) {
            return response;
          }
          onToken(token);
        }
      }
      return response;
    };
  };
}

/// Provider for creating a typed service client
/// Usage: final userService = UserServiceClient(ref.watch(transportProvider));
