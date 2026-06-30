import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/app_update_coordinator.dart';
import '../../../../core/services/app_update_models.dart';
import '../../../../core/theme/vihi_colors.dart';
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
    final l10n = AppLocalizations.of(context)!;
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
    final presentation = _buildPresentation(context, state, notifier, l10n);
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Iconsax.arrow_left_2_copy,
            color: colors.iconPrimary,
          ),
          onPressed: () => context.go(AppRoutes.settings),
        ),
        title: Text(l10n.appUpdate),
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
                nextPatchLabel: _nextPatchLabel(state, l10n),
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
                sourceLabel: presentation.sourceLabel,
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
    if (nextAllowedAt == null) {
      return Duration.zero;
    }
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

  String? _nextPatchLabel(AppUpdateState state, AppLocalizations l10n) {
    final nextPatchNumber = state.shorebird.nextPatchNumber;
    final currentPatchNumber = state.shorebird.currentPatchNumber;
    if (nextPatchNumber == null || nextPatchNumber == currentPatchNumber) {
      return null;
    }
    return l10n.appUpdateNextPatch(nextPatchNumber);
  }

  _UpdatePresentation _buildPresentation(
    BuildContext context,
    AppUpdateState state,
    AppUpdateCoordinator notifier,
    AppLocalizations l10n,
  ) {
    final colors = context.colors;
    switch (state.resolvedDecision) {
      case AppResolvedUpdateDecision.checking:
        return _UpdatePresentation(
          icon: Icons.sync_rounded,
          iconColor: colors.info,
          title: l10n.appUpdateStatusChecking,
          message: l10n.appUpdateCheckingMessage,
        );
      case AppResolvedUpdateDecision.storeMandatory:
        return _UpdatePresentation(
          icon: Icons.system_update_alt_rounded,
          iconColor: colors.primary,
          sourceLabel: l10n.appUpdateRequiredFromPlayStore,
          title: l10n.appUpdateStatusAvailable,
          message: l10n.appUpdateStoreRequiredCardMessage,
          action: _UpdateAction(
            label: l10n.update,
            onPressed: () {
              unawaited(notifier.startRequiredStoreUpdate());
            },
            isLoading:
                state.activeOperation ==
                    AppUpdateOperation.startingRequiredStoreUpdate ||
                state.activeOperation == AppUpdateOperation.openingStoreListing,
          ),
        );
      case AppResolvedUpdateDecision.storeOptional:
        return _UpdatePresentation(
          icon: Icons.system_update_alt_rounded,
          iconColor: colors.primary,
          title: l10n.updateAvailableTitle,
          message: l10n.updateAvailableMessage,
          action: _UpdateAction(
            label: l10n.update,
            onPressed: () {
              unawaited(notifier.openStoreListing());
            },
            variant: VihiButtonVariant.outlined,
            isLoading:
                state.activeOperation == AppUpdateOperation.openingStoreListing,
          ),
        );
      case AppResolvedUpdateDecision.storeInProgress:
        return _UpdatePresentation(
          icon: Icons.downloading_rounded,
          iconColor: colors.info,
          sourceLabel: l10n.appUpdateRequiredFromPlayStore,
          title: l10n.appUpdateStatusInProgress,
          message: l10n.appUpdateStoreInProgressCardMessage,
        );
      case AppResolvedUpdateDecision.storeDownloaded:
        return _UpdatePresentation(
          icon: Icons.system_update_alt_rounded,
          iconColor: colors.primary,
          sourceLabel: l10n.appUpdateRequiredFromPlayStore,
          title: l10n.appUpdateStatusDownloaded,
          message: l10n.appUpdateStoreInstallReadyCardMessage,
          action: _UpdateAction(
            label: l10n.appUpdateInstallNow,
            onPressed: () {
              unawaited(notifier.completeStoreUpdate());
            },
            isLoading:
                state.activeOperation ==
                AppUpdateOperation.completingStoreUpdate,
          ),
        );
      case AppResolvedUpdateDecision.patchAvailable:
        return _UpdatePresentation(
          icon: Icons.system_update_alt_rounded,
          iconColor: colors.primary,
          sourceLabel: l10n.appUpdatePatchForCurrentVersion,
          title: l10n.appUpdateShorebirdOutdated,
          message: l10n.appUpdatePatchAvailableMessage,
          action: _UpdateAction(
            label: l10n.appUpdateDownloadPatch,
            onPressed: () {
              unawaited(notifier.downloadShorebirdPatch());
            },
            isLoading:
                state.activeOperation ==
                AppUpdateOperation.downloadingShorebirdPatch,
          ),
        );
      case AppResolvedUpdateDecision.patchRestartReady:
        final isAutomatic =
            state.patchRelaunchMode == AppPatchRelaunchMode.automatic;
        return _UpdatePresentation(
          icon: Icons.system_update_alt_rounded,
          iconColor: colors.primary,
          sourceLabel: l10n.appUpdatePatchForCurrentVersion,
          title: l10n.updateReadyTitle,
          message: isAutomatic
              ? l10n.appUpdatePatchReadyAutoRestartMessage
              : l10n.appUpdateReopenManuallyMessage,
          action: _UpdateAction(
            label: isAutomatic
                ? l10n.restartNow
                : l10n.appUpdateCloseAppToApply,
            onPressed: () {
              unawaited(notifier.applyDownloadedPatchUpdate());
            },
            isLoading:
                state.activeOperation ==
                    AppUpdateOperation.relaunchingForShorebirdPatch ||
                state.activeOperation ==
                    AppUpdateOperation.closingForShorebirdPatch,
          ),
        );
      case AppResolvedUpdateDecision.upToDate:
        return _UpdatePresentation(
          icon: Icons.verified_rounded,
          iconColor: colors.success,
          title: l10n.appUpdateStatusUpToDate,
          message: l10n.appUpdateUpToDateMessage,
        );
      case AppResolvedUpdateDecision.unsupportedBuild:
        return _UpdatePresentation(
          icon: Icons.storefront_outlined,
          iconColor: colors.warning,
          sourceLabel: l10n.appUpdateRequiredFromPlayStore,
          title: l10n.appUpdateUnsupportedBuildTitle,
          message: l10n.appUpdateUnsupportedBuildMessage,
          action: _UpdateAction(
            label: l10n.appUpdateOpenPlayStore,
            onPressed: () {
              unawaited(notifier.openStoreListing());
            },
            variant: VihiButtonVariant.outlined,
            isLoading:
                state.activeOperation == AppUpdateOperation.openingStoreListing,
          ),
        );
      case AppResolvedUpdateDecision.iosStoreManaged:
        return _UpdatePresentation(
          icon: Icons.info_outline_rounded,
          iconColor: colors.info,
          title: l10n.appUpdateIosTitle,
          message: l10n.appUpdateIosPlaceholder,
        );
      case AppResolvedUpdateDecision.error:
        return _UpdatePresentation(
          icon: Icons.error_outline_rounded,
          iconColor: colors.error,
          title: l10n.appUpdateStatusError,
          message: state.latestError?.trim().isNotEmpty ?? false
              ? state.latestError!.trim()
              : l10n.appUpdateErrorMessage,
        );
    }
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.versionLabel,
    this.patchLabel,
    this.nextPatchLabel,
  });

  final String title;
  final String versionLabel;
  final String? patchLabel;
  final String? nextPatchLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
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
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            versionLabel,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          if (patchLabel != null && patchLabel!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              patchLabel!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ],
          if (nextPatchLabel != null && nextPatchLabel!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              nextPatchLabel!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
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
    this.sourceLabel,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String? sourceLabel;
  final _UpdateAction? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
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
          if (sourceLabel != null && sourceLabel!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                sourceLabel!,
                style: TextStyle(
                  color: iconColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: colors.textSecondary,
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
    this.sourceLabel,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String? sourceLabel;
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
