import 'package:connectrpc/connect.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/network/api_client.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/core/storage/auth_storage.dart';

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());

  String? storedToken;
  int setMediaTokenCalls = 0;

  @override
  Future<void> setMediaToken(String token) async {
    setMediaTokenCalls++;
    storedToken = token;
  }
}

UnaryRequest<String, String> _buildRequest() {
  final spec = Spec<String, String>(
    '/vihi.test.v1.TestService/Method',
    StreamType.unary,
    () => '',
    () => '',
  );
  return UnaryRequest<String, String>(
    spec,
    'https://example.com',
    Headers(),
    'input',
    CancelableSignal(),
  );
}

UnaryResponse<String, String> _buildResponse(String? setCookie) {
  final headers = Headers();
  if (setCookie != null) {
    headers['set-cookie'] = setCookie;
  }
  return UnaryResponse<String, String>(
    _buildRequest().spec,
    headers,
    'output',
    Headers(),
  );
}

void main() {
  final shutdownCoordinator = AppShutdownCoordinator.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  test(
    'cookie interceptor persists media token while app is running',
    () async {
      final storage = _FakeAuthStorage();
      String? callbackToken;
      final interceptor = createMediaCookieInterceptor(
        storage,
        onToken: (token) => callbackToken = token,
      );

      final response = await interceptor<String, String>(
        (request) async =>
            _buildResponse('vihi_media_token=token-123; Path=/; HttpOnly'),
      )(_buildRequest());

      expect(response.headers['set-cookie'], contains('token-123'));
      expect(storage.setMediaTokenCalls, 1);
      expect(storage.storedToken, 'token-123');
      expect(callbackToken, 'token-123');
    },
  );

  test(
    'cookie interceptor skips persistence once shutdown has started',
    () async {
      final storage = _FakeAuthStorage();
      String? callbackToken;
      final interceptor = createMediaCookieInterceptor(
        storage,
        onToken: (token) => callbackToken = token,
      );

      await shutdownCoordinator.beginExit(
        beforeExit: () async {},
        exitApp: () async {},
      );

      final response = await interceptor<String, String>(
        (request) async =>
            _buildResponse('vihi_media_token=token-123; Path=/; HttpOnly'),
      )(_buildRequest());

      expect(response.headers['set-cookie'], contains('token-123'));
      expect(storage.setMediaTokenCalls, 0);
      expect(storage.storedToken, isNull);
      expect(callbackToken, isNull);
    },
  );

  test(
    'reachability interceptor marks network reachable after success',
    () async {
      var reachableCalls = 0;
      final interceptor = createConnectivityReachabilityInterceptor(
        () => reachableCalls++,
      );

      final response = await interceptor<String, String>(
        (request) async => _buildResponse(null),
      )(_buildRequest());

      expect((response as UnaryResponse<String, String>).message, 'output');
      expect(reachableCalls, 1);
    },
  );

  test(
    'reachability interceptor does not mark reachable during shutdown',
    () async {
      var reachableCalls = 0;
      final interceptor = createConnectivityReachabilityInterceptor(
        () => reachableCalls++,
      );

      await shutdownCoordinator.beginExit(
        beforeExit: () async {},
        exitApp: () async {},
      );

      await interceptor<String, String>(
        (request) async => _buildResponse(null),
      )(_buildRequest());

      expect(reachableCalls, 0);
    },
  );
}
