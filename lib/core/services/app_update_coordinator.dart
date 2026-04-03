import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

import '../storage/app_update_preferences.dart';
import 'app_shutdown_coordinator.dart';
import 'app_update_adapters.dart';
import 'app_update_models.dart';
import 'app_update_service.dart';

final appUpdateClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final appUpdatePlatformProvider = Provider<TargetPlatform>(
  (ref) => defaultTargetPlatform,
);

final appUpdateSupportsDirectPlayStoreChecksProvider = Provider<bool>(
  (ref) => kReleaseMode,
);

final appUpdateSuppressAutomaticPromptsProvider = Provider<bool>(
  (ref) => kDebugMode,
);

final appPackageInfoAdapterProvider = Provider<AppPackageInfoAdapter>(
  (ref) => const PackageInfoPlusAdapter(),
);

final playStoreUpdateAdapterProvider = Provider<PlayStoreUpdateAdapter>(
  (ref) => const InAppPlayStoreUpdateAdapter(),
);

final shorebirdUpdateAdapterProvider = Provider<ShorebirdUpdateAdapter>(
  (ref) => ShorebirdCodePushAdapter(),
);

final appUpdatePromptStoreProvider = Provider<AppUpdatePromptStore>(
  (ref) => const PreferencesAppUpdatePromptStore(),
);

final appUpdatePromptPresenterProvider = Provider<AppUpdatePromptPresenter>(
  (ref) => const ModalBottomSheetAppUpdatePromptPresenter(),
);

final externalStoreLauncherProvider = Provider<ExternalStoreLauncher>(
  (ref) => const UrlLauncherExternalStoreLauncher(),
);

final appRestartAdapterProvider = Provider<AppRestartAdapter>(
  (ref) => const ProcessExitAppRestartAdapter(),
);

final appUpdateCoordinatorProvider =
    NotifierProvider<AppUpdateCoordinator, AppUpdateState>(
      AppUpdateCoordinator.new,
    );

class AppUpdateCoordinator extends Notifier<AppUpdateState> {
  static const Duration manualCheckCooldown = Duration(seconds: 15);

  late final DateTime Function() _clock;
  late final TargetPlatform _platform;
  late final bool _supportsDirectPlayStoreChecks;
  late final bool _suppressAutomaticPrompts;
  late final AppPackageInfoAdapter _packageInfoAdapter;
  late final PlayStoreUpdateAdapter _playStoreAdapter;
  late final ShorebirdUpdateAdapter _shorebirdAdapter;
  late final AppUpdatePromptStore _promptStore;
  late final AppUpdatePromptPresenter _promptPresenter;
  late final ExternalStoreLauncher _externalStoreLauncher;
  late final AppRestartAdapter _restartAdapter;

  StreamSubscription<InstallStatus>? _installStatusSubscription;
  bool _installListenerInitialized = false;
  bool _promptOpen = false;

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
    _playStoreAdapter = ref.read(playStoreUpdateAdapterProvider);
    _shorebirdAdapter = ref.read(shorebirdUpdateAdapterProvider);
    _promptStore = ref.read(appUpdatePromptStoreProvider);
    _promptPresenter = ref.read(appUpdatePromptPresenterProvider);
    _externalStoreLauncher = ref.read(externalStoreLauncherProvider);
    _restartAdapter = ref.read(appRestartAdapterProvider);

    ref.onDispose(() {
      _installStatusSubscription?.cancel();
      _installStatusSubscription = null;
    });

    if (!_installListenerInitialized) {
      _installListenerInitialized = true;
      _listenToInstallStatus();
      unawaited(_loadInstalledAppInfo());
    }

    return AppUpdateState.initial(platform: _platform);
  }

  void setUpdatePageVisible(bool isVisible) {
    state = state.copyWith(isUpdatePageVisible: isVisible);
  }

  Future<void> refresh({
    required UpdateCheckSource source,
    BuildContext? promptContext,
  }) async {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    if (state.isBusy) return;
    if (source == UpdateCheckSource.manualScreen && _isManualCooldownActive()) {
      return;
    }

    final now = _clock();
    final promptContextGetter = promptContext == null
        ? null
        : () => promptContext.mounted ? promptContext : null;
    final currentPlayStore = _platform == TargetPlatform.android
        ? state.playStore.copyWith(
            status: PlayStoreChannelStatus.checking,
            errorMessage: null,
          )
        : state.playStore;
    final currentShorebird = state.shorebird.copyWith(
      status: ShorebirdChannelStatus.checking,
      errorMessage: null,
    );
    state = state.copyWith(
      playStore: currentPlayStore,
      shorebird: currentShorebird,
      activeOperation: AppUpdateOperation.refreshing,
      latestError: null,
    );

    try {
      final playStore = await _fetchPlayStoreState();
      final shorebird = await _fetchShorebirdState(
        actionsBlockedByPlayStore: playStore.blocksShorebirdActions,
      );
      state = state.copyWith(
        playStore: playStore,
        shorebird: shorebird,
        activeOperation: AppUpdateOperation.none,
        latestError: null,
        lastManualCheckAt: source == UpdateCheckSource.manualScreen
            ? now
            : state.lastManualCheckAt,
        nextManualCheckAllowedAt: source == UpdateCheckSource.manualScreen
            ? now.add(manualCheckCooldown)
            : state.nextManualCheckAllowedAt,
      );
      if (source == UpdateCheckSource.backgroundPrompt) {
        await _maybeShowBackgroundPrompt(promptContextGetter);
      }
    } catch (error) {
      state = state.copyWith(
        activeOperation: AppUpdateOperation.none,
        latestError: _errorMessage(error),
        lastManualCheckAt: source == UpdateCheckSource.manualScreen
            ? now
            : state.lastManualCheckAt,
        nextManualCheckAllowedAt: source == UpdateCheckSource.manualScreen
            ? now.add(manualCheckCooldown)
            : state.nextManualCheckAllowedAt,
      );
    }
  }

  Future<void> startPlayStoreFlexibleUpdate() async {
    if (state.isBusy || _platform != TargetPlatform.android) return;

    if (state.playStore.status == PlayStoreChannelStatus.fallbackToStore) {
      await _openPlayStoreListing(blocksShorebirdActions: true);
      return;
    }
    if (state.playStore.status != PlayStoreChannelStatus.updateAvailable) {
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.startingPlayStoreUpdate,
      latestError: null,
    );
    try {
      final result = await _playStoreAdapter.startFlexibleUpdate();
      if (result == AppUpdateResult.success) {
        state = state.copyWith(
          playStore: state.playStore.copyWith(
            status: PlayStoreChannelStatus.inProgress,
            installStatus: InstallStatus.pending,
            errorMessage: null,
            blocksShorebirdActions: true,
          ),
          activeOperation: AppUpdateOperation.none,
        );
        return;
      }

      if (result == AppUpdateResult.userDeniedUpdate) {
        state = state.copyWith(activeOperation: AppUpdateOperation.none);
        return;
      }

      await _openPlayStoreListing(blocksShorebirdActions: true);
    } catch (error) {
      await _openPlayStoreListing(
        blocksShorebirdActions: true,
        errorMessage: _errorMessage(error),
      );
    }
  }

  Future<void> completePlayStoreUpdate() async {
    if (state.isBusy ||
        state.playStore.status != PlayStoreChannelStatus.downloaded) {
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.completingPlayStoreUpdate,
      latestError: null,
    );
    try {
      await _playStoreAdapter.completeFlexibleUpdate();
      state = state.copyWith(activeOperation: AppUpdateOperation.none);
    } catch (error) {
      final message = _errorMessage(error);
      state = state.copyWith(
        playStore: state.playStore.copyWith(errorMessage: message),
        activeOperation: AppUpdateOperation.none,
        latestError: message,
      );
    }
  }

  Future<void> downloadShorebirdPatch() async {
    if (state.isBusy ||
        state.shorebird.actionsBlockedByPlayStore ||
        state.platform == TargetPlatform.iOS ||
        state.shorebird.status != ShorebirdChannelStatus.outdated) {
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.downloadingShorebirdPatch,
      latestError: null,
    );
    try {
      await _shorebirdAdapter.downloadUpdate();
      final refreshed = await _fetchShorebirdState(
        actionsBlockedByPlayStore: state.playStore.blocksShorebirdActions,
      );
      state = state.copyWith(
        shorebird: refreshed,
        activeOperation: AppUpdateOperation.none,
      );
    } catch (error) {
      final message = _errorMessage(error);
      state = state.copyWith(
        shorebird: state.shorebird.copyWith(errorMessage: message),
        activeOperation: AppUpdateOperation.none,
        latestError: message,
      );
    }
  }

  Future<void> restartForDownloadedUpdate({
    AppUpdateRestartType? restartType,
  }) async {
    final effectiveRestartType =
        restartType ??
        (state.playStore.status == PlayStoreChannelStatus.downloaded
            ? AppUpdateRestartType.playStore
            : state.shorebird.status == ShorebirdChannelStatus.restartRequired
            ? AppUpdateRestartType.shorebird
            : null);
    if (effectiveRestartType == null || state.isBusy) return;

    if (effectiveRestartType == AppUpdateRestartType.playStore) {
      await completePlayStoreUpdate();
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.restartingForShorebirdPatch,
      latestError: null,
    );
    try {
      await _restartAdapter.restartForDownloadedShorebirdPatch();
      state = state.copyWith(activeOperation: AppUpdateOperation.none);
    } catch (error) {
      final message = _errorMessage(error);
      state = state.copyWith(
        shorebird: state.shorebird.copyWith(errorMessage: message),
        activeOperation: AppUpdateOperation.none,
        latestError: message,
      );
    }
  }

  bool _isManualCooldownActive() {
    final nextAllowedAt = state.nextManualCheckAllowedAt;
    if (nextAllowedAt == null) return false;
    return _clock().isBefore(nextAllowedAt);
  }

  Future<void> _loadInstalledAppInfo() async {
    try {
      final packageInfo = await _packageInfoAdapter.load();
      if (!ref.mounted) return;
      final versionLabel = packageInfo.version.isEmpty
          ? ''
          : packageInfo.buildNumber.isEmpty
          ? 'v${packageInfo.version}'
          : 'v${packageInfo.version}+${packageInfo.buildNumber}';
      state = state.copyWith(
        version: packageInfo.version,
        buildNumber: packageInfo.buildNumber,
        versionLabel: versionLabel,
        packageName: packageInfo.packageName,
        playStore: state.playStore.copyWith(
          packageName: packageInfo.packageName.isEmpty
              ? state.playStore.packageName
              : packageInfo.packageName,
        ),
      );
    } catch (_) {
      // Best effort only; update actions still work with partial state.
    }
  }

  void _listenToInstallStatus() {
    if (_platform != TargetPlatform.android) return;
    _installStatusSubscription?.cancel();
    _installStatusSubscription = _playStoreAdapter.installStatusStream.listen((
      status,
    ) {
      if (!ref.mounted) return;
      switch (status) {
        case InstallStatus.pending:
        case InstallStatus.downloading:
        case InstallStatus.installing:
          state = state.copyWith(
            playStore: state.playStore.copyWith(
              status: PlayStoreChannelStatus.inProgress,
              installStatus: status,
              errorMessage: null,
              blocksShorebirdActions: true,
            ),
          );
          break;
        case InstallStatus.downloaded:
          state = state.copyWith(
            playStore: state.playStore.copyWith(
              status: PlayStoreChannelStatus.downloaded,
              installStatus: status,
              errorMessage: null,
              blocksShorebirdActions: true,
            ),
          );
          unawaited(_maybeShowBackgroundPrompt());
          break;
        case InstallStatus.canceled:
          state = state.copyWith(
            playStore: state.playStore.copyWith(
              status: PlayStoreChannelStatus.updateAvailable,
              installStatus: status,
              errorMessage: null,
              blocksShorebirdActions: true,
            ),
          );
          break;
        case InstallStatus.failed:
          state = state.copyWith(
            playStore: state.playStore.copyWith(
              status: PlayStoreChannelStatus.fallbackToStore,
              installStatus: status,
              errorMessage: 'Play Store update failed.',
              blocksShorebirdActions: true,
            ),
            latestError: 'Play Store update failed.',
          );
          break;
        case InstallStatus.installed:
          state = state.copyWith(
            playStore: state.playStore.copyWith(
              status: PlayStoreChannelStatus.upToDate,
              installStatus: status,
              errorMessage: null,
              blocksShorebirdActions: false,
            ),
          );
          break;
        case InstallStatus.unknown:
          break;
      }
    });
  }

  Future<PlayStoreUpdateState> _fetchPlayStoreState() async {
    if (_platform != TargetPlatform.android) {
      return const PlayStoreUpdateState(
        status: PlayStoreChannelStatus.unsupported,
      );
    }

    if (!_supportsDirectPlayStoreChecks) {
      return state.playStore.copyWith(
        status: PlayStoreChannelStatus.fallbackToStore,
        errorMessage: null,
        packageName: state.packageName.isEmpty
            ? state.playStore.packageName
            : state.packageName,
        blocksShorebirdActions: false,
        requiresStoreOwnership: true,
      );
    }

    try {
      final result = await _playStoreAdapter.checkForUpdate();
      final packageName = result.packageName.isEmpty
          ? state.packageName
          : result.packageName;
      if (result.installStatus == InstallStatus.downloaded) {
        return PlayStoreUpdateState(
          status: PlayStoreChannelStatus.downloaded,
          flexibleUpdateAllowed: result.flexibleUpdateAllowed,
          updateAvailability: result.updateAvailability,
          installStatus: result.installStatus,
          availableVersionCode: result.availableVersionCode,
          clientVersionStalenessDays: result.clientVersionStalenessDays,
          updatePriority: result.updatePriority,
          packageName: packageName,
          blocksShorebirdActions: true,
          requiresStoreOwnership: false,
        );
      }

      final inProgress =
          result.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress ||
          result.installStatus == InstallStatus.pending ||
          result.installStatus == InstallStatus.downloading ||
          result.installStatus == InstallStatus.installing;
      if (inProgress) {
        return PlayStoreUpdateState(
          status: PlayStoreChannelStatus.inProgress,
          flexibleUpdateAllowed: result.flexibleUpdateAllowed,
          updateAvailability: result.updateAvailability,
          installStatus: result.installStatus,
          availableVersionCode: result.availableVersionCode,
          clientVersionStalenessDays: result.clientVersionStalenessDays,
          updatePriority: result.updatePriority,
          packageName: packageName,
          blocksShorebirdActions: true,
          requiresStoreOwnership: false,
        );
      }

      if (result.updateAvailability == UpdateAvailability.updateAvailable) {
        final status = result.flexibleUpdateAllowed
            ? PlayStoreChannelStatus.updateAvailable
            : PlayStoreChannelStatus.fallbackToStore;
        return PlayStoreUpdateState(
          status: status,
          flexibleUpdateAllowed: result.flexibleUpdateAllowed,
          updateAvailability: result.updateAvailability,
          installStatus: result.installStatus,
          availableVersionCode: result.availableVersionCode,
          clientVersionStalenessDays: result.clientVersionStalenessDays,
          updatePriority: result.updatePriority,
          packageName: packageName,
          blocksShorebirdActions: true,
          requiresStoreOwnership: false,
        );
      }

      return PlayStoreUpdateState(
        status: PlayStoreChannelStatus.upToDate,
        flexibleUpdateAllowed: result.flexibleUpdateAllowed,
        updateAvailability: result.updateAvailability,
        installStatus: result.installStatus,
        availableVersionCode: result.availableVersionCode,
        clientVersionStalenessDays: result.clientVersionStalenessDays,
        updatePriority: result.updatePriority,
        packageName: packageName,
        blocksShorebirdActions: false,
        requiresStoreOwnership: false,
      );
    } catch (error) {
      final requiresStoreOwnership = _isPlayStoreOwnershipError(error);
      return state.playStore.copyWith(
        status: PlayStoreChannelStatus.fallbackToStore,
        errorMessage: requiresStoreOwnership ? null : _errorMessage(error),
        packageName: state.packageName.isEmpty
            ? state.playStore.packageName
            : state.packageName,
        blocksShorebirdActions: false,
        requiresStoreOwnership: requiresStoreOwnership,
      );
    }
  }

  Future<ShorebirdUpdateState> _fetchShorebirdState({
    required bool actionsBlockedByPlayStore,
  }) async {
    final isAvailable = _shorebirdAdapter.isAvailable;
    int? currentPatchNumber;
    int? nextPatchNumber;

    if (isAvailable) {
      try {
        currentPatchNumber = await _shorebirdAdapter.readCurrentPatchNumber();
      } catch (_) {}
      try {
        nextPatchNumber = await _shorebirdAdapter.readNextPatchNumber();
      } catch (_) {}
    }

    if (!isAvailable) {
      return ShorebirdUpdateState(
        status: ShorebirdChannelStatus.unavailable,
        isAvailable: false,
        currentPatchNumber: currentPatchNumber,
        nextPatchNumber: nextPatchNumber,
        actionsBlockedByPlayStore: actionsBlockedByPlayStore,
      );
    }

    try {
      final status = await _shorebirdAdapter.checkForUpdate();
      final mappedStatus = switch (status) {
        UpdateStatus.upToDate => ShorebirdChannelStatus.upToDate,
        UpdateStatus.outdated => ShorebirdChannelStatus.outdated,
        UpdateStatus.restartRequired => ShorebirdChannelStatus.restartRequired,
        UpdateStatus.unavailable => ShorebirdChannelStatus.unavailable,
      };
      return ShorebirdUpdateState(
        status: mappedStatus,
        isAvailable: isAvailable,
        currentPatchNumber: currentPatchNumber,
        nextPatchNumber: nextPatchNumber,
        actionsBlockedByPlayStore: actionsBlockedByPlayStore,
      );
    } catch (error) {
      return ShorebirdUpdateState(
        status: ShorebirdChannelStatus.error,
        isAvailable: isAvailable,
        currentPatchNumber: currentPatchNumber,
        nextPatchNumber: nextPatchNumber,
        errorMessage: _errorMessage(error),
        actionsBlockedByPlayStore: actionsBlockedByPlayStore,
      );
    }
  }

  Future<void> _maybeShowBackgroundPrompt([
    BuildContext? Function()? promptContextGetter,
  ]) async {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    if (_suppressAutomaticPrompts ||
        state.isUpdatePageVisible ||
        state.isBusy ||
        _promptOpen) {
      return;
    }

    if (state.playStore.status == PlayStoreChannelStatus.downloaded) {
      final canShow = await _promptStore.canShowPromptAgain(
        AppUpdatePreferences.keyRestartPromptDismissedAt,
      );
      if (!canShow) return;
      final context = AppUpdateService.resolveContext(
        promptContextGetter?.call(),
      );
      if (context == null) return;
      if (!context.mounted) return;
      await _showRestartPrompt(
        context,
        restartType: AppUpdateRestartType.playStore,
      );
      return;
    }

    if (state.playStore.status == PlayStoreChannelStatus.updateAvailable) {
      final canShow = await _promptStore.canShowPromptAgain(
        AppUpdatePreferences.keyPlayStoreUpdateAvailableDismissedAt,
      );
      if (!canShow) return;
      final context = AppUpdateService.resolveContext(
        promptContextGetter?.call(),
      );
      if (context == null) return;
      if (!context.mounted) return;
      await _showUpdateAvailablePrompt(context);
      return;
    }

    if (state.playStore.blocksShorebirdActions) {
      return;
    }

    if (state.shorebird.status == ShorebirdChannelStatus.restartRequired) {
      final canShow = await _promptStore.canShowPromptAgain(
        AppUpdatePreferences.keyRestartPromptDismissedAt,
      );
      if (!canShow) return;
      final context = AppUpdateService.resolveContext(
        promptContextGetter?.call(),
      );
      if (context == null) return;
      if (!context.mounted) return;
      await _showRestartPrompt(
        context,
        restartType: AppUpdateRestartType.shorebird,
      );
    }
  }

  Future<void> _showUpdateAvailablePrompt(BuildContext context) async {
    if (AppShutdownCoordinator.instance.isShuttingDown) return;
    if (!context.mounted) return;
    _promptOpen = true;
    try {
      final action = await _promptPresenter.showUpdateAvailablePrompt(context);
      switch (action) {
        case UpdateAvailablePromptAction.updateNow:
          await startPlayStoreFlexibleUpdate();
          break;
        case UpdateAvailablePromptAction.remindLater:
          await _promptStore.setDismissedNow(
            AppUpdatePreferences.keyPlayStoreUpdateAvailableDismissedAt,
          );
          break;
        case UpdateAvailablePromptAction.dismissed:
          break;
      }
    } finally {
      _promptOpen = false;
    }
  }

  Future<void> _showRestartPrompt(
    BuildContext context, {
    required AppUpdateRestartType restartType,
  }) async {
    if (AppShutdownCoordinator.instance.isShuttingDown) return;
    if (!context.mounted) return;
    _promptOpen = true;
    try {
      final action = await _promptPresenter.showRestartPrompt(
        context,
        restartType: restartType,
      );
      switch (action) {
        case RestartPromptAction.restartNow:
          await restartForDownloadedUpdate(restartType: restartType);
          break;
        case RestartPromptAction.remindLater:
          await _promptStore.setDismissedNow(
            AppUpdatePreferences.keyRestartPromptDismissedAt,
          );
          break;
        case RestartPromptAction.dismissed:
          break;
      }
    } finally {
      _promptOpen = false;
    }
  }

  Future<void> _openPlayStoreListing({
    required bool blocksShorebirdActions,
    String? errorMessage,
  }) async {
    final packageName = state.packageName.isNotEmpty
        ? state.packageName
        : state.playStore.packageName;
    if (packageName == null || packageName.isEmpty) {
      final message = errorMessage ?? 'Unable to open the Play Store.';
      state = state.copyWith(
        playStore: state.playStore.copyWith(
          status: PlayStoreChannelStatus.error,
          errorMessage: message,
          blocksShorebirdActions: blocksShorebirdActions,
        ),
        activeOperation: AppUpdateOperation.none,
        latestError: message,
      );
      return;
    }

    state = state.copyWith(
      activeOperation: AppUpdateOperation.openingPlayStoreListing,
      latestError: null,
    );
    bool didOpen;
    try {
      didOpen = await _externalStoreLauncher.openPlayStore(
        packageName: packageName,
      );
    } catch (error) {
      didOpen = false;
      errorMessage ??= _errorMessage(error);
    }
    final message = didOpen
        ? errorMessage
        : (errorMessage ?? 'Unable to open the Play Store.');
    state = state.copyWith(
      playStore: state.playStore.copyWith(
        status: didOpen
            ? PlayStoreChannelStatus.fallbackToStore
            : PlayStoreChannelStatus.error,
        errorMessage: message,
        packageName: packageName,
        blocksShorebirdActions: blocksShorebirdActions,
      ),
      activeOperation: AppUpdateOperation.none,
      latestError: didOpen ? null : message,
    );
  }

  String _errorMessage(Object error) {
    if (error is UpdateException) {
      return error.message.trim().isEmpty ? error.reason.name : error.message;
    }
    if (error is ReadPatchException) {
      return error.message;
    }
    return error.toString();
  }

  bool _isPlayStoreOwnershipError(Object error) {
    if (error is! PlatformException) return false;
    final details = <String>[
      error.code,
      if (error.message != null) error.message!,
      if (error.details != null) error.details.toString(),
    ].join(' ').toLowerCase();
    return details.contains('error_app_not_owned') ||
        details.contains('app_not_owned') ||
        details.contains('not owned') ||
        details.contains('install error(-10)');
  }
}
