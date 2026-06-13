import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'backend_app_update_policy_source.dart';

/// Server-authoritative update directive for the requesting platform + build.
enum AppUpdateDirective { none, optional, required }

AppUpdateDirective appUpdateDirectiveFromName(String? name) {
  switch (name) {
    case 'required':
      return AppUpdateDirective.required;
    case 'optional':
      return AppUpdateDirective.optional;
    default:
      return AppUpdateDirective.none;
  }
}

/// Update policy for THIS client (platform + build), resolved by the backend.
///
/// The server is authoritative: it computes [updateDirective] from the client's
/// platform/build and returns the store URL + delivery knobs. The per-platform
/// helper methods exist for call-site compatibility and simply return the
/// server-provided value (the response is already scoped to this platform).
@immutable
class UpdatePolicyConfig {
  const UpdatePolicyConfig({
    required this.policyVersion,
    required this.backgroundCheckIntervalMinutes,
    required this.updateDirective,
    required this.storeUrl,
    required this.message,
    required this.latestVersionLabel,
    required this.shorebirdEnabled,
    required this.blockShorebirdWhenStoreUpdate,
    required this.patchRolloutPercent,
  });

  const UpdatePolicyConfig.defaults()
    : this(
        policyVersion: 'v1',
        backgroundCheckIntervalMinutes: 15,
        updateDirective: AppUpdateDirective.none,
        storeUrl: '',
        message: '',
        latestVersionLabel: '',
        // Patches stay on by default (both platforms) so seamless updates keep
        // working offline / before the backend config call resolves.
        shorebirdEnabled: true,
        blockShorebirdWhenStoreUpdate: true,
        patchRolloutPercent: 0,
      );

  final String policyVersion;
  final int backgroundCheckIntervalMinutes;
  final AppUpdateDirective updateDirective;
  final String storeUrl;
  final String message;
  final String latestVersionLabel;
  final bool shorebirdEnabled;
  final bool blockShorebirdWhenStoreUpdate;
  final int patchRolloutPercent;

  bool isShorebirdEnabled(TargetPlatform platform) => shorebirdEnabled;

  bool blocksShorebirdWhenStoreUpdateAvailable(TargetPlatform platform) =>
      blockShorebirdWhenStoreUpdate;

  int patchBetaRolloutPercent(TargetPlatform platform) =>
      patchRolloutPercent.clamp(0, 100);

  UpdatePolicyConfig copyWith({
    String? policyVersion,
    int? backgroundCheckIntervalMinutes,
    AppUpdateDirective? updateDirective,
    String? storeUrl,
    String? message,
    String? latestVersionLabel,
    bool? shorebirdEnabled,
    bool? blockShorebirdWhenStoreUpdate,
    int? patchRolloutPercent,
  }) {
    return UpdatePolicyConfig(
      policyVersion: policyVersion ?? this.policyVersion,
      backgroundCheckIntervalMinutes:
          backgroundCheckIntervalMinutes ?? this.backgroundCheckIntervalMinutes,
      updateDirective: updateDirective ?? this.updateDirective,
      storeUrl: storeUrl ?? this.storeUrl,
      message: message ?? this.message,
      latestVersionLabel: latestVersionLabel ?? this.latestVersionLabel,
      shorebirdEnabled: shorebirdEnabled ?? this.shorebirdEnabled,
      blockShorebirdWhenStoreUpdate:
          blockShorebirdWhenStoreUpdate ?? this.blockShorebirdWhenStoreUpdate,
      patchRolloutPercent: patchRolloutPercent ?? this.patchRolloutPercent,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'policyVersion': policyVersion,
    'backgroundCheckIntervalMinutes': backgroundCheckIntervalMinutes,
    'updateDirective': updateDirective.name,
    'storeUrl': storeUrl,
    'message': message,
    'latestVersionLabel': latestVersionLabel,
    'shorebirdEnabled': shorebirdEnabled,
    'blockShorebirdWhenStoreUpdate': blockShorebirdWhenStoreUpdate,
    'patchRolloutPercent': patchRolloutPercent,
  };

  factory UpdatePolicyConfig.fromJson(Map<String, Object?> json) {
    const defaults = UpdatePolicyConfig.defaults();
    return UpdatePolicyConfig(
      policyVersion:
          (json['policyVersion'] as String?)?.trim().isNotEmpty ?? false
          ? json['policyVersion'] as String
          : defaults.policyVersion,
      backgroundCheckIntervalMinutes:
          (json['backgroundCheckIntervalMinutes'] as num?)?.toInt() ??
          defaults.backgroundCheckIntervalMinutes,
      updateDirective: appUpdateDirectiveFromName(
        json['updateDirective'] as String?,
      ),
      storeUrl: json['storeUrl'] as String? ?? '',
      message: json['message'] as String? ?? '',
      latestVersionLabel: json['latestVersionLabel'] as String? ?? '',
      shorebirdEnabled: json['shorebirdEnabled'] as bool? ?? false,
      blockShorebirdWhenStoreUpdate:
          json['blockShorebirdWhenStoreUpdate'] as bool? ?? true,
      patchRolloutPercent: (json['patchRolloutPercent'] as num?)?.toInt() ?? 0,
    );
  }
}

abstract class AppUpdatePolicySource {
  UpdatePolicyConfig get currentConfig;

  Future<UpdatePolicyConfig> prime();

  Future<UpdatePolicyConfig> refreshInBackground();
}

final appUpdatePolicySourceProvider = Provider<AppUpdatePolicySource>((ref) {
  return BackendAppUpdatePolicySource(
    client: ref.read(appConfigClientProvider),
  );
});
