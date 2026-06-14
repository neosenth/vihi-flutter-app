import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

import '../storage/app_update_preferences.dart';
import 'app_update_adapters.dart';
import 'app_update_models.dart';
import 'app_update_policy.dart';
import 'app_update_service.dart';
import 'telemetry_service.dart';

const Duration _manualRefreshCooldown = Duration(seconds: 15);

final appUpdateClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

final appUpdatePlatformProvider = Provider<TargetPlatform>((ref) {
  return defaultTargetPlatform;
});

final appUpdateSupportsDirectPlayStoreChecksProvider = Provider<bool>((ref) {
  final platform = ref.read(appUpdatePlatformProvider);
  if (platform != TargetPlatform.android) {
    return false;
  }
  return !kDebugMode ||
      const bool.fromEnvironment('ENFORCE_RELEASE_CHECKS', defaultValue: false);
});

final appUpdateSuppressAutomaticPromptsProvider = Provider<bool>((ref) {
  return false;
});

final appPackageInfoAdapterProvider = Provider<AppPackageInfoAdapter>((ref) {
  return const PackageInfoPlusAdapter();
});

final storeUpdateAdapterProvider = Provider<StoreUpdateAdapter>((ref) {
  final platform = ref.read(appUpdatePlatformProvider);
  return switch (platform) {
    TargetPlatform.android => const AndroidPlayStoreUpdateAdapter(),
    TargetPlatform.iOS => IosAppStoreUpdateAdapter(),
    _ => IosAppStoreUpdateAdapter(),
  };
});

final shorebirdUpdateAdapterProvider = Provider<ShorebirdUpdateAdapter>((ref) {
  return ShorebirdCodePushAdapter();
});

final appUpdatePromptStoreProvider = Provider<AppUpdatePromptStore>((ref) {
  return const PreferencesAppUpdatePromptStore();
});

final appUpdatePromptPresenterProvider = Provider<AppUpdatePromptPresenter>((
  ref,
) {
  return const ModalBottomSheetAppUpdatePromptPresenter();
});

final externalStoreLauncherProvider = Provider<ExternalStoreLauncher>((ref) {
  return const UrlLauncherExternalStoreLauncher();
});

final appRestartAdapterProvider = Provider<AppRestartAdapter>((ref) {
  final platform = ref.read(appUpdatePlatformProvider);
  return PlatformAwareAppRestartAdapter(platform: platform);
});

final appUpdateCoordinatorProvider =
    NotifierProvider<AppUpdateCoordinator, AppUpdateState>(
      AppUpdateCoordinator.new,
    );

class AppUpdateCoordinator extends Notifier<AppUpdateState> {
  StreamSubscription<InstallStatus>? _installStatusSubscription;
  Future<void>? _initializationFuture;
  Future<void>? _refreshInFlight;
  bool _disposed = false;

  late DateTime Function() _clock;
  late TargetPlatform _platform;
  late bool _supportsDirectPlayStoreChecks;
  late bool _suppressAutomaticPrompts;
  late AppPackageInfoAdapter _packageInfoAdapter;
  late StoreUpdateAdapter _storeUpdateAdapter;
  late ShorebirdUpdateAdapter _shorebirdUpdateAdapter;
  late AppUpdatePolicySource _policySource;
  late AppUpdatePromptStore _promptStore;
  late AppUpdatePromptPresenter _promptPresenter;
  late ExternalStoreLauncher _externalStoreLauncher;
  late AppRestartAdapter _restartAdapter;

  @override
  AppUpdateState build() {
    _clock = ref.read(appUpdateClockProvider);
    _platform = ref.read(appUpdatePlatformProvider);
    _supportsDirectPlayStoreChecks = ref.read(
      appUpdateSupportsDirectPlayStoreChecksProvider,
    );
    _suppressAutomaticPrompts = ref.read(
      appUpdateSuppressAutomaticPromptsProvider,
    );
    _packageInfoAdapter = ref.read(appPackageInfoAdapterProvider);
    _storeUpdateAdapter = ref.read(storeUpdateAdapterProvider);
    _shorebirdUpdateAdapter = ref.read(shorebirdUpdateAdapterProvider);
    _policySource = ref.read(appUpdatePolicySourceProvider);
    _promptStore = ref.read(appUpdatePromptStoreProvider);
    _promptPresenter = ref.read(appUpdatePromptPresenterProvider);
    _externalStoreLauncher = ref.read(externalStoreLauncherProvider);
    _restartAdapter = ref.read(appRestartAdapterProvider);

    _installStatusSubscription?.cancel();
    if (_platform == TargetPlatform.android) {
      _installStatusSubscription = _storeUpdateAdapter.installStatusStream
          .listen(
            _handleInstallStatus,
            onError: (Object error, StackTrace stackTrace) {
              unawaited(
                TelemetryService.instance.recordNonFatal(
                  error,
                  stackTrace,
                  reason: 'app_update_install_status_listener_failed',
                ),
              );
            },
          );
    }

    ref.onDispose(() {
      _disposed = true;
      _installStatusSubscription?.cancel();
    });

    unawaited(_ensureInitialized());

    return AppUpdateState.initial(
      platform: _platform,
    ).copyWith(patchRelaunchMode: _restartAdapter.patchRelaunchMode);
  }

  void setUpdatePageVisible(bool visible) {
    state = state.copyWith(isUpdatePageVisible: visible);
  }

  /// Force a backend-mandated update. Entry point for the phase-2 per-request
  /// interceptor: when any RPC returns an "upgrade required" signal, flip the
  /// policy to REQUIRED so the blocking dialog shows on the next prompt.
  void setBackendMandatoryUpdate({String? storeUrl, String? message}) {
    final policy = state.policy.copyWith(
      updateDirective: AppUpdateDirective.required,
      storeUrl: (storeUrl?.trim().isNotEmpty ?? false)
          ? storeUrl!.trim()
          : null,
      message: (message?.trim().isNotEmpty ?? false) ? message!.trim() : null,
    );
    state = state.copyWith(
      policy: policy,
      resolvedDecision: _resolveDecision(
        platform: _platform,
        policy: policy,
        playStore: state.playStore,
        shorebird: state.shorebird,
      ),
    );
  }

  Future<void> refresh({
    required UpdateCheckSource source,
    BuildContext? promptContext,
  }) async {
    await _ensureInitialized();

    if (source == UpdateCheckSource.manualScreen &&
        !_canRunManualRefresh(now: _clock())) {
      return;
    }

    final existing = _refreshInFlight;
    if (existing != null) {
      return existing;
    }

    // ignore: use_build_context_synchronously
    final future = _runRefresh(source: source, promptContext: promptContext);
    _refreshInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    }
  }

  Future<void> startRequiredStoreUpdate() async {
    await _ensureInitialized();

    if (state.resolvedDecision == AppResolvedUpdateDecision.storeDownloaded) {
      return completeStoreUpdate();
    }

    final packageName = _resolvedPackageName();
    if (_platform != TargetPlatform.android ||
        !_supportsDirectPlayStoreChecks ||
        state.playStore.status == PlayStoreChannelStatus.fallbackToStore ||
        state.playStore.requiresStoreOwnership ||
        !state.playStore.immediateUpdateAllowed) {
      await _openStoreListing(packageName: packageName);
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.startingRequiredStoreUpdate,
      latestError: null,
    );

    try {
      final result = await _storeUpdateAdapter.startImmediateUpdate();
      await _logAction(
        'start_required_store_update',
        extra: <String, Object?>{'result': result.name},
      );
      if (result == AppUpdateResult.success) {
        state = state.copyWith(activeOperation: AppUpdateOperation.none);
        return;
      }
    } on PlatformException catch (error, stackTrace) {
      await _recordPlayStoreError(
        error,
        stackTrace,
        reason: 'start_required_store_update_failed',
      );
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: 'start_required_store_update_failed',
      );
    }

    state = state.copyWith(activeOperation: AppUpdateOperation.none);
    await _openStoreListing(packageName: packageName);
  }

  Future<void> completeStoreUpdate() async {
    await _ensureInitialized();
    state = state.copyWith(
      activeOperation: AppUpdateOperation.completingStoreUpdate,
      latestError: null,
    );
    try {
      await _storeUpdateAdapter.completeFlexibleUpdate();
      await _logAction('complete_store_update');
      state = state.copyWith(
        activeOperation: AppUpdateOperation.none,
        playStore: state.playStore.copyWith(
          status: PlayStoreChannelStatus.inProgress,
          blocksShorebirdActions: true,
        ),
        resolvedDecision: AppResolvedUpdateDecision.storeInProgress,
      );
    } on PlatformException catch (error, stackTrace) {
      await _recordPlayStoreError(
        error,
        stackTrace,
        reason: 'complete_store_update_failed',
      );
      _setLatestError(error.message);
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: 'complete_store_update_failed',
      );
      _setLatestError(error.toString());
    } finally {
      state = state.copyWith(activeOperation: AppUpdateOperation.none);
    }
  }

  Future<void> openStoreListing() async {
    await _ensureInitialized();
    await _openStoreListing(packageName: _resolvedPackageName());
  }

  Future<void> downloadShorebirdPatch() async {
    await _ensureInitialized();
    if (state.shorebird.actionsBlockedByPlayStore) {
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.downloadingShorebirdPatch,
      latestError: null,
    );

    try {
      final track = await _resolveShorebirdTrack(state.policy);
      await _shorebirdUpdateAdapter.downloadUpdate(track: track);
      final refreshedShorebird = await _fetchShorebirdState(
        policy: state.policy,
        playStore: state.playStore,
      );
      final decision = _resolveDecision(
        platform: _platform,
        policy: state.policy,
        playStore: state.playStore,
        shorebird: refreshedShorebird,
      );
      state = state.copyWith(
        activeOperation: AppUpdateOperation.none,
        shorebird: refreshedShorebird,
        resolvedDecision: decision,
      );
      await _logAction(
        'download_shorebird_patch',
        extra: <String, Object?>{'track': track.name},
      );
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: 'download_shorebird_patch_failed',
      );
      _setLatestError(error.toString());
      state = state.copyWith(activeOperation: AppUpdateOperation.none);
    }
  }

  Future<void> applyDownloadedPatchUpdate() async {
    await _ensureInitialized();
    if (state.shorebird.actionsBlockedByPlayStore) {
      return;
    }

    if (state.patchRelaunchMode == AppPatchRelaunchMode.manual) {
      state = state.copyWith(
        activeOperation: AppUpdateOperation.closingForShorebirdPatch,
      );
      await _logAction('close_for_downloaded_patch');
      await _restartAdapter.closeAppForDownloadedShorebirdPatch();
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.relaunchingForShorebirdPatch,
    );
    final didRestart = await _restartAdapter
        .restartForDownloadedShorebirdPatch();
    if (didRestart) {
      await _logAction('restart_for_downloaded_patch');
      return;
    }

    await _logAction('restart_for_downloaded_patch_fallback_to_manual');
    state = state.copyWith(
      activeOperation: AppUpdateOperation.none,
      patchRelaunchMode: AppPatchRelaunchMode.manual,
      resolvedDecision: AppResolvedUpdateDecision.patchRestartReady,
      latestError: null,
    );
  }

  Future<void> restartForDownloadedUpdate() {
    return applyDownloadedPatchUpdate();
  }

  Future<void> _runRefresh({
    required UpdateCheckSource source,
    BuildContext? promptContext,
  }) async {
    final now = _clock();
    if (source == UpdateCheckSource.manualScreen) {
      state = state.copyWith(
        lastManualCheckAt: now,
        nextManualCheckAllowedAt: now.add(_manualRefreshCooldown),
      );
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.refreshing,
      latestError: null,
      resolvedDecision: AppResolvedUpdateDecision.checking,
      patchRelaunchMode: _restartAdapter.patchRelaunchMode,
      playStore: state.playStore.copyWith(
        status: PlayStoreChannelStatus.checking,
      ),
      shorebird: state.shorebird.copyWith(
        status: ShorebirdChannelStatus.checking,
      ),
    );

    final policy = await _refreshPolicyConfig();
    final playStore = await _fetchStoreState(policy: policy);
    final shorebird = await _fetchShorebirdState(
      policy: policy,
      playStore: playStore,
    );
    final decision = _resolveDecision(
      platform: _platform,
      policy: policy,
      playStore: playStore,
      shorebird: shorebird,
    );

    if (kDebugMode) {
      debugPrint(
        '[AppUpdate] check via $source → directive=${policy.updateDirective.name} '
        'store=${playStore.status.name} '
        '(availableVersionCode=${playStore.availableVersionCode}, '
        'storeUrl=${(playStore.storeUrl ?? '').isNotEmpty}, '
        'directChecks=$_supportsDirectPlayStoreChecks) '
        'shorebird=${shorebird.status.name} → decision=${decision.name}',
      );
    }

    state = state.copyWith(
      policy: policy,
      playStore: playStore,
      shorebird: shorebird,
      resolvedDecision: decision,
      activeOperation: AppUpdateOperation.none,
    );

    // Seamless patches: silently download an available Shorebird patch so it
    // applies on the next cold start (no "restart now" nag). This keys off the
    // Shorebird check itself — not the resolved store decision and not backend
    // reachability — so patches keep flowing even when GetAppConfig is down or a
    // soft store nudge is showing. The only thing that holds a patch back is a
    // full store update taking precedence (actionsBlockedByPlayStore).
    if (!_suppressAutomaticPrompts &&
        shorebird.status == ShorebirdChannelStatus.outdated &&
        !shorebird.actionsBlockedByPlayStore &&
        state.activeOperation == AppUpdateOperation.none) {
      unawaited(downloadShorebirdPatch());
    }

    await _logDecision();
    // ignore: use_build_context_synchronously
    await _maybeShowAutomaticPrompt(
      source: source,
      // ignore: use_build_context_synchronously
      promptContext: promptContext,
      decision: decision,
    );
  }

  Future<void> _maybeShowAutomaticPrompt({
    required UpdateCheckSource source,
    required BuildContext? promptContext,
    required AppResolvedUpdateDecision decision,
  }) async {
    if (source != UpdateCheckSource.backgroundPrompt ||
        _suppressAutomaticPrompts ||
        state.isUpdatePageVisible) {
      if (kDebugMode) {
        debugPrint(
          '[AppUpdate] prompt skipped: source=$source '
          'suppressed=$_suppressAutomaticPrompts '
          'updatePageVisible=${state.isUpdatePageVisible}',
        );
      }
      return;
    }

    final context = AppUpdateService.resolveContext(promptContext);
    if (context == null) {
      if (kDebugMode) {
        debugPrint('[AppUpdate] prompt skipped: no navigator context available');
      }
      return;
    }

    switch (decision) {
      case AppResolvedUpdateDecision.storeMandatory:
      case AppResolvedUpdateDecision.storeInProgress:
      case AppResolvedUpdateDecision.storeDownloaded:
        final action = await _promptPresenter.showRequiredStorePrompt(
          context,
          installReady: decision == AppResolvedUpdateDecision.storeDownloaded,
        );
        await _logAction(
          'required_store_prompt',
          extra: <String, Object?>{'action': action.name},
        );
        if (action == RequiredStorePromptAction.updateNow) {
          if (decision == AppResolvedUpdateDecision.storeDownloaded) {
            await completeStoreUpdate();
          } else {
            await startRequiredStoreUpdate();
          }
        }
        return;
      case AppResolvedUpdateDecision.storeOptional:
        final canPrompt = await _promptStore.canShowPromptAgain(
          AppUpdatePreferences.keyOptionalUpdateDismissedAt,
        );
        if (!canPrompt) {
          if (kDebugMode) {
            debugPrint(
              '[AppUpdate] optional store prompt suppressed by dismissal '
              'cooldown (last dismissed < 5 min ago)',
            );
          }
          return;
        }
        // ignore: use_build_context_synchronously
        final action = await _promptPresenter.showOptionalUpdatePrompt(context);
        await _logAction(
          'optional_update_prompt',
          extra: <String, Object?>{'action': action.name},
        );
        if (action == UpdateAvailablePromptAction.updateNow) {
          await _openStoreListing(packageName: _resolvedPackageName());
        } else {
          await _promptStore.setDismissedNow(
            AppUpdatePreferences.keyOptionalUpdateDismissedAt,
          );
        }
        return;
      case AppResolvedUpdateDecision.patchRestartReady:
        // Seamless patches: the downloaded patch applies on the next cold start,
        // so we no longer nag with a "restart now" sheet. A manual "Apply now"
        // remains available on the App Update settings screen.
        return;
      default:
        // upToDate / unsupportedBuild / iosStoreManaged / checking / error — no
        // automatic prompt. unsupportedBuild on Android means Play couldn't run a
        // direct in-app-update check (debug build or sideloaded/non-Play install),
        // so the store availability is unknown — not "no update".
        if (kDebugMode) {
          debugPrint(
            '[AppUpdate] no automatic prompt for decision=${decision.name}',
          );
        }
        return;
    }
  }

  Future<void> _ensureInitialized() {
    return _initializationFuture ??= _prime();
  }

  Future<void> _prime() async {
    final policy = await _primePolicyConfig();
    final packageInfo = await _safeLoadPackageInfo();
    if (_disposed) {
      return;
    }

    state = state.copyWith(
      policy: policy,
      version: packageInfo?.version ?? state.version,
      buildNumber: packageInfo?.buildNumber ?? state.buildNumber,
      packageName: packageInfo?.packageName ?? state.packageName,
      versionLabel: _buildVersionLabel(
        version: packageInfo?.version ?? state.version,
        buildNumber: packageInfo?.buildNumber ?? state.buildNumber,
      ),
      patchRelaunchMode: _restartAdapter.patchRelaunchMode,
      resolvedDecision: _platform == TargetPlatform.iOS
          ? AppResolvedUpdateDecision.iosStoreManaged
          : state.resolvedDecision,
    );
  }

  Future<UpdatePolicyConfig> _primePolicyConfig() async {
    try {
      return await _policySource.prime();
    } catch (_) {
      return _policySource.currentConfig;
    }
  }

  Future<UpdatePolicyConfig> _refreshPolicyConfig() async {
    try {
      return await _policySource.refreshInBackground();
    } catch (_) {
      return _policySource.currentConfig;
    }
  }

  Future<AppPackageInfoData?> _safeLoadPackageInfo() async {
    try {
      return await _packageInfoAdapter.load();
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: 'load_app_package_info_failed',
      );
      return null;
    }
  }

  Future<PlayStoreUpdateState> _fetchStoreState({
    required UpdatePolicyConfig policy,
  }) async {
    if (_platform == TargetPlatform.iOS) {
      return _fetchIosStoreState(policy: policy);
    }
    if (_platform != TargetPlatform.android) {
      return const PlayStoreUpdateState(
        status: PlayStoreChannelStatus.unsupported,
      );
    }

    final packageName = _resolvedPackageName();
    if (!_supportsDirectPlayStoreChecks) {
      return PlayStoreUpdateState(
        status: PlayStoreChannelStatus.fallbackToStore,
        packageName: packageName,
        blocksShorebirdActions: true,
        requiresStoreOwnership: true,
      );
    }

    try {
      final result = await _storeUpdateAdapter.checkForUpdate();
      final status = _mapStoreStatus(result);
      return PlayStoreUpdateState(
        status: status,
        immediateUpdateAllowed: result.immediateUpdateAllowed,
        flexibleUpdateAllowed: result.flexibleUpdateAllowed,
        updateAvailability: result.updateAvailability,
        installStatus: result.installStatus,
        availableVersionCode: result.availableVersionCode,
        clientVersionStalenessDays: result.clientVersionStalenessDays,
        updatePriority: result.updatePriority,
        packageName: result.packageName.isNotEmpty
            ? result.packageName
            : packageName,
        blocksShorebirdActions: _storeBlocksShorebird(status, policy: policy),
      );
    } on PlatformException catch (error, stackTrace) {
      await _recordPlayStoreError(
        error,
        stackTrace,
        reason: 'check_play_store_update_failed',
      );
      if (_isPlayStoreOwnershipError(error)) {
        return PlayStoreUpdateState(
          status: PlayStoreChannelStatus.fallbackToStore,
          packageName: packageName,
          blocksShorebirdActions: true,
          requiresStoreOwnership: true,
          errorMessage: error.message,
        );
      }
      return PlayStoreUpdateState(
        status: PlayStoreChannelStatus.error,
        packageName: packageName,
        errorMessage: error.message ?? error.code,
      );
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: 'check_play_store_update_failed',
      );
      return PlayStoreUpdateState(
        status: PlayStoreChannelStatus.error,
        packageName: packageName,
        errorMessage: error.toString(),
      );
    }
  }

  /// iOS App Store check via the iTunes lookup adapter. Independent of our
  /// backend, so it surfaces a store-detected update even when `GetAppConfig`
  /// is unreachable. Fails open (no nag) if the lookup itself fails.
  Future<PlayStoreUpdateState> _fetchIosStoreState({
    required UpdatePolicyConfig policy,
  }) async {
    final packageName = _resolvedPackageName();
    try {
      final result = await _storeUpdateAdapter.checkForUpdate();
      final available =
          result.updateAvailability == UpdateAvailability.updateAvailable;
      final status = available
          ? PlayStoreChannelStatus.updateAvailable
          : PlayStoreChannelStatus.upToDate;
      return PlayStoreUpdateState(
        status: status,
        updateAvailability: result.updateAvailability,
        packageName: result.packageName.isNotEmpty
            ? result.packageName
            : packageName,
        storeUrl: result.storeUrl.isNotEmpty ? result.storeUrl : null,
        blocksShorebirdActions: _storeBlocksShorebird(status, policy: policy),
      );
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: 'check_app_store_update_failed',
      );
      // Fail open: a failed lookup must not strand the user or block patches.
      return PlayStoreUpdateState(
        status: PlayStoreChannelStatus.upToDate,
        packageName: packageName,
      );
    }
  }

  Future<ShorebirdUpdateState> _fetchShorebirdState({
    required UpdatePolicyConfig policy,
    required PlayStoreUpdateState playStore,
  }) async {
    final actionsBlockedByPlayStore = _shouldBlockShorebirdActions(
      playStore: playStore,
      policy: policy,
    );

    int? currentPatchNumber;
    int? nextPatchNumber;
    try {
      currentPatchNumber = await _shorebirdUpdateAdapter
          .readCurrentPatchNumber();
      nextPatchNumber = await _shorebirdUpdateAdapter.readNextPatchNumber();
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: 'read_shorebird_patch_state_failed',
      );
    }

    if (!_shorebirdUpdateAdapter.isAvailable) {
      return ShorebirdUpdateState(
        status: ShorebirdChannelStatus.unavailable,
        currentPatchNumber: currentPatchNumber,
        nextPatchNumber: nextPatchNumber,
        actionsBlockedByPlayStore: actionsBlockedByPlayStore,
      );
    }

    if (nextPatchNumber != null && nextPatchNumber != currentPatchNumber) {
      return ShorebirdUpdateState(
        status: ShorebirdChannelStatus.restartRequired,
        isAvailable: true,
        currentPatchNumber: currentPatchNumber,
        nextPatchNumber: nextPatchNumber,
        actionsBlockedByPlayStore: actionsBlockedByPlayStore,
      );
    }

    if (!policy.isShorebirdEnabled(_platform) || actionsBlockedByPlayStore) {
      return ShorebirdUpdateState(
        status: ShorebirdChannelStatus.upToDate,
        isAvailable: true,
        currentPatchNumber: currentPatchNumber,
        nextPatchNumber: nextPatchNumber,
        actionsBlockedByPlayStore: actionsBlockedByPlayStore,
      );
    }

    try {
      final track = await _resolveShorebirdTrack(policy);
      final updateStatus = await _shorebirdUpdateAdapter.checkForUpdate(
        track: track,
      );
      final mapped = switch (updateStatus) {
        UpdateStatus.outdated => ShorebirdChannelStatus.outdated,
        UpdateStatus.restartRequired => ShorebirdChannelStatus.restartRequired,
        UpdateStatus.unavailable => ShorebirdChannelStatus.unavailable,
        UpdateStatus.upToDate => ShorebirdChannelStatus.upToDate,
      };
      return ShorebirdUpdateState(
        status: mapped,
        isAvailable: updateStatus != UpdateStatus.unavailable,
        currentPatchNumber: currentPatchNumber,
        nextPatchNumber: nextPatchNumber,
        actionsBlockedByPlayStore: false,
      );
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: 'check_shorebird_update_failed',
      );
      return ShorebirdUpdateState(
        status: ShorebirdChannelStatus.error,
        currentPatchNumber: currentPatchNumber,
        nextPatchNumber: nextPatchNumber,
        errorMessage: error.toString(),
        actionsBlockedByPlayStore: actionsBlockedByPlayStore,
      );
    }
  }

  AppResolvedUpdateDecision _resolveDecision({
    required TargetPlatform platform,
    required UpdatePolicyConfig policy,
    required PlayStoreUpdateState playStore,
    required ShorebirdUpdateState shorebird,
  }) {
    // The backend is authoritative for the must-update decision (cross-platform,
    // unbypassable). A REQUIRED directive blocks regardless of store/patch state.
    if (policy.updateDirective == AppUpdateDirective.required) {
      return AppResolvedUpdateDecision.storeMandatory;
    }
    // Android in-app-update delivery states still surface so an in-flight update
    // can be completed.
    if (playStore.status == PlayStoreChannelStatus.fallbackToStore ||
        playStore.requiresStoreOwnership) {
      return AppResolvedUpdateDecision.unsupportedBuild;
    }
    if (playStore.status == PlayStoreChannelStatus.downloaded) {
      return AppResolvedUpdateDecision.storeDownloaded;
    }
    if (playStore.status == PlayStoreChannelStatus.inProgress) {
      return AppResolvedUpdateDecision.storeInProgress;
    }
    // OPTIONAL directive: soft, dismissible nudge (works on iOS + Android).
    if (policy.updateDirective == AppUpdateDirective.optional) {
      return AppResolvedUpdateDecision.storeOptional;
    }
    if (playStore.status == PlayStoreChannelStatus.error) {
      return AppResolvedUpdateDecision.error;
    }
    if (shorebird.status == ShorebirdChannelStatus.restartRequired &&
        !shorebird.actionsBlockedByPlayStore) {
      return AppResolvedUpdateDecision.patchRestartReady;
    }
    if (shorebird.status == ShorebirdChannelStatus.outdated &&
        !shorebird.actionsBlockedByPlayStore) {
      return AppResolvedUpdateDecision.patchAvailable;
    }
    if (shorebird.status == ShorebirdChannelStatus.error) {
      return AppResolvedUpdateDecision.error;
    }
    // Native store fallback: the backend gave no actionable directive (e.g. it
    // is unreachable and the cached directive is NONE), but the store itself
    // reports a newer build. Surface it so users aren't stranded on a stale
    // version — works on Android (Play) and iOS (App Store lookup) alike.
    if (playStore.status == PlayStoreChannelStatus.updateAvailable) {
      return _nativeStoreFallbackDecision(playStore);
    }
    if (platform == TargetPlatform.iOS) {
      return AppResolvedUpdateDecision.iosStoreManaged;
    }
    return AppResolvedUpdateDecision.upToDate;
  }

  /// Maps a store-detected (not backend-driven) available update to a decision.
  /// A long-stale client or a high Play Console priority escalates to a blocking
  /// update; otherwise it's a soft, dismissible nudge. The iOS lookup carries
  /// neither signal, so it always nudges.
  AppResolvedUpdateDecision _nativeStoreFallbackDecision(
    PlayStoreUpdateState playStore,
  ) {
    final priority = playStore.updatePriority ?? 0;
    final stalenessDays = playStore.clientVersionStalenessDays ?? 0;
    if (priority >= 4 || stalenessDays >= 60) {
      return AppResolvedUpdateDecision.storeMandatory;
    }
    return AppResolvedUpdateDecision.storeOptional;
  }

  Future<UpdateTrack> _resolveShorebirdTrack(UpdatePolicyConfig policy) async {
    final rolloutPercent = policy.patchBetaRolloutPercent(_platform);
    if (rolloutPercent <= 0) {
      return UpdateTrack.stable;
    }
    final bucket = await AppUpdatePreferences.getOrCreatePatchRolloutBucket();
    return bucket <= rolloutPercent ? UpdateTrack.beta : UpdateTrack.stable;
  }

  Future<void> _openStoreListing({required String packageName}) async {
    // Prefer the backend-provided URL; fall back to the one the store check
    // discovered (the iOS App Store lookup) so iOS works even when the backend
    // never supplied a store_url.
    final policyStoreUrl = state.policy.storeUrl.trim();
    final discoveredStoreUrl = (state.playStore.storeUrl ?? '').trim();
    final storeUrl = policyStoreUrl.isNotEmpty
        ? policyStoreUrl
        : discoveredStoreUrl;
    if (packageName.trim().isEmpty && storeUrl.isEmpty) {
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.openingStoreListing,
      latestError: null,
    );
    final opened = await _externalStoreLauncher.openStore(
      platform: _platform,
      packageName: packageName,
      storeUrl: storeUrl.isEmpty ? null : storeUrl,
    );
    await _logAction(
      'open_store_listing',
      extra: <String, Object?>{'opened': opened},
    );
    state = state.copyWith(activeOperation: AppUpdateOperation.none);
  }

  Future<void> _recordPlayStoreError(
    PlatformException error,
    StackTrace stackTrace, {
    required String reason,
  }) {
    return TelemetryService.instance.recordNonFatal(
      error,
      stackTrace,
      reason: reason,
    );
  }

  Future<void> _logDecision() {
    return TelemetryService.instance.logEvent(
      'app_update_decision',
      parameters: <String, Object?>{
        'platform': _platform.name,
        'policy_version': state.policy.policyVersion,
        'decision': state.resolvedDecision.name,
        'build_number': state.buildNumber,
        'current_patch': state.shorebird.currentPatchNumber,
        'next_patch': state.shorebird.nextPatchNumber,
        'play_store_status': state.playStore.status.name,
        'shorebird_status': state.shorebird.status.name,
      },
    );
  }

  Future<void> _logAction(
    String action, {
    Map<String, Object?> extra = const <String, Object?>{},
  }) {
    return TelemetryService.instance.logEvent(
      'app_update_action',
      parameters: <String, Object?>{
        'action': action,
        'platform': _platform.name,
        'decision': state.resolvedDecision.name,
        'policy_version': state.policy.policyVersion,
        ...extra,
      },
    );
  }

  void _handleInstallStatus(InstallStatus installStatus) {
    if (_disposed || _platform != TargetPlatform.android) {
      return;
    }

    late final PlayStoreUpdateState nextPlayStore;
    switch (installStatus) {
      case InstallStatus.downloaded:
        nextPlayStore = state.playStore.copyWith(
          status: PlayStoreChannelStatus.downloaded,
          installStatus: installStatus,
          blocksShorebirdActions: true,
        );
        break;
      case InstallStatus.pending:
      case InstallStatus.downloading:
      case InstallStatus.installing:
        nextPlayStore = state.playStore.copyWith(
          status: PlayStoreChannelStatus.inProgress,
          installStatus: installStatus,
          blocksShorebirdActions: true,
        );
        break;
      case InstallStatus.installed:
        nextPlayStore = state.playStore.copyWith(
          status: PlayStoreChannelStatus.upToDate,
          installStatus: installStatus,
          blocksShorebirdActions: false,
        );
        break;
      case InstallStatus.failed:
      case InstallStatus.canceled:
        nextPlayStore = state.playStore.copyWith(
          status: PlayStoreChannelStatus.error,
          installStatus: installStatus,
          blocksShorebirdActions: false,
        );
        break;
      case InstallStatus.unknown:
        nextPlayStore = state.playStore.copyWith(installStatus: installStatus);
        break;
    }

    state = state.copyWith(
      playStore: nextPlayStore,
      resolvedDecision: _resolveDecision(
        platform: _platform,
        policy: state.policy,
        playStore: nextPlayStore,
        shorebird: state.shorebird,
      ),
    );
  }

  bool _canRunManualRefresh({required DateTime now}) {
    final nextAllowedAt = state.nextManualCheckAllowedAt;
    if (nextAllowedAt == null) {
      return true;
    }
    return !nextAllowedAt.isAfter(now);
  }

  bool _storeBlocksShorebird(
    PlayStoreChannelStatus status, {
    required UpdatePolicyConfig policy,
  }) {
    if (!policy.blocksShorebirdWhenStoreUpdateAvailable(_platform)) {
      return false;
    }
    return status == PlayStoreChannelStatus.updateAvailable ||
        status == PlayStoreChannelStatus.inProgress ||
        status == PlayStoreChannelStatus.downloaded ||
        status == PlayStoreChannelStatus.fallbackToStore;
  }

  bool _shouldBlockShorebirdActions({
    required PlayStoreUpdateState playStore,
    required UpdatePolicyConfig policy,
  }) {
    if (playStore.status == PlayStoreChannelStatus.error) {
      return true;
    }
    return _storeBlocksShorebird(playStore.status, policy: policy);
  }

  String _buildVersionLabel({
    required String version,
    required String buildNumber,
  }) {
    if (version.isEmpty) {
      return '';
    }
    if (buildNumber.isEmpty) {
      return 'v$version';
    }
    return 'v$version+$buildNumber';
  }

  String _resolvedPackageName() {
    if (state.packageName.trim().isNotEmpty) {
      return state.packageName.trim();
    }
    final playStorePackageName = state.playStore.packageName?.trim() ?? '';
    return playStorePackageName;
  }

  void _setLatestError(String? message) {
    state = state.copyWith(
      latestError: message?.trim().isEmpty ?? true ? null : message?.trim(),
    );
  }

  PlayStoreChannelStatus _mapStoreStatus(StoreUpdateCheckResult result) {
    if (result.installStatus == InstallStatus.downloaded) {
      return PlayStoreChannelStatus.downloaded;
    }
    switch (result.updateAvailability) {
      case UpdateAvailability.updateAvailable:
        return PlayStoreChannelStatus.updateAvailable;
      case UpdateAvailability.developerTriggeredUpdateInProgress:
        return PlayStoreChannelStatus.inProgress;
      case UpdateAvailability.updateNotAvailable:
      case UpdateAvailability.unknown:
        return PlayStoreChannelStatus.upToDate;
    }
  }

  bool _isPlayStoreOwnershipError(PlatformException error) {
    final code = error.code.toLowerCase();
    final message = (error.message ?? '').toLowerCase();
    return code.contains('app_not_owned') ||
        message.contains('app not owned') ||
        message.contains('not owned') ||
        message.contains('not available for this app') ||
        message.contains('no suitable app stores');
  }
}
