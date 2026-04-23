import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../storage/auth_storage.dart';

class AppPackageMetadata {
  const AppPackageMetadata({
    required this.version,
    required this.buildNumber,
    required this.packageName,
  });

  final String version;
  final String buildNumber;
  final String packageName;

  String get versionLabel {
    if (version.isEmpty) return '';
    return buildNumber.isEmpty ? version : '$version+$buildNumber';
  }
}

class AppDeviceMetadata {
  const AppDeviceMetadata({
    required this.installDeviceId,
    required this.deviceName,
    required this.targetPlatform,
    required this.platform,
    required this.appVersion,
    required this.packageName,
  });

  final String installDeviceId;
  final String deviceName;
  final TargetPlatform targetPlatform;
  final String platform;
  final String appVersion;
  final String packageName;
}

typedef AppPackageMetadataLoader = Future<AppPackageMetadata> Function();
typedef AppDeviceNameLoader = Future<String> Function(TargetPlatform platform);
typedef AppDeviceIdFactory = String Function();
typedef AppTargetPlatformProvider = TargetPlatform Function();

class AppDeviceMetadataService {
  AppDeviceMetadataService({
    required AuthStorage storage,
    AppPackageMetadataLoader? packageMetadataLoader,
    AppDeviceNameLoader? deviceNameLoader,
    AppDeviceIdFactory? deviceIdFactory,
    AppTargetPlatformProvider? targetPlatformProvider,
  }) : _storage = storage,
       _packageMetadataLoader =
           packageMetadataLoader ?? _defaultPackageMetadataLoader,
       _deviceNameLoader = deviceNameLoader ?? _defaultDeviceNameLoader,
       _deviceIdFactory = deviceIdFactory ?? const Uuid().v4,
       _targetPlatformProvider =
           targetPlatformProvider ?? (() => defaultTargetPlatform);

  final AuthStorage _storage;
  final AppPackageMetadataLoader _packageMetadataLoader;
  final AppDeviceNameLoader _deviceNameLoader;
  final AppDeviceIdFactory _deviceIdFactory;
  final AppTargetPlatformProvider _targetPlatformProvider;

  Future<AppDeviceMetadata> load() async {
    final targetPlatform = _targetPlatformProvider();
    final results = await Future.wait<Object>([
      _getOrCreateInstallDeviceId(),
      _loadPackageMetadataSafely(),
      _loadDeviceNameSafely(targetPlatform),
    ]);
    final packageMetadata = results[1] as AppPackageMetadata;

    return AppDeviceMetadata(
      installDeviceId: results[0] as String,
      deviceName: results[2] as String,
      targetPlatform: targetPlatform,
      platform: _platformLabel(targetPlatform),
      appVersion: packageMetadata.versionLabel,
      packageName: packageMetadata.packageName,
    );
  }

  Future<String> _getOrCreateInstallDeviceId() async {
    final existing = (await _storage.getInstallDeviceId())?.trim();
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final next = _deviceIdFactory().trim();
    final deviceId = next.isEmpty ? const Uuid().v4() : next;
    await _storage.setInstallDeviceId(deviceId);
    return deviceId;
  }

  Future<AppPackageMetadata> _loadPackageMetadataSafely() async {
    try {
      return await _packageMetadataLoader();
    } catch (_) {
      return const AppPackageMetadata(
        version: '',
        buildNumber: '',
        packageName: '',
      );
    }
  }

  Future<String> _loadDeviceNameSafely(TargetPlatform platform) async {
    try {
      final name = (await _deviceNameLoader(platform)).trim();
      if (name.isNotEmpty) {
        return name;
      }
    } catch (_) {
      // Fall through to a stable, non-empty platform fallback.
    }
    return _fallbackDeviceName(platform);
  }
}

Future<AppPackageMetadata> _defaultPackageMetadataLoader() async {
  final packageInfo = await PackageInfo.fromPlatform();
  return AppPackageMetadata(
    version: packageInfo.version.trim(),
    buildNumber: packageInfo.buildNumber.trim(),
    packageName: packageInfo.packageName.trim(),
  );
}

Future<String> _defaultDeviceNameLoader(TargetPlatform platform) async {
  final deviceInfo = DeviceInfoPlugin();
  if (kIsWeb) {
    final info = await deviceInfo.webBrowserInfo;
    return _bestDeviceName([
      info.data['browserName'],
      info.data['platform'],
    ], fallback: _fallbackDeviceName(platform));
  }

  switch (platform) {
    case TargetPlatform.android:
      final info = await deviceInfo.androidInfo;
      return _bestDeviceName([
        info.data['manufacturer'],
        info.data['model'],
      ], fallback: _fallbackDeviceName(platform));
    case TargetPlatform.iOS:
      final info = await deviceInfo.iosInfo;
      return _bestDeviceName([
        info.data['name'],
        info.data['model'],
        info.data['utsname.machine'],
      ], fallback: _fallbackDeviceName(platform));
    case TargetPlatform.macOS:
      final info = await deviceInfo.macOsInfo;
      return _bestDeviceName([
        info.data['computerName'],
        info.data['model'],
      ], fallback: _fallbackDeviceName(platform));
    case TargetPlatform.windows:
      final info = await deviceInfo.windowsInfo;
      return _bestDeviceName([
        info.data['computerName'],
      ], fallback: _fallbackDeviceName(platform));
    case TargetPlatform.linux:
      final info = await deviceInfo.linuxInfo;
      return _bestDeviceName([
        info.data['prettyName'],
        info.data['name'],
      ], fallback: _fallbackDeviceName(platform));
    case TargetPlatform.fuchsia:
      return _fallbackDeviceName(platform);
  }
}

String _bestDeviceName(Iterable<Object?> values, {required String fallback}) {
  final parts = values
      .map((value) => value?.toString().trim() ?? '')
      .where((value) => value.isNotEmpty && value.toLowerCase() != 'unknown')
      .toList();
  if (parts.isEmpty) {
    return fallback;
  }
  return parts.toSet().join(' ');
}

String _platformLabel(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    TargetPlatform.macOS => 'macos',
    TargetPlatform.windows => 'windows',
    TargetPlatform.linux => 'linux',
    TargetPlatform.fuchsia => 'fuchsia',
  };
}

String _fallbackDeviceName(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.android => 'Android device',
    TargetPlatform.iOS => 'iPhone',
    TargetPlatform.macOS => 'macOS device',
    TargetPlatform.windows => 'Windows device',
    TargetPlatform.linux => 'Linux device',
    TargetPlatform.fuchsia => 'Fuchsia device',
  };
}

final appDeviceMetadataProvider = Provider<AppDeviceMetadataService>((ref) {
  return AppDeviceMetadataService(storage: ref.watch(authStorageProvider));
});
