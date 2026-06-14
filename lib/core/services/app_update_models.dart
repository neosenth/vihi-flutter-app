import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

import 'app_update_policy.dart';

enum UpdateCheckSource { backgroundPrompt, manualScreen }

enum AppUpdateOperation {
  none,
  refreshing,
  startingRequiredStoreUpdate,
  openingStoreListing,
  completingStoreUpdate,
  downloadingShorebirdPatch,
  relaunchingForShorebirdPatch,
  closingForShorebirdPatch,
}

enum UpdateAvailablePromptAction { updateNow, remindLater, dismissed }

enum RequiredStorePromptAction { updateNow, retry }

enum PatchRestartPromptAction { applyNow, remindLater, dismissed }

enum AppPatchRelaunchMode { automatic, manual }

enum AppResolvedUpdateDecision {
  checking,
  storeMandatory,
  storeOptional,
  storeInProgress,
  storeDownloaded,
  patchAvailable,
  patchRestartReady,
  upToDate,
  unsupportedBuild,
  iosStoreManaged,
  error,
}

enum PlayStoreChannelStatus {
  notChecked,
  unsupported,
  checking,
  upToDate,
  updateAvailable,
  inProgress,
  downloaded,
  fallbackToStore,
  error,
}

enum ShorebirdChannelStatus {
  notChecked,
  checking,
  upToDate,
  outdated,
  restartRequired,
  unavailable,
  error,
}

class PlayStoreUpdateState {
  const PlayStoreUpdateState({
    required this.status,
    this.immediateUpdateAllowed = false,
    this.flexibleUpdateAllowed = false,
    this.updateAvailability,
    this.installStatus,
    this.availableVersionCode,
    this.clientVersionStalenessDays,
    this.updatePriority,
    this.errorMessage,
    this.packageName,
    this.storeUrl,
    this.blocksShorebirdActions = false,
    this.requiresStoreOwnership = false,
  });

  const PlayStoreUpdateState.initial({required TargetPlatform platform})
    : this(
        status: platform == TargetPlatform.android
            ? PlayStoreChannelStatus.notChecked
            : PlayStoreChannelStatus.unsupported,
      );

  final PlayStoreChannelStatus status;
  final bool immediateUpdateAllowed;
  final bool flexibleUpdateAllowed;
  final UpdateAvailability? updateAvailability;
  final InstallStatus? installStatus;
  final int? availableVersionCode;
  final int? clientVersionStalenessDays;
  final int? updatePriority;
  final String? errorMessage;
  final String? packageName;

  /// Store listing URL discovered by the store check (iOS App Store lookup).
  /// Used as a fallback target when the backend policy carries no `storeUrl`.
  final String? storeUrl;
  final bool blocksShorebirdActions;
  final bool requiresStoreOwnership;

  PlayStoreUpdateState copyWith({
    PlayStoreChannelStatus? status,
    bool? immediateUpdateAllowed,
    bool? flexibleUpdateAllowed,
    Object? updateAvailability = _unset,
    Object? installStatus = _unset,
    Object? availableVersionCode = _unset,
    Object? clientVersionStalenessDays = _unset,
    Object? updatePriority = _unset,
    Object? errorMessage = _unset,
    Object? packageName = _unset,
    Object? storeUrl = _unset,
    bool? blocksShorebirdActions,
    bool? requiresStoreOwnership,
  }) {
    return PlayStoreUpdateState(
      status: status ?? this.status,
      immediateUpdateAllowed:
          immediateUpdateAllowed ?? this.immediateUpdateAllowed,
      flexibleUpdateAllowed:
          flexibleUpdateAllowed ?? this.flexibleUpdateAllowed,
      updateAvailability: updateAvailability == _unset
          ? this.updateAvailability
          : updateAvailability as UpdateAvailability?,
      installStatus: installStatus == _unset
          ? this.installStatus
          : installStatus as InstallStatus?,
      availableVersionCode: availableVersionCode == _unset
          ? this.availableVersionCode
          : availableVersionCode as int?,
      clientVersionStalenessDays: clientVersionStalenessDays == _unset
          ? this.clientVersionStalenessDays
          : clientVersionStalenessDays as int?,
      updatePriority: updatePriority == _unset
          ? this.updatePriority
          : updatePriority as int?,
      errorMessage: errorMessage == _unset
          ? this.errorMessage
          : errorMessage as String?,
      packageName: packageName == _unset
          ? this.packageName
          : packageName as String?,
      storeUrl: storeUrl == _unset ? this.storeUrl : storeUrl as String?,
      blocksShorebirdActions:
          blocksShorebirdActions ?? this.blocksShorebirdActions,
      requiresStoreOwnership:
          requiresStoreOwnership ?? this.requiresStoreOwnership,
    );
  }
}

class ShorebirdUpdateState {
  const ShorebirdUpdateState({
    required this.status,
    this.isAvailable = false,
    this.currentPatchNumber,
    this.nextPatchNumber,
    this.errorMessage,
    this.actionsBlockedByPlayStore = false,
  });

  const ShorebirdUpdateState.initial()
    : this(status: ShorebirdChannelStatus.notChecked);

  final ShorebirdChannelStatus status;
  final bool isAvailable;
  final int? currentPatchNumber;
  final int? nextPatchNumber;
  final String? errorMessage;
  final bool actionsBlockedByPlayStore;

  ShorebirdUpdateState copyWith({
    ShorebirdChannelStatus? status,
    bool? isAvailable,
    Object? currentPatchNumber = _unset,
    Object? nextPatchNumber = _unset,
    Object? errorMessage = _unset,
    bool? actionsBlockedByPlayStore,
  }) {
    return ShorebirdUpdateState(
      status: status ?? this.status,
      isAvailable: isAvailable ?? this.isAvailable,
      currentPatchNumber: currentPatchNumber == _unset
          ? this.currentPatchNumber
          : currentPatchNumber as int?,
      nextPatchNumber: nextPatchNumber == _unset
          ? this.nextPatchNumber
          : nextPatchNumber as int?,
      errorMessage: errorMessage == _unset
          ? this.errorMessage
          : errorMessage as String?,
      actionsBlockedByPlayStore:
          actionsBlockedByPlayStore ?? this.actionsBlockedByPlayStore,
    );
  }
}

class AppUpdateState {
  const AppUpdateState({
    required this.platform,
    required this.policy,
    required this.playStore,
    required this.shorebird,
    required this.resolvedDecision,
    required this.patchRelaunchMode,
    this.version = '',
    this.buildNumber = '',
    this.versionLabel = '',
    this.packageName = '',
    this.activeOperation = AppUpdateOperation.none,
    this.latestError,
    this.lastManualCheckAt,
    this.nextManualCheckAllowedAt,
    this.isUpdatePageVisible = false,
  });

  AppUpdateState.initial({required TargetPlatform platform})
    : this(
        platform: platform,
        policy: const UpdatePolicyConfig.defaults(),
        playStore: PlayStoreUpdateState.initial(platform: platform),
        shorebird: const ShorebirdUpdateState.initial(),
        resolvedDecision: platform == TargetPlatform.iOS
            ? AppResolvedUpdateDecision.iosStoreManaged
            : AppResolvedUpdateDecision.checking,
        patchRelaunchMode: platform == TargetPlatform.android
            ? AppPatchRelaunchMode.automatic
            : AppPatchRelaunchMode.manual,
      );

  final TargetPlatform platform;
  final UpdatePolicyConfig policy;
  final PlayStoreUpdateState playStore;
  final ShorebirdUpdateState shorebird;
  final AppResolvedUpdateDecision resolvedDecision;
  final AppPatchRelaunchMode patchRelaunchMode;
  final String version;
  final String buildNumber;
  final String versionLabel;
  final String packageName;
  final AppUpdateOperation activeOperation;
  final String? latestError;
  final DateTime? lastManualCheckAt;
  final DateTime? nextManualCheckAllowedAt;
  final bool isUpdatePageVisible;

  bool get isBusy => activeOperation != AppUpdateOperation.none;

  AppUpdateState copyWith({
    TargetPlatform? platform,
    UpdatePolicyConfig? policy,
    PlayStoreUpdateState? playStore,
    ShorebirdUpdateState? shorebird,
    AppResolvedUpdateDecision? resolvedDecision,
    AppPatchRelaunchMode? patchRelaunchMode,
    String? version,
    String? buildNumber,
    String? versionLabel,
    String? packageName,
    AppUpdateOperation? activeOperation,
    Object? latestError = _unset,
    Object? lastManualCheckAt = _unset,
    Object? nextManualCheckAllowedAt = _unset,
    bool? isUpdatePageVisible,
  }) {
    return AppUpdateState(
      platform: platform ?? this.platform,
      policy: policy ?? this.policy,
      playStore: playStore ?? this.playStore,
      shorebird: shorebird ?? this.shorebird,
      resolvedDecision: resolvedDecision ?? this.resolvedDecision,
      patchRelaunchMode: patchRelaunchMode ?? this.patchRelaunchMode,
      version: version ?? this.version,
      buildNumber: buildNumber ?? this.buildNumber,
      versionLabel: versionLabel ?? this.versionLabel,
      packageName: packageName ?? this.packageName,
      activeOperation: activeOperation ?? this.activeOperation,
      latestError: latestError == _unset
          ? this.latestError
          : latestError as String?,
      lastManualCheckAt: lastManualCheckAt == _unset
          ? this.lastManualCheckAt
          : lastManualCheckAt as DateTime?,
      nextManualCheckAllowedAt: nextManualCheckAllowedAt == _unset
          ? this.nextManualCheckAllowedAt
          : nextManualCheckAllowedAt as DateTime?,
      isUpdatePageVisible: isUpdatePageVisible ?? this.isUpdatePageVisible,
    );
  }
}

const _unset = Object();
