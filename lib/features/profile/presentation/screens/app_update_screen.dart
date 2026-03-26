import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/app_update_coordinator.dart';
import '../../../../core/services/app_update_models.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_button.dart';

class AppUpdateScreen extends ConsumerStatefulWidget {
  const AppUpdateScreen({super.key});

  @override
  ConsumerState<AppUpdateScreen> createState() => _AppUpdateScreenState();
}

class _AppUpdateScreenState extends ConsumerState<AppUpdateScreen> {
  Timer? _cooldownTimer;
  late final AppUpdateCoordinator _coordinator;

  @override
  void initState() {
    super.initState();
    _coordinator = ref.read(appUpdateCoordinatorProvider.notifier);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _coordinator.setUpdatePageVisible(true);
      unawaited(_coordinator.refresh(source: UpdateCheckSource.manualScreen));
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    Future<void>.microtask(() {
      try {
        _coordinator.setUpdatePageVisible(false);
      } catch (_) {}
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(appUpdateCoordinatorProvider);
    final notifier = ref.read(appUpdateCoordinatorProvider.notifier);
    final remainingCooldown = _remainingManualCooldown(state);
    final canCheckAgain = !state.isBusy && remainingCooldown <= Duration.zero;
    final checkButtonText =
        state.activeOperation == AppUpdateOperation.refreshing
        ? l10n.appUpdateStatusChecking
        : remainingCooldown > Duration.zero
        ? l10n.appUpdateCheckAgainCountdown(remainingCooldown.inSeconds)
        : l10n.appUpdateCheckAgain;
    final presentation = _buildPresentation(state, notifier, l10n);

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.iconPrimary,
          ),
          onPressed: () => context.go(AppRoutes.settings),
        ),
        title: Text(
          l10n.appUpdate,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryCard(
                title: l10n.appUpdateInstalledVersion,
                versionLabel: _currentVersionLabel(state),
                patchLabel: _currentPatchLabel(state, l10n),
              ),
              const SizedBox(height: AppSpacing.lg),
              VihiButton(
                text: checkButtonText,
                onPressed: canCheckAgain
                    ? () {
                        unawaited(
                          notifier.refresh(
                            source: UpdateCheckSource.manualScreen,
                          ),
                        );
                      }
                    : null,
                isLoading:
                    state.activeOperation == AppUpdateOperation.refreshing,
              ),
              const SizedBox(height: AppSpacing.xl),
              _UpdateStatusCard(
                icon: presentation.icon,
                iconColor: presentation.iconColor,
                title: presentation.title,
                message: presentation.message,
                action: presentation.action,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Duration _remainingManualCooldown(AppUpdateState state) {
    final nextAllowedAt = state.nextManualCheckAllowedAt;
    if (nextAllowedAt == null) return Duration.zero;
    final remaining = nextAllowedAt.difference(DateTime.now());
    if (remaining.isNegative || remaining == Duration.zero) {
      return Duration.zero;
    }
    return Duration(seconds: remaining.inSeconds);
  }

  String _currentVersionLabel(AppUpdateState state) {
    if (state.version.isNotEmpty) {
      return 'v${state.version}';
    }
    if (state.versionLabel.isEmpty) {
      return '--';
    }
    return state.versionLabel.split('+').first;
  }

  String? _currentPatchLabel(AppUpdateState state, AppLocalizations l10n) {
    final patchNumber = state.shorebird.currentPatchNumber;
    if (patchNumber == null) {
      return null;
    }
    return l10n.appUpdateCurrentPatch(patchNumber);
  }

  _UpdatePresentation _buildPresentation(
    AppUpdateState state,
    AppUpdateCoordinator notifier,
    AppLocalizations l10n,
  ) {
    final playStoreAction = _playStoreAction(state, notifier, l10n);
    final shorebirdAction = _shorebirdAction(state, notifier, l10n);

    if (state.platform == TargetPlatform.iOS &&
        state.shorebird.status != ShorebirdChannelStatus.restartRequired) {
      return _UpdatePresentation(
        icon: Icons.info_outline_rounded,
        iconColor: AppColors.info,
        title: l10n.appUpdateIosTitle,
        message: l10n.appUpdateIosPlaceholder,
      );
    }

    if (state.activeOperation == AppUpdateOperation.refreshing ||
        state.playStore.status == PlayStoreChannelStatus.checking ||
        state.shorebird.status == ShorebirdChannelStatus.checking) {
      return _UpdatePresentation(
        icon: Icons.sync_rounded,
        iconColor: AppColors.info,
        title: l10n.appUpdateStatusChecking,
        message: l10n.appUpdateCheckingMessage,
      );
    }

    if (state.playStore.blocksShorebirdActions) {
      return _playStorePresentation(state, playStoreAction, l10n);
    }

    if (state.shorebird.status == ShorebirdChannelStatus.restartRequired ||
        state.activeOperation ==
            AppUpdateOperation.restartingForShorebirdPatch) {
      return _UpdatePresentation(
        icon: Icons.system_update_alt_rounded,
        iconColor: AppColors.primary,
        title: l10n.appUpdateStatusDownloaded,
        message: l10n.appUpdateReadyMessage,
        action: shorebirdAction,
      );
    }

    if (state.activeOperation == AppUpdateOperation.downloadingShorebirdPatch) {
      return _UpdatePresentation(
        icon: Icons.downloading_rounded,
        iconColor: AppColors.info,
        title: l10n.appUpdateStatusInProgress,
        message: l10n.appUpdateInProgressMessage,
      );
    }

    if (state.shorebird.status == ShorebirdChannelStatus.outdated) {
      return _UpdatePresentation(
        icon: Icons.system_update_alt_rounded,
        iconColor: AppColors.primary,
        title: l10n.appUpdateStatusAvailable,
        message: l10n.appUpdateAvailableMessageSimple,
        action: shorebirdAction,
      );
    }

    if (state.playStore.requiresStoreOwnership) {
      return _UpdatePresentation(
        icon: Icons.storefront_outlined,
        iconColor: AppColors.warning,
        title: l10n.appUpdateUnsupportedBuildTitle,
        message: l10n.appUpdateUnsupportedBuildMessage,
        action: playStoreAction,
      );
    }

    if (state.playStore.status == PlayStoreChannelStatus.fallbackToStore) {
      return _UpdatePresentation(
        icon: Icons.system_update_alt_rounded,
        iconColor: AppColors.primary,
        title: l10n.appUpdateStatusAvailable,
        message: l10n.appUpdateOpenStoreMessage,
        action: playStoreAction,
      );
    }

    if (state.playStore.status == PlayStoreChannelStatus.error ||
        state.shorebird.status == ShorebirdChannelStatus.error ||
        (state.latestError != null && state.latestError!.trim().isNotEmpty)) {
      return _UpdatePresentation(
        icon: Icons.error_outline_rounded,
        iconColor: AppColors.error,
        title: l10n.appUpdateStatusError,
        message: l10n.appUpdateErrorMessage,
      );
    }

    return _UpdatePresentation(
      icon: Icons.verified_rounded,
      iconColor: AppColors.success,
      title: l10n.appUpdateStatusUpToDate,
      message: l10n.appUpdateUpToDateMessage,
    );
  }

  _UpdatePresentation _playStorePresentation(
    AppUpdateState state,
    _UpdateAction? playStoreAction,
    AppLocalizations l10n,
  ) {
    switch (state.playStore.status) {
      case PlayStoreChannelStatus.downloaded:
        return _UpdatePresentation(
          icon: Icons.system_update_alt_rounded,
          iconColor: AppColors.primary,
          title: l10n.appUpdateStatusDownloaded,
          message: l10n.appUpdateReadyMessage,
          action: playStoreAction,
        );
      case PlayStoreChannelStatus.inProgress:
        return _UpdatePresentation(
          icon: Icons.downloading_rounded,
          iconColor: AppColors.info,
          title: l10n.appUpdateStatusInProgress,
          message: l10n.appUpdateInProgressMessage,
        );
      case PlayStoreChannelStatus.updateAvailable:
        return _UpdatePresentation(
          icon: Icons.system_update_alt_rounded,
          iconColor: AppColors.primary,
          title: l10n.appUpdateStatusAvailable,
          message: l10n.appUpdateAvailableMessageSimple,
          action: playStoreAction,
        );
      case PlayStoreChannelStatus.fallbackToStore:
        return _UpdatePresentation(
          icon: Icons.storefront_outlined,
          iconColor: AppColors.primary,
          title: l10n.appUpdateStatusAvailable,
          message: l10n.appUpdateOpenStoreMessage,
          action: playStoreAction,
        );
      case PlayStoreChannelStatus.error:
        return _UpdatePresentation(
          icon: Icons.error_outline_rounded,
          iconColor: AppColors.error,
          title: l10n.appUpdateStatusError,
          message: l10n.appUpdateErrorMessage,
        );
      default:
        return _UpdatePresentation(
          icon: Icons.verified_rounded,
          iconColor: AppColors.success,
          title: l10n.appUpdateStatusUpToDate,
          message: l10n.appUpdateUpToDateMessage,
        );
    }
  }

  _UpdateAction? _playStoreAction(
    AppUpdateState state,
    AppUpdateCoordinator notifier,
    AppLocalizations l10n,
  ) {
    final playStore = state.playStore;
    switch (playStore.status) {
      case PlayStoreChannelStatus.updateAvailable:
        return _UpdateAction(
          label: l10n.update,
          onPressed: () {
            unawaited(notifier.startPlayStoreFlexibleUpdate());
          },
          isLoading:
              state.activeOperation ==
              AppUpdateOperation.startingPlayStoreUpdate,
        );
      case PlayStoreChannelStatus.downloaded:
        return _UpdateAction(
          label: l10n.appUpdateRestartToInstall,
          onPressed: () {
            unawaited(notifier.completePlayStoreUpdate());
          },
          isLoading:
              state.activeOperation ==
              AppUpdateOperation.completingPlayStoreUpdate,
        );
      case PlayStoreChannelStatus.fallbackToStore:
        if (state.platform != TargetPlatform.android) return null;
        if (!_hasPackageName(state)) return null;
        return _UpdateAction(
          label: l10n.appUpdateOpenPlayStore,
          onPressed: () {
            unawaited(notifier.startPlayStoreFlexibleUpdate());
          },
          variant: VihiButtonVariant.outlined,
          isLoading:
              state.activeOperation ==
              AppUpdateOperation.openingPlayStoreListing,
        );
      default:
        return null;
    }
  }

  _UpdateAction? _shorebirdAction(
    AppUpdateState state,
    AppUpdateCoordinator notifier,
    AppLocalizations l10n,
  ) {
    final shorebird = state.shorebird;
    if (shorebird.actionsBlockedByPlayStore) {
      return null;
    }
    if (shorebird.status == ShorebirdChannelStatus.restartRequired) {
      return _UpdateAction(
        label: l10n.appUpdateRestartToInstall,
        onPressed: () {
          unawaited(notifier.restartForDownloadedUpdate());
        },
        isLoading:
            state.activeOperation ==
            AppUpdateOperation.restartingForShorebirdPatch,
      );
    }
    if (state.platform == TargetPlatform.iOS) {
      return null;
    }
    if (shorebird.status == ShorebirdChannelStatus.outdated) {
      return _UpdateAction(
        label: l10n.update,
        onPressed: () {
          unawaited(notifier.downloadShorebirdPatch());
        },
        isLoading:
            state.activeOperation ==
            AppUpdateOperation.downloadingShorebirdPatch,
      );
    }
    return null;
  }

  bool _hasPackageName(AppUpdateState state) {
    return state.packageName.isNotEmpty ||
        (state.playStore.packageName?.isNotEmpty ?? false);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.versionLabel,
    this.patchLabel,
  });

  final String title;
  final String versionLabel;
  final String? patchLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            versionLabel,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (patchLabel != null && patchLabel!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              patchLabel!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UpdateStatusCard extends StatelessWidget {
  const _UpdateStatusCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final _UpdateAction? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.xl),
            VihiButton(
              text: action!.label,
              onPressed: action!.onPressed,
              variant: action!.variant,
              isLoading: action!.isLoading,
            ),
          ],
        ],
      ),
    );
  }
}

class _UpdatePresentation {
  const _UpdatePresentation({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final _UpdateAction? action;
}

class _UpdateAction {
  const _UpdateAction({
    required this.label,
    required this.onPressed,
    this.variant = VihiButtonVariant.filled,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final VihiButtonVariant variant;
  final bool isLoading;
}
