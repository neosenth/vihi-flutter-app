import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/core/storage/auth_storage.dart';

class _FakeFlutterSecureStorage extends FlutterSecureStorage {
  _FakeFlutterSecureStorage({this.initialValues = const <String, String>{}})
    : _values = <String, String>{...initialValues};

  final Map<String, String> initialValues;
  final Map<String, String> _values;
  int readCalls = 0;
  int writeCalls = 0;
  int deleteCalls = 0;
  int deleteAllCalls = 0;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    readCalls++;
    return _values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    writeCalls++;
    if (value == null) {
      _values.remove(key);
      return;
    }
    _values[key] = value;
  }

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deleteAllCalls++;
    _values.clear();
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deleteCalls++;
    _values.remove(key);
  }
}

void main() {
  final shutdownCoordinator = AppShutdownCoordinator.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  test(
    'shutdown blocks secure storage reads and writes with safe defaults',
    () async {
      final storage = _FakeFlutterSecureStorage(
        initialValues: <String, String>{
          AuthStorageKeys.accessToken: 'token-123',
          AuthStorageKeys.isNewUser: 'true',
        },
      );
      final authStorage = AuthStorage(storage);

      await shutdownCoordinator.beginExit(
        beforeExit: () async {},
        exitApp: () async {},
      );

      expect(await authStorage.getAccessToken(), isNull);
      expect(await authStorage.getIsNewUser(), isFalse);

      await authStorage.setAccessToken('next-token');
      await authStorage.clearAll();

      expect(storage.readCalls, 0);
      expect(storage.writeCalls, 0);
      expect(storage.deleteCalls, 0);
      expect(storage.deleteAllCalls, 0);
    },
  );

  test('clearAll preserves stable install device id only', () async {
    final storage = _FakeFlutterSecureStorage(
      initialValues: <String, String>{
        AuthStorageKeys.installDeviceId: 'install-123',
        AuthStorageKeys.notificationDeviceId: 'notification-device-123',
        AuthStorageKeys.accessToken: 'token-123',
        AuthStorageKeys.refreshToken: 'refresh-123',
      },
    );
    final authStorage = AuthStorage(storage);

    await authStorage.clearAll();

    expect(await authStorage.getInstallDeviceId(), 'install-123');
    expect(await authStorage.getNotificationDeviceId(), isNull);
    expect(await authStorage.getAccessToken(), isNull);
    expect(await authStorage.getRefreshToken(), isNull);
    expect(storage.deleteAllCalls, 0);
  });
}
