import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/device/app_device_metadata.dart';
import 'package:vihi/core/storage/auth_storage.dart';

class _FakeFlutterSecureStorage extends FlutterSecureStorage {
  _FakeFlutterSecureStorage({Map<String, String> initialValues = const {}})
    : _values = <String, String>{...initialValues};

  final Map<String, String> _values;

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
    if (value == null) {
      _values.remove(key);
      return;
    }
    _values[key] = value;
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
    _values.remove(key);
  }
}

void main() {
  test('load creates and persists stable install device metadata', () async {
    var generatedIds = 0;
    final storage = AuthStorage(_FakeFlutterSecureStorage());
    final service = AppDeviceMetadataService(
      storage: storage,
      targetPlatformProvider: () => TargetPlatform.android,
      deviceIdFactory: () {
        generatedIds += 1;
        return 'install-device-123';
      },
      deviceNameLoader: (_) async => 'Google Pixel 9',
      packageMetadataLoader: () async => const AppPackageMetadata(
        version: '1.2.3',
        buildNumber: '45',
        packageName: 'com.neosenth.vihi',
      ),
    );

    final first = await service.load();
    final second = await service.load();

    expect(generatedIds, 1);
    expect(first.installDeviceId, 'install-device-123');
    expect(second.installDeviceId, 'install-device-123');
    expect(first.deviceName, 'Google Pixel 9');
    expect(first.targetPlatform, TargetPlatform.android);
    expect(first.platform, 'android');
    expect(first.appVersion, '1.2.3+45');
    expect(first.packageName, 'com.neosenth.vihi');
  });

  test(
    'load falls back to non-empty values when platform metadata fails',
    () async {
      final storage = AuthStorage(_FakeFlutterSecureStorage());
      final service = AppDeviceMetadataService(
        storage: storage,
        targetPlatformProvider: () => TargetPlatform.iOS,
        deviceIdFactory: () => 'install-device-ios',
        deviceNameLoader: (_) async => throw StateError('device unavailable'),
        packageMetadataLoader: () async =>
            throw StateError('package unavailable'),
      );

      final metadata = await service.load();

      expect(metadata.installDeviceId, 'install-device-ios');
      expect(metadata.deviceName, 'iPhone');
      expect(metadata.platform, 'ios');
      expect(metadata.appVersion, isEmpty);
      expect(metadata.packageName, isEmpty);
    },
  );
}
