import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class UpdatePolicyConfig {
  const UpdatePolicyConfig({
    required this.policyVersion,
    required this.backgroundCheckIntervalMinutes,
    required this.androidStoreUpdateRequired,
    required this.androidShorebirdEnabled,
    required this.androidBlockShorebirdWhenStoreUpdateAvailable,
    required this.androidPatchBetaRolloutPercent,
    required this.iosStoreUpdateRequired,
    required this.iosShorebirdEnabled,
    required this.iosBlockShorebirdWhenStoreUpdateAvailable,
    required this.iosPatchBetaRolloutPercent,
  });

  const UpdatePolicyConfig.defaults()
    : this(
        policyVersion: 'v1',
        backgroundCheckIntervalMinutes: 15,
        androidStoreUpdateRequired: true,
        androidShorebirdEnabled: true,
        androidBlockShorebirdWhenStoreUpdateAvailable: true,
        androidPatchBetaRolloutPercent: 0,
        iosStoreUpdateRequired: true,
        iosShorebirdEnabled: false,
        iosBlockShorebirdWhenStoreUpdateAvailable: true,
        iosPatchBetaRolloutPercent: 0,
      );

  final String policyVersion;
  final int backgroundCheckIntervalMinutes;
  final bool androidStoreUpdateRequired;
  final bool androidShorebirdEnabled;
  final bool androidBlockShorebirdWhenStoreUpdateAvailable;
  final int androidPatchBetaRolloutPercent;
  final bool iosStoreUpdateRequired;
  final bool iosShorebirdEnabled;
  final bool iosBlockShorebirdWhenStoreUpdateAvailable;
  final int iosPatchBetaRolloutPercent;

  bool isStoreUpdateRequired(TargetPlatform platform) {
    return switch (platform) {
      TargetPlatform.android => androidStoreUpdateRequired,
      TargetPlatform.iOS => iosStoreUpdateRequired,
      _ => false,
    };
  }

  bool isShorebirdEnabled(TargetPlatform platform) {
    return switch (platform) {
      TargetPlatform.android => androidShorebirdEnabled,
      TargetPlatform.iOS => iosShorebirdEnabled,
      _ => false,
    };
  }

  bool blocksShorebirdWhenStoreUpdateAvailable(TargetPlatform platform) {
    return switch (platform) {
      TargetPlatform.android => androidBlockShorebirdWhenStoreUpdateAvailable,
      TargetPlatform.iOS => iosBlockShorebirdWhenStoreUpdateAvailable,
      _ => false,
    };
  }

  int patchBetaRolloutPercent(TargetPlatform platform) {
    final value = switch (platform) {
      TargetPlatform.android => androidPatchBetaRolloutPercent,
      TargetPlatform.iOS => iosPatchBetaRolloutPercent,
      _ => 0,
    };
    return value.clamp(0, 100);
  }
}

abstract class AppUpdatePolicySource {
  UpdatePolicyConfig get currentConfig;

  Future<UpdatePolicyConfig> prime();

  Future<UpdatePolicyConfig> refreshInBackground();
}

class FirebaseRemoteConfigAppUpdatePolicySource
    implements AppUpdatePolicySource {
  FirebaseRemoteConfigAppUpdatePolicySource({
    FirebaseRemoteConfig? remoteConfig,
  }) : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _remoteConfig;

  UpdatePolicyConfig _currentConfig = const UpdatePolicyConfig.defaults();
  bool _configured = false;

  @override
  UpdatePolicyConfig get currentConfig => _currentConfig;

  @override
  Future<UpdatePolicyConfig> prime() async {
    await _ensureConfigured();
    _currentConfig = _readCurrentConfig();
    return _currentConfig;
  }

  @override
  Future<UpdatePolicyConfig> refreshInBackground() async {
    await _ensureConfigured();
    try {
      await _remoteConfig.fetchAndActivate();
    } on PlatformException {
      return _currentConfig;
    } catch (_) {
      return _currentConfig;
    }
    _currentConfig = _readCurrentConfig();
    return _currentConfig;
  }

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    _configured = true;
    try {
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 2),
          minimumFetchInterval: kDebugMode
              ? const Duration(minutes: 1)
              : const Duration(minutes: 15),
        ),
      );
      await _remoteConfig.setDefaults(<String, Object>{
        'app_update_policy_version':
            const UpdatePolicyConfig.defaults().policyVersion,
        'app_update_check_interval_minutes':
            const UpdatePolicyConfig.defaults().backgroundCheckIntervalMinutes,
        'android_store_update_required':
            const UpdatePolicyConfig.defaults().androidStoreUpdateRequired,
        'android_shorebird_enabled':
            const UpdatePolicyConfig.defaults().androidShorebirdEnabled,
        'android_block_shorebird_when_store_update_available':
            const UpdatePolicyConfig.defaults()
                .androidBlockShorebirdWhenStoreUpdateAvailable,
        'android_patch_beta_rollout_percent':
            const UpdatePolicyConfig.defaults().androidPatchBetaRolloutPercent,
        'ios_store_update_required':
            const UpdatePolicyConfig.defaults().iosStoreUpdateRequired,
        'ios_shorebird_enabled':
            const UpdatePolicyConfig.defaults().iosShorebirdEnabled,
        'ios_block_shorebird_when_store_update_available':
            UpdatePolicyConfig.defaults()
                .iosBlockShorebirdWhenStoreUpdateAvailable,
        'ios_patch_beta_rollout_percent':
            const UpdatePolicyConfig.defaults().iosPatchBetaRolloutPercent,
      });
    } on PlatformException {
      _currentConfig = const UpdatePolicyConfig.defaults();
    } catch (_) {
      _currentConfig = const UpdatePolicyConfig.defaults();
    }
  }

  UpdatePolicyConfig _readCurrentConfig() {
    try {
      return UpdatePolicyConfig(
        policyVersion:
            _remoteConfig.getString('app_update_policy_version').trim().isEmpty
            ? const UpdatePolicyConfig.defaults().policyVersion
            : _remoteConfig.getString('app_update_policy_version').trim(),
        backgroundCheckIntervalMinutes: _clampCheckInterval(
          _remoteConfig.getInt('app_update_check_interval_minutes'),
        ),
        androidStoreUpdateRequired: _remoteConfig.getBool(
          'android_store_update_required',
        ),
        androidShorebirdEnabled: _remoteConfig.getBool(
          'android_shorebird_enabled',
        ),
        androidBlockShorebirdWhenStoreUpdateAvailable: _remoteConfig.getBool(
          'android_block_shorebird_when_store_update_available',
        ),
        androidPatchBetaRolloutPercent: _clampRolloutPercent(
          _remoteConfig.getInt('android_patch_beta_rollout_percent'),
        ),
        iosStoreUpdateRequired: _remoteConfig.getBool(
          'ios_store_update_required',
        ),
        iosShorebirdEnabled: _remoteConfig.getBool('ios_shorebird_enabled'),
        iosBlockShorebirdWhenStoreUpdateAvailable: _remoteConfig.getBool(
          'ios_block_shorebird_when_store_update_available',
        ),
        iosPatchBetaRolloutPercent: _clampRolloutPercent(
          _remoteConfig.getInt('ios_patch_beta_rollout_percent'),
        ),
      );
    } on PlatformException {
      return const UpdatePolicyConfig.defaults();
    } catch (_) {
      return const UpdatePolicyConfig.defaults();
    }
  }

  int _clampCheckInterval(int value) => value.clamp(1, 1440);

  int _clampRolloutPercent(int value) => value.clamp(0, 100);
}

final appUpdatePolicySourceProvider = Provider<AppUpdatePolicySource>((ref) {
  return FirebaseRemoteConfigAppUpdatePolicySource();
});
