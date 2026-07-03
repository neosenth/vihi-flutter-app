import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/device/app_device_metadata.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../data/repositories/verification_repository.dart';
import '../providers/identity_verification_provider.dart';
import '../utils/verification_error_messages.dart';

const String _aadhaarConsentVersion = 'aadhaar-digilocker-v1';
const String _digioReturnUrl = 'https://vihi.app/verification/digio-return';

enum _GovernmentIdStage { intro, preparing, webview, checking, success, failed }

class GovernmentIdVerificationScreen extends ConsumerStatefulWidget {
  const GovernmentIdVerificationScreen({super.key});

  @override
  ConsumerState<GovernmentIdVerificationScreen> createState() =>
      _GovernmentIdVerificationScreenState();
}

class _GovernmentIdVerificationScreenState
    extends ConsumerState<GovernmentIdVerificationScreen> {
  WebViewController? _controller;
  verificationv1.VerificationAttempt? _attempt;
  _GovernmentIdStage _stage = _GovernmentIdStage.intro;
  String? _error;
  bool _isPageLoading = false;
  bool _hasHandledRedirect = false;
  int _pollCount = 0;

  bool get _isBusy =>
      _stage == _GovernmentIdStage.preparing ||
      _stage == _GovernmentIdStage.checking;
  bool get _isWebFlow => _stage == _GovernmentIdStage.webview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Scaffold(
      backgroundColor: _isWebFlow ? colors.surface : colors.bg,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Iconsax.arrow_left_2_copy,
            color: colors.iconPrimary,
          ),
          onPressed: _isBusy ? null : _closeToIdentityVerification,
        ),
        title: Text(l10n.identityAadhaarVerificationTitle),
        centerTitle: true,
      ),
      body: _isWebFlow
          ? SafeArea(child: _buildWebView())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                  vertical: AppSpacing.lg,
                ),
                children: [
                  _buildHero(),
                  const SizedBox(height: AppSpacing.lg),
                  if (_error != null) ...[
                    _InlineMessage(
                      icon: Icons.error_outline,
                      color: colors.error,
                      message: _error!,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  _buildStageBody(),
                ],
              ),
            ),
    );
  }

  Future<void> _closeToIdentityVerification() async {
    await ref.read(identityVerificationProvider.notifier).refresh();
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go(AppRoutes.account);
  }

  Widget _buildHero() {
    final l10n = context.l10n;
    final colors = context.colors;
    final status = switch (_stage) {
      _GovernmentIdStage.success => l10n.verificationStatusVerified,
      _GovernmentIdStage.failed => l10n.verificationStatusFailed,
      _GovernmentIdStage.checking => l10n.verificationStatusCheckingResult,
      _GovernmentIdStage.webview => l10n.identityAadhaarVerificationTitle,
      _GovernmentIdStage.preparing => l10n.verificationStatusPreparing,
      _GovernmentIdStage.intro => l10n.identityAadhaarVerificationTitle,
    };
    final color = switch (_stage) {
      _GovernmentIdStage.success => colors.success,
      _GovernmentIdStage.failed => colors.error,
      _GovernmentIdStage.checking ||
      _GovernmentIdStage.webview ||
      _GovernmentIdStage.preparing => colors.info,
      _GovernmentIdStage.intro => colors.primary,
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(Icons.badge_outlined, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.governmentIdHeroSubtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageBody() {
    final l10n = context.l10n;
    final colors = context.colors;
    return switch (_stage) {
      _GovernmentIdStage.intro => _buildIntro(),
      _GovernmentIdStage.preparing => _ProgressCard(
        title: l10n.aadhaarStartingTitle,
        message: l10n.aadhaarStartingMessage,
      ),
      _GovernmentIdStage.webview => _buildWebView(),
      _GovernmentIdStage.checking => _ProgressCard(
        title: l10n.aadhaarConfirmingTitle,
        message: _pollCount <= 0
            ? l10n.aadhaarWaitingResult
            : l10n.aadhaarStillCheckingResult,
      ),
      _GovernmentIdStage.success => _ResultCard(
        icon: Icons.verified_user_outlined,
        color: colors.success,
        title: l10n.aadhaarVerifiedTitle,
        message: l10n.aadhaarVerifiedMessage,
        primaryLabel: l10n.done,
        onPrimary: () => context.canPop() ? context.pop() : context.go(AppRoutes.account),
      ),
      _GovernmentIdStage.failed => _ResultCard(
        icon: Icons.error_outline,
        color: colors.error,
        title: l10n.verificationFailedTitle,
        message: l10n.aadhaarFailedMessage,
        primaryLabel: l10n.tryAgain,
        onPrimary: _beginVerification,
        secondaryLabel: l10n.back,
        onSecondary: () => context.canPop() ? context.pop() : context.go(AppRoutes.account),
      ),
    };
  }

  Widget _buildIntro() {
    final l10n = context.l10n;
    final colors = context.colors;
    final verificationState = ref.watch(identityVerificationProvider);
    final selfieVerified = verificationState.selfieVerified;
    final waitingForStatus =
        verificationState.isLoading && verificationState.summary == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!selfieVerified) ...[
          _InlineMessage(
            icon: Icons.lock_outline,
            color: colors.primary,
            message: waitingForStatus
                ? l10n.verificationStatusChecking
                : l10n.identityCompleteSelfieFirst,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.info.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(color: colors.info.withValues(alpha: 0.18)),
          ),
          child: Text(
            l10n.aadhaarConsentText,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        VihiButton(
          text: l10n.agreeAndStart,
          icon: Icons.arrow_forward_rounded,
          isLoading: _isBusy || waitingForStatus,
          onPressed: selfieVerified && !waitingForStatus
              ? _beginVerification
              : null,
        ),
      ],
    );
  }

  Widget _buildWebView() {
    final controller = _controller;
    if (controller == null) {
      return _ProgressCard(
        title: context.l10n.aadhaarLoadingDigiLockerTitle,
        message: context.l10n.aadhaarLoadingDigiLockerMessage,
      );
    }

    return Stack(
      children: [
        Positioned.fill(child: WebViewWidget(controller: controller)),
        if (_isPageLoading)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x33FFFFFF),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }

  Future<void> _beginVerification() async {
    if (!mounted) return;
    final l10n = context.l10n;
    final consentTextHash = _consentHash(l10n.aadhaarConsentText);
    final couldNotStart = l10n.aadhaarCouldNotStart;
    final digilockerLoadFailed = l10n.aadhaarDigiLockerLoadFailed;
    final couldNotBeStarted = l10n.aadhaarCouldNotBeStarted;
    try {
      await ref.read(identityVerificationProvider.notifier).refresh();
      if (!mounted) return;
      if (!ref.read(identityVerificationProvider).selfieVerified) {
        setState(() {
          _stage = _GovernmentIdStage.intro;
          _error = l10n.identityCompleteSelfieFirst;
        });
        return;
      }

      setState(() {
        _stage = _GovernmentIdStage.preparing;
        _error = null;
        _attempt = null;
        _controller = null;
        _hasHandledRedirect = false;
        _pollCount = 0;
      });

      final geoEvidence = await _captureGeoEvidence();
      final deviceMetadata = await ref.read(appDeviceMetadataProvider).load();
      final request = verificationv1.InitiateGovernmentIdVerificationRequest(
        governmentIdType:
            verificationv1.GovernmentIdType.GOVERNMENT_ID_TYPE_AADHAAR,
        provider:
            verificationv1.VerificationProvider.VERIFICATION_PROVIDER_DIGIO,
        method:
            verificationv1.VerificationMethod.VERIFICATION_METHOD_DIGILOCKER,
        returnUrl: _digioReturnUrl,
        clientRequestId: const Uuid().v4(),
        consent: verificationv1.ConsentEvidence(
          consentVersion: _aadhaarConsentVersion,
          consentTextHash: consentTextHash,
          consentedAt: Int64(_unixSeconds()),
          explicitConsent: true,
        ),
        geoEvidence: geoEvidence,
        deviceId: deviceMetadata.installDeviceId,
      );
      final result = await ref
          .read(verificationRepositoryProvider)
          .initiateGovernmentIdVerification(request);
      if (!mounted) return;
      if (!result.isSuccess || result.data == null) {
        throw StateError(
          localizeVerificationError(
            l10n,
            result.error,
            fallback: couldNotStart,
          ),
        );
      }

      _attempt = result.data!.attempt;
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) {
              if (mounted) setState(() => _isPageLoading = true);
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _isPageLoading = false);
            },
            onWebResourceError: (error) {
              if (!mounted || error.isForMainFrame == false) return;
              setState(() {
                _error = digilockerLoadFailed;
              });
            },
            onNavigationRequest: (request) {
              final uri = Uri.tryParse(request.url);
              if (_isReturnUrl(uri)) {
                unawaited(_handleReturnRedirect(uri));
                return NavigationDecision.prevent;
              }
              return NavigationDecision.navigate;
            },
          ),
        )
        ..loadRequest(Uri.parse(result.data!.gatewayUrl));

      setState(() {
        _controller = controller;
        _stage = _GovernmentIdStage.webview;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _GovernmentIdStage.intro;
        _error = localizeVerificationError(
          l10n,
          _cleanError(e),
          fallback: couldNotBeStarted,
        );
      });
    }
  }

  Future<verificationv1.GeoEvidence> _captureGeoEvidence() async {
    final l10n = context.l10n;
    final verificationCancelled = l10n.verificationCancelled;
    final locationPermissionRequired = l10n.aadhaarLocationPermissionRequired;
    final locationOutcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.location,
      deniedRationale: PermissionDeniedRationale(
        title: l10n.permissionLocationTitle,
        message: locationPermissionRequired,
        allowOpenSettings: true,
      ),
    );
    if (!mounted) {
      throw StateError(verificationCancelled);
    }
    if (locationOutcome != PermissionRequestOutcome.granted) {
      throw StateError(locationPermissionRequired);
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    return verificationv1.GeoEvidence(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      capturedAt: Int64(position.timestamp.millisecondsSinceEpoch ~/ 1000),
    );
  }

  Future<void> _handleReturnRedirect(Uri? uri) async {
    if (_hasHandledRedirect || !mounted) return;
    _hasHandledRedirect = true;
    await _waitForDecision(
      closeOnTerminal: true,
      closeWhenStillProcessing: true,
    );
  }

  Future<void> _waitForDecision({
    bool closeOnTerminal = false,
    bool closeWhenStillProcessing = false,
  }) async {
    final l10n = context.l10n;
    final attemptUnavailable = l10n.aadhaarAttemptUnavailable;
    final notApproved = l10n.aadhaarNotApproved;
    final timedOut = l10n.verificationTimedOut;
    final attemptId = _attempt?.id.trim() ?? '';
    if (attemptId.isEmpty) {
      if (!mounted) return;
      setState(() {
        _stage = _GovernmentIdStage.failed;
        _error = attemptUnavailable;
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _stage = _GovernmentIdStage.checking;
      _error = null;
      _pollCount = 0;
    });

    for (var i = 0; i < 24; i++) {
      if (i > 0) {
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      if (!mounted) return;
      setState(() => _pollCount = i);

      final result = await ref
          .read(verificationRepositoryProvider)
          .refreshVerificationAttempt(attemptId);
      if (!mounted) return;
      if (!result.isSuccess || result.data == null) {
        continue;
      }

      _attempt = result.data!.attempt;
      switch (_attempt!.status) {
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED:
          await ref.read(identityVerificationProvider.notifier).refresh();
          if (!mounted) return;
          if (closeOnTerminal) {
            context.canPop() ? context.pop() : context.go(AppRoutes.account);
            return;
          }
          setState(() => _stage = _GovernmentIdStage.success);
          return;
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_FAILED:
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_EXPIRED:
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_REVOKED:
          await ref.read(identityVerificationProvider.notifier).refresh();
          if (!mounted) return;
          if (closeOnTerminal) {
            context.canPop() ? context.pop() : context.go(AppRoutes.account);
            return;
          }
          setState(() {
            _stage = _GovernmentIdStage.failed;
            _error = notApproved;
          });
          return;
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_PENDING:
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_PROCESSING:
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED:
        case verificationv1
            .VerificationStatus
            .VERIFICATION_STATUS_MANUAL_REVIEW:
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_UNSPECIFIED:
          break;
      }
    }

    await ref.read(identityVerificationProvider.notifier).refresh();
    if (!mounted) return;
    if (closeWhenStillProcessing) {
      context.canPop() ? context.pop() : context.go(AppRoutes.account);
      return;
    }
    setState(() {
      _stage = _GovernmentIdStage.failed;
      _error = timedOut;
    });
  }

  bool _isReturnUrl(Uri? uri) {
    if (uri == null) return false;
    final expected = Uri.parse(_digioReturnUrl);
    return uri.scheme == expected.scheme &&
        uri.host == expected.host &&
        uri.path == expected.path;
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          VihiButton(text: primaryLabel, onPressed: onPrimary),
          if (secondaryLabel != null && onSecondary != null) ...[
            const SizedBox(height: AppSpacing.sm),
            VihiButton(
              text: secondaryLabel!,
              variant: VihiButtonVariant.text,
              onPressed: onSecondary,
            ),
          ],
        ],
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({
    required this.icon,
    required this.color,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _consentHash(String consentText) {
  return sha256.convert(utf8.encode(consentText)).toString();
}

int _unixSeconds() => DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

String _cleanError(Object error) {
  return error
      .toString()
      .replaceFirst(RegExp(r'^(Bad state: |Exception: )'), '')
      .trim();
}
