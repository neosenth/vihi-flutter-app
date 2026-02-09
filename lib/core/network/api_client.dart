import 'package:connectrpc/connect.dart';
import 'package:connectrpc/http2.dart';
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as protocol;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/auth_storage.dart';
import 'auth_interceptor.dart';
import 'media_token_provider.dart';
import 'token_refresh_service.dart';

// Global callback for logout - will be set by the app
Future<void> Function()? _globalLogoutCallback;

/// Set the global logout callback
void setGlobalLogoutCallback(Future<void> Function() callback) {
  _globalLogoutCallback = callback;
}

/// Provider for base transport without auth (used for token refresh)
final baseTransportProvider = Provider<Transport>((ref) {
  final config = ref.watch(appConfigProvider);

  final httpClient = createHttpClient();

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
  final tokenRefreshService = ref.watch(tokenRefreshServiceProvider);

  // Create HTTP/2 client (required for bidi streaming e.g. MessageStream)
  final httpClient = createHttpClient();

  // Create interceptors
  final interceptors = <Interceptor>[
    createAuthInterceptor(
      getAccessToken: () => storage.getAccessToken(),
      tokenRefreshService: tokenRefreshService,
    ),
    _createCookieInterceptor(
      storage,
      onToken: (t) => ref.read(mediaTokenProvider.notifier).setToken(t),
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
Interceptor _createCookieInterceptor(
  AuthStorage storage, {
  required void Function(String token) onToken,
}) {
  return <I extends Object, O extends Object>(AnyFn<I, O> next) {
    return (Request<I, O> req) async {
      final response = await next(req);
      final setCookie = response.headers['set-cookie'];

      if (setCookie != null && setCookie.contains('vihi_media_token=')) {
        // Extract token using regex or split
        final match = RegExp(r'vihi_media_token=([^;]+)').firstMatch(setCookie);
        if (match != null) {
          final token = match.group(1);
          if (token != null) {
            // Store it for video player to use
            storage.setMediaToken(token);
            onToken(token);
          }
        }
      }
      return response;
    };
  };
}

/// Provider for creating a typed service client
/// Usage: final userService = UserServiceClient(ref.watch(transportProvider));
