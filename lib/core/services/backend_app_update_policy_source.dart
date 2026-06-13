import 'dart:convert';

import 'package:connectrpc/connect.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart' as userconnect;
import 'package:vihi_api/user/v1/user.pb.dart' as userpb;

import '../network/api_client.dart';
import '../storage/app_update_preferences.dart';
import 'app_update_adapters.dart';
import 'app_update_policy.dart';

/// Result of the backend `app.v1.AppService.GetAppConfig` call, decoupled from
/// the generated proto so the rest of the app depends only on this DTO.
class AppConfigResult {
  const AppConfigResult({
    required this.updateState,
    this.storeUrl = '',
    this.message = '',
    this.latestVersionLabel = '',
    this.checkIntervalMinutes = 15,
    this.shorebirdEnabled = false,
    this.blockShorebirdWhenStoreUpdate = true,
    this.patchRolloutPercent = 0,
    this.policyVersion = 'v1',
  });

  final AppUpdateDirective updateState;
  final String storeUrl;
  final String message;
  final String latestVersionLabel;
  final int checkIntervalMinutes;
  final bool shorebirdEnabled;
  final bool blockShorebirdWhenStoreUpdate;
  final int patchRolloutPercent;
  final String policyVersion;

  UpdatePolicyConfig toPolicyConfig() => UpdatePolicyConfig(
    policyVersion: policyVersion.trim().isEmpty ? 'v1' : policyVersion.trim(),
    backgroundCheckIntervalMinutes: checkIntervalMinutes.clamp(1, 1440),
    updateDirective: updateState,
    storeUrl: storeUrl,
    message: message,
    latestVersionLabel: latestVersionLabel,
    shorebirdEnabled: shorebirdEnabled,
    blockShorebirdWhenStoreUpdate: blockShorebirdWhenStoreUpdate,
    patchRolloutPercent: patchRolloutPercent.clamp(0, 100),
  );
}

/// Transport-agnostic seam for the backend config RPC. A real implementation
/// wraps the generated `AppServiceClient`; [StubAppConfigClient] is used until
/// the proto + gen-dart ship.
abstract class AppConfigClient {
  Future<AppConfigResult> getAppConfig({
    required String platform,
    required String version,
    required int buildNumber,
    required String packageName,
  });
}

/// Placeholder until `app.v1.AppService.GetAppConfig` is published to
/// `package:vihi_api`. Returns "no update" so the app behaves normally.
class StubAppConfigClient implements AppConfigClient {
  const StubAppConfigClient();

  @override
  Future<AppConfigResult> getAppConfig({
    required String platform,
    required String version,
    required int buildNumber,
    required String packageName,
  }) async {
    // No backend yet: behave as "no forced update" but keep seamless Shorebird
    // patches enabled so they keep flowing until the real RPC ships.
    return const AppConfigResult(
      updateState: AppUpdateDirective.none,
      shorebirdEnabled: true,
    );
  }
}

/// Real client: calls the public `user.v1.UserService.GetAppConfig` RPC.
class GrpcAppConfigClient implements AppConfigClient {
  GrpcAppConfigClient(this._transport);

  final Transport _transport;

  @override
  Future<AppConfigResult> getAppConfig({
    required String platform,
    required String version,
    required int buildNumber,
    required String packageName,
  }) async {
    final client = userconnect.UserServiceClient(_transport);
    final resp = await client.getAppConfig(
      userpb.GetAppConfigRequest(
        platform: platform,
        version: version,
        buildNumber: Int64(buildNumber),
        packageName: packageName,
      ),
    );
    return AppConfigResult(
      updateState: _directiveFromProto(resp.updateState),
      storeUrl: resp.storeUrl,
      message: resp.message,
      latestVersionLabel: resp.latestVersionLabel,
      checkIntervalMinutes: resp.checkIntervalMinutes,
      shorebirdEnabled: resp.shorebirdEnabled,
      blockShorebirdWhenStoreUpdate: resp.blockShorebirdWhenStoreUpdate,
      patchRolloutPercent: resp.patchBetaRolloutPercent,
      policyVersion: resp.policyVersion,
    );
  }

  AppUpdateDirective _directiveFromProto(userpb.AppUpdateState state) {
    switch (state) {
      case userpb.AppUpdateState.APP_UPDATE_STATE_REQUIRED:
        return AppUpdateDirective.required;
      case userpb.AppUpdateState.APP_UPDATE_STATE_OPTIONAL:
        return AppUpdateDirective.optional;
      default:
        return AppUpdateDirective.none;
    }
  }
}

final appConfigClientProvider = Provider<AppConfigClient>((ref) {
  return GrpcAppConfigClient(ref.read(transportProvider));
});

/// On-disk cache for the resolved policy + the sticky "required" verdict.
abstract class AppUpdatePolicyCache {
  Future<UpdatePolicyConfig?> readPolicy();
  Future<void> writePolicy(UpdatePolicyConfig config);
  Future<int?> readStickyRequiredBuild();
  Future<void> setStickyRequiredBuild(int build);
  Future<void> clearStickyRequiredBuild();
}

class PreferencesAppUpdatePolicyCache implements AppUpdatePolicyCache {
  const PreferencesAppUpdatePolicyCache();

  @override
  Future<UpdatePolicyConfig?> readPolicy() async {
    final raw = await AppUpdatePreferences.getCachedPolicyJson();
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, Object?>;
      return UpdatePolicyConfig.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writePolicy(UpdatePolicyConfig config) =>
      AppUpdatePreferences.setCachedPolicyJson(jsonEncode(config.toJson()));

  @override
  Future<int?> readStickyRequiredBuild() =>
      AppUpdatePreferences.getStickyRequiredBuild();

  @override
  Future<void> setStickyRequiredBuild(int build) =>
      AppUpdatePreferences.setStickyRequiredBuild(build);

  @override
  Future<void> clearStickyRequiredBuild() =>
      AppUpdatePreferences.clearStickyRequiredBuild();
}

/// Backend-driven, server-authoritative update policy source.
///
/// Sends platform/version/build to the backend, which returns the directive
/// (none/optional/required) + store URL. Caches the last response for offline /
/// cold start, and keeps a REQUIRED verdict "sticky" so a user can't dodge a
/// forced update by going offline. Fails open otherwise.
class BackendAppUpdatePolicySource implements AppUpdatePolicySource {
  BackendAppUpdatePolicySource({
    required AppConfigClient client,
    AppPackageInfoAdapter packageInfo = const PackageInfoPlusAdapter(),
    AppUpdatePolicyCache cache = const PreferencesAppUpdatePolicyCache(),
    TargetPlatform? platform,
  }) : _client = client,
       _packageInfo = packageInfo,
       _cache = cache,
       _platform = platform ?? defaultTargetPlatform;

  final AppConfigClient _client;
  final AppPackageInfoAdapter _packageInfo;
  final AppUpdatePolicyCache _cache;
  final TargetPlatform _platform;

  UpdatePolicyConfig _current = const UpdatePolicyConfig.defaults();

  @override
  UpdatePolicyConfig get currentConfig => _current;

  @override
  Future<UpdatePolicyConfig> prime() async {
    final cached = await _cache.readPolicy();
    if (cached != null) {
      _current = cached;
    }
    await _fetchAndStore();
    return _current;
  }

  @override
  Future<UpdatePolicyConfig> refreshInBackground() async {
    await _fetchAndStore();
    return _current;
  }

  Future<void> _fetchAndStore() async {
    AppPackageInfoData? info;
    try {
      info = await _packageInfo.load();
    } catch (_) {
      info = null;
    }
    final build = int.tryParse(info?.buildNumber.trim() ?? '') ?? 0;

    try {
      if (info == null) {
        throw StateError('package info unavailable');
      }
      final result = await _client.getAppConfig(
        platform: _platformLabel(_platform),
        version: info.version,
        buildNumber: build,
        packageName: info.packageName,
      );
      if (result.updateState == AppUpdateDirective.required && build > 0) {
        await _cache.setStickyRequiredBuild(build);
      }
      _current = await _applySticky(result.toPolicyConfig(), build);
      await _cache.writePolicy(_current);
    } catch (_) {
      // Offline / transient: keep the cached config but still honor a sticky
      // required verdict so enforcement survives going offline.
      _current = await _applySticky(_current, build);
    }
  }

  Future<UpdatePolicyConfig> _applySticky(
    UpdatePolicyConfig config,
    int build,
  ) async {
    final stickyBuild = await _cache.readStickyRequiredBuild();
    if (stickyBuild == null) return config;
    if (build > stickyBuild) {
      // User upgraded past the gated build — clear the sticky verdict.
      await _cache.clearStickyRequiredBuild();
      return config;
    }
    if (config.updateDirective == AppUpdateDirective.required) {
      return config;
    }
    return config.copyWith(updateDirective: AppUpdateDirective.required);
  }

  String _platformLabel(TargetPlatform platform) => switch (platform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    _ => platform.name,
  };
}
