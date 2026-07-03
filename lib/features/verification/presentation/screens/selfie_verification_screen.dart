import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;
import 'package:video_player/video_player.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/device/app_device_metadata.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/app_wake_lock.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/video_controller.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../data/repositories/verification_repository.dart';
import '../../data/services/native_selfie_capture_service.dart';
import '../providers/identity_verification_provider.dart';
import '../utils/passive_selfie_liveness.dart';
import '../utils/verification_error_messages.dart';

const String _selfieConsentVersion = 'selfie-native-adaptive-v1';
const String _captureProfileVersion = 'selfie-native-adaptive-v1';
const String _livenessMode = 'passive_mlkit';
const String _selfiePlaceholderAsset =
    'assets/images/auth/selfie_verification_female_mascot_viewfinder.png';
const Duration _stableFramingRequired = Duration(milliseconds: 800);
const Duration _positioningTimeout = Duration(seconds: 25);
const Duration _frameLossTolerance = Duration(milliseconds: 700);
const Duration _defaultTargetRecordingDuration = Duration(seconds: 5);
const Duration _nativeMinRecordingDuration = Duration(seconds: 3);
const Duration _hardMaxRecordingDuration = Duration(seconds: 12);
const Duration _blinkFallbackAfter = Duration(seconds: 5);
const Duration _recordingWarmupTolerance = Duration(milliseconds: 1500);
const Duration _recordingFrameGapTimeout = Duration(milliseconds: 2200);
const Duration _nativeStopTimeout = Duration(seconds: 2);
const Duration _nativePreviewReadyTimeout = Duration(seconds: 4);
const int _minRecordingGuardSamples = 3;
const int _minFallbackPrecheckSamples = 3;
const double _minFallbackPrecheckOneFaceRatio = 0.70;
const double _minFallbackPrecheckAcceptableRatio = 0.55;

enum _SelfieStage {
  intro,
  preparing,
  positioning,
  recording,
  captureIssue,
  preview,
  uploading,
  processing,
  success,
  failed,
}

class SelfieVerificationScreen extends ConsumerStatefulWidget {
  const SelfieVerificationScreen({super.key});

  @override
  ConsumerState<SelfieVerificationScreen> createState() =>
      _SelfieVerificationScreenState();
}

class _SelfieVerificationScreenState
    extends ConsumerState<SelfieVerificationScreen>
    with WidgetsBindingObserver {
  final NativeSelfieCaptureController _captureController =
      NativeSelfieCaptureController();

  verificationv1.GeoEvidence? _geoEvidence;
  verificationv1.VerificationAttempt? _attempt;
  verificationv1.InitiateSelfieVerificationResponse? _selfieSession;
  NativeSelfieCaptureCapability? _capability;
  String? _recordingFallbackReason;
  StreamSubscription<NativeSelfieCaptureEvent>? _captureEventsSubscription;
  String? _stillImagePath;
  String? _videoPath;
  VideoPlayerController? _previewVideoController;
  bool _previewVideoReady = false;

  _SelfieStage _stage = _SelfieStage.intro;
  PassiveSelfieInstruction _instruction = PassiveSelfieInstruction.positionFace;
  PassiveSelfieFrameSample? _latestSample;
  String? _error;
  String? _deviceId;
  double _uploadProgress = 0;
  bool _isRestarting = false;
  bool _isStoppingRecording = false;
  bool _recordingStartRequested = false;
  bool _fallbackBlinkPrompted = false;
  bool _nativePreviewActive = false;
  AppWakeLockToken? _wakeLockToken;
  int _captureSessionId = 0;
  DateTime? _stableFramingSince;
  DateTime? _invalidRecordingSince;
  DateTime? _recordingStartedAt;
  DateTime? _lastRecordingFrameAt;
  int _captureStartedAt = 0;
  int _captureCompletedAt = 0;
  Timer? _positioningTimer;
  Timer? _recordTimer;

  final List<PassiveSelfieFrameSample> _positioningSamples = [];
  final List<PassiveSelfieFrameSample> _recordingSamples = [];
  final List<_InstructionEvent> _instructionEvents = [];

  bool get _isBusy =>
      _stage == _SelfieStage.preparing ||
      _stage == _SelfieStage.positioning ||
      _stage == _SelfieStage.recording ||
      _stage == _SelfieStage.uploading ||
      _stage == _SelfieStage.processing;

  bool get _isParallelCapture =>
      _recordingFallbackReason == null &&
      _capability?.mode == NativeSelfieCaptureMode.parallelMlkit;

  bool get _usesBackendValidationCapture =>
      _recordingFallbackReason != null ||
      _capability?.mode ==
          NativeSelfieCaptureMode.precheckOnlyBackendValidation;

  String get _submissionCaptureModeWire {
    if (_usesBackendValidationCapture) {
      return NativeSelfieCaptureMode.precheckOnlyBackendValidation.wireValue;
    }
    return _capability?.mode.wireValue ?? 'unknown';
  }

  String? get _submissionFallbackReason {
    final reason = _recordingFallbackReason ?? _capability?.fallbackReason;
    if (_usesBackendValidationCapture &&
        (reason == null || reason.trim().isEmpty)) {
      return 'Backend video validation fallback is active.';
    }
    return reason;
  }

  Duration get _targetRecordingDuration {
    final constraints = _selfieSession?.constraints;
    if (constraints == null) return _defaultTargetRecordingDuration;
    final targetMs = constraints.targetVideoDurationMs;
    if (targetMs <= 0) return _defaultTargetRecordingDuration;
    final minMs = constraints.minVideoDurationMs > 0
        ? constraints.minVideoDurationMs
        : _nativeMinRecordingDuration.inMilliseconds;
    final maxMs = constraints.maxVideoDurationMs > 0
        ? constraints.maxVideoDurationMs
        : _hardMaxRecordingDuration.inMilliseconds;
    final safeMinMs = minMs
        .clamp(
          _nativeMinRecordingDuration.inMilliseconds,
          _hardMaxRecordingDuration.inMilliseconds,
        )
        .toInt();
    final safeMaxMs = maxMs
        .clamp(safeMinMs, _hardMaxRecordingDuration.inMilliseconds)
        .toInt();
    return Duration(milliseconds: targetMs.clamp(safeMinMs, safeMaxMs).toInt());
  }

  int get _targetRecordingSeconds {
    final milliseconds = _targetRecordingDuration.inMilliseconds;
    return ((milliseconds + 999) ~/ 1000)
        .clamp(_nativeMinRecordingDuration.inSeconds, 15)
        .toInt();
  }

  bool get _shouldShowNativePreview =>
      _nativePreviewActive &&
      (_stage == _SelfieStage.positioning ||
          _stage == _SelfieStage.recording ||
          _stage == _SelfieStage.captureIssue);

  bool get _showDebugPreview => kDebugMode;

  Future<void> _enableWakeLock() async {
    if (_wakeLockToken != null) return;
    _wakeLockToken = await AppWakeLock.instance.acquire(
      reason: 'selfie_verification',
    );
  }

  Future<void> _disableWakeLock() async {
    final token = _wakeLockToken;
    if (token == null) return;
    _wakeLockToken = null;
    await token.release();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _captureEventsSubscription = _captureController.events.listen(
      _handleCaptureEvent,
      onError: (_) {
        if (!mounted) return;
        if (_stage == _SelfieStage.positioning ||
            _stage == _SelfieStage.recording ||
            _stage == _SelfieStage.preparing) {
          setState(() {
            _stage = _SelfieStage.captureIssue;
            _error = context.l10n.selfieCouldNotStart;
          });
        }
      },
    );
    unawaited(_enableWakeLock());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _captureSessionId++;
      _positioningTimer?.cancel();
      _recordTimer?.cancel();
      unawaited(_failInterruptedRecording());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_enableWakeLock());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    unawaited(_captureEventsSubscription?.cancel());
    unawaited(_captureController.dispose());
    unawaited(_disableWakeLock());
    disposeVideoControllerSoon(_previewVideoController);
    _captureSessionId++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Iconsax.arrow_left_2_copy,
            color: colors.iconPrimary,
          ),
          onPressed: _isBusy
              ? null
              : () => context.canPop() ? context.pop() : context.go(AppRoutes.account),
        ),
        title: Text(l10n.identitySelfieVerificationTitle),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final maxHeight = constraints.maxHeight;
            final previewSize = (maxHeight * 0.36)
                .clamp(188.0, maxWidth - 64)
                .clamp(188.0, 320.0);
            final compact = maxHeight < 620;
            final verticalGap = compact ? AppSpacing.sm : AppSpacing.lg;

            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePaddingHorizontal,
                AppSpacing.sm,
                AppSpacing.pagePaddingHorizontal,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null)
                    _InlineMessage(
                      icon: Icons.info_outline,
                      color: _stage == _SelfieStage.failed
                          ? colors.error
                          : colors.primary,
                      message: _error!,
                    ),
                  if (_error != null) SizedBox(height: verticalGap),
                  Expanded(
                    child: _buildMainContent(
                      previewSize: previewSize,
                      compact: compact,
                      verticalGap: verticalGap,
                    ),
                  ),
                  SizedBox(height: verticalGap),
                  _buildBottomButton(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMainContent({
    required double previewSize,
    required bool compact,
    required double verticalGap,
  }) {
    final colors = context.colors;
    if (_stage == _SelfieStage.success) {
      return _ResultContent(
        icon: Icons.verified_user_outlined,
        color: colors.success,
        title: context.l10n.selfieVerifiedTitle,
        message: context.l10n.selfieVerifiedMessage,
      );
    }
    if (_stage == _SelfieStage.failed) {
      final message = _attempt?.failureMessage.trim().isNotEmpty == true
          ? _attempt!.failureMessage
          : context.l10n.selfieFailedMessage;
      return _ResultContent(
        icon: Icons.error_outline,
        color: colors.error,
        title: context.l10n.verificationFailedTitle,
        message: message,
      );
    }
    if (_stage == _SelfieStage.preview) {
      return _buildPreviewContent();
    }

    final title = _headlineForStage();
    final helper = _helperForStage();
    return Column(
      children: [
        const Spacer(),
        _CircularNativeCameraPreview(
          controller: _captureController,
          size: previewSize,
          statusColor: _statusColor,
          showCheck: _showFaceReadyCheck,
          showNativePreview: _shouldShowNativePreview,
          showScanning: _stage == _SelfieStage.recording,
        ),
        SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xxl),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w800,
            height: 1.12,
          ),
        ),
        SizedBox(height: verticalGap),
        Text(
          helper,
          textAlign: TextAlign.center,
          maxLines: compact ? 2 : 3,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: colors.textSecondary,
            height: 1.35,
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildPreviewContent() {
    final l10n = context.l10n;
    final colors = context.colors;
    final summary = PassiveSelfieLivenessPolicy.summarize(_recordingSamples);
    final metadata = _previewMetadata(summary);
    final prettyJson = const JsonEncoder.withIndent('  ').convert(metadata);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.selfiePreviewTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.selfiePreviewLocalOnly,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: Container(
                color: Colors.black,
                alignment: Alignment.center,
                child:
                    _previewVideoReady &&
                        _previewVideoController != null &&
                        _previewVideoController!.value.isInitialized
                    ? AspectRatio(
                        aspectRatio: _previewVideoController!.value.aspectRatio,
                        child: VideoPlayer(_previewVideoController!),
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: Container(
              height: 180,
              color: colors.backgroundSecondary,
              alignment: Alignment.center,
              child:
                  _stillImagePath != null && File(_stillImagePath!).existsSync()
                  ? Image.file(
                      File(_stillImagePath!),
                      fit: BoxFit.contain,
                      width: double.infinity,
                    )
                  : Text(
                      l10n.selfieImageNotCaptured,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _PreviewSummaryRow(
            label: l10n.selfiePreviewCaptureMode,
            value: _modeLabel(_capability?.mode),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PreviewSummaryRow(
            label: l10n.selfiePreviewQuality,
            value: _capability?.qualityProfile ?? '-',
          ),
          const SizedBox(height: AppSpacing.sm),
          _PreviewSummaryRow(
            label: l10n.selfiePreviewLocalCheck,
            value: _localCheckLabel(summary),
            color: _localCheckColor(summary),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PreviewSummaryRow(
            label: l10n.selfiePreviewVideoFile,
            value: _fileLabel(_videoPath),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PreviewSummaryRow(
            label: l10n.selfiePreviewStillFile,
            value: _fileLabel(_stillImagePath),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.backgroundSecondary,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.selfiePreviewMetadataTitle,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SelectableText(
                  prettyJson,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    fontFamily: 'monospace',
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    final l10n = context.l10n;
    return switch (_stage) {
      _SelfieStage.intro => VihiButton(
        text: l10n.selfieStartVerification,
        icon: Icons.camera_alt_outlined,
        onPressed: _beginVerification,
      ),
      _SelfieStage.preparing => VihiButton(
        text: l10n.selfiePreparingCamera,
        isLoading: true,
        onPressed: null,
      ),
      _SelfieStage.positioning => VihiButton(
        text: l10n.selfieInstructionPositionFace,
        isLoading: true,
        onPressed: null,
      ),
      _SelfieStage.recording => VihiButton(
        text: l10n.selfieInstructionRecording,
        isLoading: true,
        onPressed: null,
      ),
      _SelfieStage.captureIssue => VihiButton(
        text: l10n.tryAgain,
        icon: Icons.refresh_rounded,
        onPressed: _retryPositioningAfterIssue,
      ),
      _SelfieStage.preview => Row(
        children: [
          Expanded(
            child: VihiButton(
              text: l10n.selfiePreviewRetake,
              icon: Icons.refresh_rounded,
              variant: VihiButtonVariant.outlined,
              onPressed: _retakeLocalCapture,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: VihiButton(
              text: l10n.verifyNow,
              icon: Icons.cloud_upload_outlined,
              onPressed: _uploadAndSubmit,
            ),
          ),
        ],
      ),
      _SelfieStage.uploading => VihiButton(
        text: l10n.selfieUploadingMessage((_uploadProgress * 100).round()),
        isLoading: true,
        onPressed: null,
      ),
      _SelfieStage.processing => VihiButton(
        text: l10n.done,
        onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.account),
      ),
      _SelfieStage.success => VihiButton(
        text: l10n.done,
        onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.account),
      ),
      _SelfieStage.failed => VihiButton(
        text: l10n.tryAgain,
        icon: Icons.refresh_rounded,
        onPressed: _resetToIntro,
      ),
    };
  }

  Color get _statusColor {
    final colors = context.colors;
    if (_stage == _SelfieStage.failed) return colors.error;
    if (_stage == _SelfieStage.success) return colors.success;
    if (_showFaceReadyCheck) return colors.success;
    if (_stage == _SelfieStage.recording && _latestSample != null) {
      return colors.error;
    }
    return colors.primary;
  }

  bool get _showFaceReadyCheck {
    final sample = _latestSample;
    if (_stage == _SelfieStage.positioning) return sample?.acceptable == true;
    if (_stage != _SelfieStage.recording || !_isParallelCapture) return false;
    if (sample == null ||
        !PassiveSelfieLivenessPolicy.isUsableDuringRecording(sample)) {
      return false;
    }
    final lastFrameAt = _lastRecordingFrameAt;
    if (lastFrameAt == null) return false;
    return DateTime.now().difference(lastFrameAt) <= _recordingFrameGapTimeout;
  }

  String _headlineForStage() {
    final l10n = context.l10n;
    if (_stage == _SelfieStage.intro) {
      return l10n.selfieInstructionPositionFace;
    }
    if (_stage == _SelfieStage.preparing) {
      return l10n.selfiePreparingTitle;
    }
    if (_stage == _SelfieStage.uploading) {
      return l10n.selfieStageUploadingSecurely;
    }
    if (_stage == _SelfieStage.processing) {
      return l10n.selfieStageCheckingVideo;
    }
    return _instructionLabel(_instruction);
  }

  String _helperForStage() {
    final l10n = context.l10n;
    return switch (_stage) {
      _SelfieStage.intro => l10n.selfiePassiveIntroHelper,
      _SelfieStage.preparing => l10n.selfiePreparingMessage,
      _SelfieStage.positioning => l10n.selfiePassivePositioningHelper,
      _SelfieStage.recording =>
        _isParallelCapture
            ? l10n.selfiePassiveRecordingHelper
            : l10n.selfieBackendOnlyRecordingHelper,
      _SelfieStage.captureIssue => l10n.selfiePassivePositioningHelper,
      _SelfieStage.preview => l10n.selfiePreviewHelper,
      _SelfieStage.uploading => l10n.selfieUploadingHelper,
      _SelfieStage.processing => l10n.selfieProcessingAsyncMessage,
      _SelfieStage.success => l10n.selfieVerifiedMessage,
      _SelfieStage.failed => l10n.selfieFailedMessage,
    };
  }

  String _instructionLabel(PassiveSelfieInstruction instruction) {
    final l10n = context.l10n;
    return switch (instruction) {
      PassiveSelfieInstruction.positionFace =>
        l10n.selfieInstructionPositionFace,
      PassiveSelfieInstruction.moveCloser => l10n.selfieInstructionMoveCloser,
      PassiveSelfieInstruction.moveFarther => l10n.selfieInstructionMoveFarther,
      PassiveSelfieInstruction.centerFace => l10n.selfieInstructionCenterFace,
      PassiveSelfieInstruction.lookStraight =>
        l10n.selfieInstructionLookStraight,
      PassiveSelfieInstruction.holdStill => l10n.selfieInstructionHoldStill,
      PassiveSelfieInstruction.blinkOnce => l10n.selfieInstructionBlinkOnce,
      PassiveSelfieInstruction.recording => l10n.selfieInstructionRecording,
    };
  }

  Future<void> _beginVerification() async {
    final l10n = context.l10n;
    final cameraPermissionRequired = l10n.selfieCameraPermissionRequired;
    final couldNotStart = l10n.selfieCouldNotStart;
    setState(() {
      _stage = _SelfieStage.preparing;
      _error = null;
      _attempt = null;
      _selfieSession = null;
      _recordingFallbackReason = null;
      _uploadProgress = 0;
    });

    try {
      final cameraOutcome = await PermissionService.requestPermission(
        context,
        kind: AppPermissionKind.camera,
        deniedRationale: PermissionService.defaultDeniedRationale(
          context,
          AppPermissionKind.camera,
        ),
      );
      if (!mounted) return;
      if (cameraOutcome != PermissionRequestOutcome.granted) {
        throw StateError(cameraPermissionRequired);
      }

      _geoEvidence = await _captureGeoEvidence();
      final deviceMetadata = await ref.read(appDeviceMetadataProvider).load();
      _deviceId = deviceMetadata.installDeviceId;
      await _waitForNativePreview(couldNotStart);
      if (!mounted) return;
      final capability = await _captureController.initialize();
      if (capability.mode == NativeSelfieCaptureMode.unsupported) {
        throw StateError(l10n.selfieNoCameraAvailable);
      }
      _capability = capability;
      if (!mounted) return;
      await _startPositioning();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _SelfieStage.intro;
        _error = localizeVerificationError(
          l10n,
          _cleanError(e),
          fallback: couldNotStart,
        );
        _nativePreviewActive = false;
      });
    }
  }

  Future<verificationv1.GeoEvidence> _captureGeoEvidence() async {
    final l10n = context.l10n;
    final verificationCancelled = l10n.verificationCancelled;
    final locationPermissionRequired = l10n.selfieLocationPermissionRequired;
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

  Future<void> _waitForNativePreview(String failureMessage) {
    return _captureController.ready.timeout(
      _nativePreviewReadyTimeout,
      onTimeout: () => throw StateError(failureMessage),
    );
  }

  Future<void> _startPositioning({String? message}) async {
    final sessionId = ++_captureSessionId;
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    _positioningSamples.clear();
    _recordingSamples.clear();
    _instructionEvents.clear();
    _latestSample = null;
    _stableFramingSince = null;
    _invalidRecordingSince = null;
    _recordingStartedAt = null;
    _lastRecordingFrameAt = null;
    _recordingStartRequested = false;
    _recordingFallbackReason = null;
    _fallbackBlinkPrompted = false;
    _setInstruction(PassiveSelfieInstruction.positionFace, force: true);

    await _captureController.startPreview();
    await _captureController.startPrecheck();
    _nativePreviewActive = true;
    if (mounted) {
      setState(() {
        _stage = _SelfieStage.positioning;
        _error = message;
      });
    }
    _positioningTimer = Timer(_positioningTimeout, () {
      if (!mounted ||
          _stage != _SelfieStage.positioning ||
          sessionId != _captureSessionId) {
        return;
      }
      unawaited(_pauseCaptureForRetry(context.l10n.selfiePositioningTimedOut));
    });
  }

  void _handleCaptureEvent(NativeSelfieCaptureEvent event) {
    if (!mounted) return;
    switch (event.type) {
      case NativeSelfieCaptureEventType.capability:
      case NativeSelfieCaptureEventType.captureModeChanged:
        final capability = event.capability;
        if (capability == null) return;
        setState(() => _capability = capability);
      case NativeSelfieCaptureEventType.frameTelemetry:
        final telemetry = event.telemetry;
        if (telemetry == null) return;
        final sample = _sampleFromNativeTelemetry(telemetry);
        _latestSample = sample;
        if (telemetry.phase == 'recording') {
          _handleRecordingSample(sample, DateTime.now());
        } else if (_stage == _SelfieStage.positioning) {
          unawaited(_handlePositioningSample(sample, DateTime.now()));
        }
      case NativeSelfieCaptureEventType.recordingStarted:
        _handleRecordingStarted();
      case NativeSelfieCaptureEventType.recordingCompleted:
        final result = event.recordingResult;
        if (result != null) {
          unawaited(_handleRecordingCompleted(result));
        }
      case NativeSelfieCaptureEventType.recordingFailed:
        unawaited(
          _pauseCaptureForRetry(
            event.message?.trim().isNotEmpty == true
                ? event.message!
                : context.l10n.selfieCouldNotStart,
          ),
        );
      case NativeSelfieCaptureEventType.error:
        unawaited(
          _pauseCaptureForRetry(
            event.message?.trim().isNotEmpty == true
                ? event.message!
                : context.l10n.selfieCouldNotStart,
          ),
        );
    }
  }

  Future<void> _handlePositioningSample(
    PassiveSelfieFrameSample sample,
    DateTime now,
  ) async {
    if (_stage != _SelfieStage.positioning ||
        _isRestarting ||
        _recordingStartRequested) {
      return;
    }
    _positioningSamples.add(sample);
    final nextInstruction = PassiveSelfieLivenessPolicy.instructionFor(
      sample,
      needsBlink: false,
      isRecording: false,
    );
    _setInstruction(nextInstruction);

    if (sample.faceCount > 1) {
      await _pauseCaptureForRetry(context.l10n.selfieMultipleFacesRestart);
      return;
    }

    if (sample.acceptable) {
      _stableFramingSince ??= now;
      if (now.difference(_stableFramingSince!) >= _stableFramingRequired) {
        await _beginNativeRecording();
      }
    } else {
      _stableFramingSince = null;
    }

    if (mounted) setState(() {});
  }

  void _handleRecordingStarted() {
    if (!mounted || _stage != _SelfieStage.positioning) return;
    _recordingStartedAt = DateTime.now();
    _lastRecordingFrameAt = _isParallelCapture ? null : DateTime.now();
    _captureStartedAt = _unixSeconds();
    _invalidRecordingSince = null;
    _fallbackBlinkPrompted = false;
    _setInstruction(PassiveSelfieInstruction.recording, force: true);
    setState(() {
      _stage = _SelfieStage.recording;
      _error = null;
    });
  }

  void _handleRecordingSample(PassiveSelfieFrameSample sample, DateTime now) {
    if (_stage != _SelfieStage.recording ||
        _isStoppingRecording ||
        !_isParallelCapture) {
      return;
    }
    _lastRecordingFrameAt = now;
    _recordingSamples.add(sample);
    final summary = PassiveSelfieLivenessPolicy.summarize(_recordingSamples);
    final elapsed = now.difference(_recordingStartedAt ?? now);
    final needsBlink =
        elapsed >= _blinkFallbackAfter && !summary.hasPassiveEvidence;
    if (needsBlink) _fallbackBlinkPrompted = true;
    _setInstruction(
      PassiveSelfieLivenessPolicy.instructionFor(
        sample,
        needsBlink: needsBlink,
        isRecording: true,
      ),
    );

    final warmupElapsed = elapsed >= _recordingWarmupTolerance;
    final enoughSamplesForGuard =
        _recordingSamples.length >= _minRecordingGuardSamples;
    final invalid =
        warmupElapsed &&
        enoughSamplesForGuard &&
        !PassiveSelfieLivenessPolicy.isUsableDuringRecording(sample);
    if (invalid) {
      _invalidRecordingSince ??= now;
      if (now.difference(_invalidRecordingSince!) >= _frameLossTolerance) {
        final message = sample.faceCount > 1
            ? context.l10n.selfieMultipleFacesRestart
            : context.l10n.selfieFramingLostRestart;
        unawaited(_pauseCaptureForRetry(message));
      }
    } else {
      _invalidRecordingSince = null;
    }

    if (mounted) setState(() {});
  }

  Future<void> _beginNativeRecording() async {
    if (_stage != _SelfieStage.positioning || _recordingStartRequested) return;
    final couldNotStart = context.l10n.selfieCouldNotStart;
    _recordingStartRequested = true;
    try {
      await _initiateSelfieSession();
    } catch (_) {
      _recordingStartRequested = false;
      await _pauseCaptureForRetry(couldNotStart);
      return;
    }
    _positioningTimer?.cancel();
    _recordingSamples.clear();
    _recordingFallbackReason = null;
    _recordingStartedAt = DateTime.now();
    _lastRecordingFrameAt = _isParallelCapture ? null : DateTime.now();
    _captureStartedAt = _unixSeconds();
    _invalidRecordingSince = null;
    _fallbackBlinkPrompted = false;
    _setInstruction(PassiveSelfieInstruction.recording, force: true);
    setState(() {
      _stage = _SelfieStage.recording;
      _error = null;
    });

    try {
      await _captureController.startRecording(
        durationSeconds: _targetRecordingSeconds,
      );
    } catch (_) {
      _recordingStartRequested = false;
      await _pauseCaptureForRetry(couldNotStart);
      return;
    }

    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      final startedAt = _recordingStartedAt;
      if (!mounted || startedAt == null || _stage != _SelfieStage.recording) {
        return;
      }
      final now = DateTime.now();
      final elapsed = now.difference(startedAt);
      final lastFrameAt = _lastRecordingFrameAt;
      if (_isParallelCapture &&
          _recordingSamples.isEmpty &&
          elapsed >= _recordingWarmupTolerance + _recordingFrameGapTimeout) {
        if (_switchRecordingToBackendValidationFallback()) return;
        unawaited(_pauseCaptureForRetry(context.l10n.selfieFramingLostRestart));
        return;
      }
      if (_isParallelCapture &&
          lastFrameAt != null &&
          elapsed >= _recordingWarmupTolerance &&
          now.difference(lastFrameAt) >= _recordingFrameGapTimeout) {
        if (_switchRecordingToBackendValidationFallback()) return;
        unawaited(_pauseCaptureForRetry(context.l10n.selfieFramingLostRestart));
        return;
      }
      if (elapsed >= _hardMaxRecordingDuration) {
        unawaited(_stopNativeRecording());
      }
    });
  }

  Future<void> _handleRecordingCompleted(
    NativeSelfieRecordingResult result,
  ) async {
    if (!mounted || _stage != _SelfieStage.recording || _isStoppingRecording) {
      return;
    }
    _isStoppingRecording = true;
    _recordTimer?.cancel();
    _capability = result.capability;
    _videoPath = result.videoPath;
    _stillImagePath = result.stillPath;
    _captureStartedAt = result.startedAtUnix > 0
        ? result.startedAtUnix
        : _captureStartedAt;
    _captureCompletedAt = result.completedAtUnix > 0
        ? result.completedAtUnix
        : _unixSeconds();
    try {
      if (_showDebugPreview) {
        await _openLocalPreview();
      } else if (_shouldAutoSubmitCapture()) {
        await _uploadAndSubmit();
      } else {
        await _showLocalCaptureFailure();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _SelfieStage.failed;
        _error = localizeVerificationError(
          context.l10n,
          _cleanError(e),
          fallback: context.l10n.selfieFailedMessage,
        );
      });
    } finally {
      _isStoppingRecording = false;
      _recordingStartRequested = false;
    }
  }

  bool _shouldAutoSubmitCapture() {
    final videoPath = _videoPath;
    if (videoPath == null || videoPath.isEmpty) return false;
    if (_usesBackendValidationCapture) {
      return _hasFallbackPrecheckEvidence();
    }
    if (_recordingSamples.isEmpty) return false;
    return PassiveSelfieLivenessPolicy.summarize(_recordingSamples).isLocalPass;
  }

  bool _switchRecordingToBackendValidationFallback() {
    if (!_hasFallbackPrecheckEvidence()) return false;
    if (_recordingFallbackReason == null) {
      setState(() {
        _recordingFallbackReason =
            'ML Kit recording telemetry stalled; using backend video validation.';
      });
    }
    return true;
  }

  bool _hasFallbackPrecheckEvidence() {
    final summary = PassiveSelfieLivenessPolicy.summarize(_positioningSamples);
    return summary.sampleCount >= _minFallbackPrecheckSamples &&
        summary.oneFaceRatio >= _minFallbackPrecheckOneFaceRatio &&
        summary.acceptableFrameRatio >= _minFallbackPrecheckAcceptableRatio;
  }

  Future<void> _showLocalCaptureFailure() async {
    try {
      await _captureController.stopRecording().timeout(_nativeStopTimeout);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _stage = _SelfieStage.failed;
      _error = context.l10n.selfiePassiveCheckFailed;
    });
  }

  Future<void> _stopNativeRecording() async {
    if (_isStoppingRecording) return;
    try {
      await _captureController.stopRecording().timeout(_nativeStopTimeout);
    } catch (_) {}
  }

  Future<void> _openLocalPreview() async {
    final videoPath = _videoPath;
    if (videoPath == null || videoPath.isEmpty) {
      throw StateError(context.l10n.selfieVideoNotRecorded);
    }
    final previous = _previewVideoController;
    _previewVideoController = null;
    _previewVideoReady = false;
    disposeVideoControllerSoon(previous);

    final next = createFileVideoController(
      File(videoPath),
      videoPlayerOptions: VideoPlayerOptions(
        mixWithOthers: true,
        allowBackgroundPlayback: false,
      ),
    );
    final configured = await configureVideoController(
      next,
      looping: true,
      autoplay: true,
    );
    if (!configured) {
      await disposeVideoController(next, pauseFirst: false);
      return;
    }
    if (!mounted) {
      await disposeVideoController(next, pauseFirst: false);
      return;
    }
    setState(() {
      _previewVideoController = next;
      _previewVideoReady = true;
      _stage = _SelfieStage.preview;
      _error = null;
    });
  }

  Future<void> _pauseCaptureForRetry(String message) async {
    if (_stage == _SelfieStage.captureIssue ||
        _stage == _SelfieStage.preview ||
        _stage == _SelfieStage.success ||
        _stage == _SelfieStage.failed) {
      return;
    }
    _captureSessionId++;
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    _isStoppingRecording = false;
    _recordingStartRequested = false;
    _stableFramingSince = null;
    _invalidRecordingSince = null;
    _lastRecordingFrameAt = null;
    _latestSample = null;
    _nativePreviewActive = false;
    _setInstruction(PassiveSelfieInstruction.positionFace, force: true);
    try {
      await _captureController.stopRecording().timeout(_nativeStopTimeout);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _stage = _SelfieStage.captureIssue;
      _error = message;
    });
  }

  Future<void> _retryPositioningAfterIssue() async {
    await _restartFreshCapture();
  }

  Future<void> _retakeLocalCapture() async {
    await _restartFreshCapture(disposePreview: true);
  }

  Future<void> _restartFreshCapture({bool disposePreview = false}) async {
    if (_isRestarting) return;
    final couldNotStart = context.l10n.selfieCouldNotStart;
    _isRestarting = true;
    _captureSessionId++;
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    _isStoppingRecording = false;
    _recordingStartRequested = false;
    _nativePreviewActive = false;
    final previous = _previewVideoController;
    if (disposePreview) {
      _previewVideoController = null;
      _previewVideoReady = false;
      disposeVideoControllerSoon(previous);
    }
    if (mounted) {
      setState(() {
        _stage = _SelfieStage.preparing;
        _error = null;
      });
    }
    try {
      await _captureController.stopRecording().timeout(_nativeStopTimeout);
    } catch (_) {}
    try {
      await _waitForNativePreview(couldNotStart);
      if (!mounted) return;
      final capability = await _captureController.initialize();
      _capability = capability;
      if (!mounted) return;
      await _startPositioning();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _SelfieStage.failed;
        _error = localizeVerificationError(
          context.l10n,
          _cleanError(e),
          fallback: context.l10n.selfieCouldNotStart,
        );
      });
    } finally {
      _isRestarting = false;
    }
  }

  Future<void> _failInterruptedRecording() async {
    final recordingInterrupted = context.l10n.selfieRecordingInterrupted;
    if (_stage == _SelfieStage.positioning ||
        _stage == _SelfieStage.recording) {
      try {
        await _captureController.stopRecording().timeout(_nativeStopTimeout);
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _stage = _SelfieStage.failed;
        _error = recordingInterrupted;
      });
    }
  }

  Future<verificationv1.InitiateSelfieVerificationResponse>
  _initiateSelfieSession() async {
    final l10n = context.l10n;
    final geoEvidence = _geoEvidence;
    if (geoEvidence == null) {
      throw StateError(l10n.selfieLocationPermissionRequired);
    }
    final cached = _selfieSession;
    if (cached != null) return cached;
    final request = verificationv1.InitiateSelfieVerificationRequest(
      clientRequestId: const Uuid().v4(),
      consent: verificationv1.ConsentEvidence(
        consentVersion: _selfieConsentVersion,
        consentTextHash: _consentHash(l10n.selfieConsentText),
        consentedAt: Int64(_unixSeconds()),
        explicitConsent: true,
      ),
      geoEvidence: geoEvidence,
      deviceId: _deviceId ?? '',
    );
    final result = await ref
        .read(verificationRepositoryProvider)
        .initiateSelfieVerification(request);
    if (!result.isSuccess || result.data == null) {
      throw StateError(
        localizeVerificationError(
          l10n,
          result.error,
          fallback: l10n.selfieCouldNotStart,
        ),
      );
    }
    _selfieSession = result.data!;
    _attempt = result.data!.attempt;
    return result.data!;
  }

  Future<void> _uploadAndSubmit() async {
    final l10n = context.l10n;
    final videoUploadTargetMissing = l10n.selfieVideoUploadTargetMissing;
    final imageUploadTargetMissing = l10n.selfieImageUploadTargetMissing;
    final imageUploadFailed = l10n.selfieImageUploadFailed;
    final videoUploadFailed = l10n.selfieVideoUploadFailed;
    final couldNotSubmit = l10n.selfieCouldNotSubmit;
    final videoPath = _videoPath;
    final imagePath = _stillImagePath;
    final geoEvidence = _geoEvidence;
    if (videoPath == null || videoPath.isEmpty) {
      throw StateError(l10n.selfieVideoNotRecorded);
    }
    if (imagePath == null || imagePath.isEmpty) {
      throw StateError(l10n.selfieImageNotCaptured);
    }
    if (geoEvidence == null) {
      throw StateError(l10n.selfieLocationPermissionRequired);
    }

    setState(() {
      _stage = _SelfieStage.uploading;
      _uploadProgress = 0;
    });

    final session = await _initiateSelfieSession();
    final repo = ref.read(verificationRepositoryProvider);
    final uploadedArtifacts = <verificationv1.UploadedVerificationArtifact>[];
    final imageUpload = _uploadFor(
      session.uploads,
      verificationv1
          .VerificationArtifactType
          .VERIFICATION_ARTIFACT_TYPE_SELFIE_IMAGE,
    );
    final videoUpload = _uploadFor(
      session.uploads,
      verificationv1
          .VerificationArtifactType
          .VERIFICATION_ARTIFACT_TYPE_SELFIE_VIDEO,
    );
    if (imageUpload == null) throw StateError(imageUploadTargetMissing);
    if (videoUpload == null) throw StateError(videoUploadTargetMissing);

    final imageResult = await repo.uploadVerificationArtifact(
      file: File(imagePath),
      upload: imageUpload,
      geoEvidence: geoEvidence,
      onProgress: (progress) {
        if (mounted) setState(() => _uploadProgress = progress * 0.35);
      },
    );
    if (!imageResult.isSuccess || imageResult.data == null) {
      throw StateError(
        localizeVerificationError(
          l10n,
          imageResult.error,
          fallback: imageUploadFailed,
        ),
      );
    }
    uploadedArtifacts.add(imageResult.data!);

    final videoResult = await repo.uploadVerificationArtifact(
      file: File(videoPath),
      upload: videoUpload,
      geoEvidence: geoEvidence,
      onProgress: (progress) {
        if (mounted) setState(() => _uploadProgress = 0.35 + progress * 0.65);
      },
    );
    if (!videoResult.isSuccess || videoResult.data == null) {
      throw StateError(
        localizeVerificationError(
          l10n,
          videoResult.error,
          fallback: videoUploadFailed,
        ),
      );
    }
    uploadedArtifacts.add(videoResult.data!);

    final submitResult = await repo.submitSelfieVerification(
      verificationv1.SubmitSelfieVerificationRequest(
        attemptId: session.attempt.id,
        artifacts: uploadedArtifacts,
        mlKitTelemetryJson: jsonEncode(_buildSubmissionTelemetry()),
        clientCaptureStartedAt: Int64(_captureStartedAt),
        clientCaptureCompletedAt: Int64(_captureCompletedAt),
      ),
    );
    if (!submitResult.isSuccess || submitResult.data == null) {
      throw StateError(
        localizeVerificationError(
          l10n,
          submitResult.error,
          fallback: couldNotSubmit,
        ),
      );
    }

    _attempt = submitResult.data!.attempt;
    await ref.read(identityVerificationProvider.notifier).refresh();
    if (!mounted) return;
    setState(() {
      _stage = _SelfieStage.processing;
      _error = null;
    });
    // Selfie validation finishes asynchronously server-side. Poll the summary
    // and show the real verified/failed result instead of leaving the user on a
    // perpetual "processing" screen. (The journey hub also polls, so leaving
    // early via "Done" still surfaces the outcome there.)
    unawaited(_waitForSelfieDecision());
  }

  /// Polls the verification summary (~48s) while the selfie is processing and
  /// transitions to success/failed. Bails out if the stage changes (user tapped
  /// "Done"/"Try again") or the widget unmounts.
  Future<void> _waitForSelfieDecision() async {
    for (var i = 0; i < 24; i++) {
      if (i > 0) {
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      if (!mounted || _stage != _SelfieStage.processing) return;
      await ref.read(identityVerificationProvider.notifier).refresh();
      if (!mounted || _stage != _SelfieStage.processing) return;
      final v = ref.read(identityVerificationProvider);
      if (v.selfieVerified) {
        setState(() => _stage = _SelfieStage.success);
        return;
      }
      if (v.selfieFailed) {
        setState(() => _stage = _SelfieStage.failed);
        return;
      }
    }
    // Still processing after the poll window — leave on the processing screen;
    // the journey hub continues polling and reflects the result.
  }

  verificationv1.VerificationArtifactUpload? _uploadFor(
    List<verificationv1.VerificationArtifactUpload> uploads,
    verificationv1.VerificationArtifactType type,
  ) {
    for (final upload in uploads) {
      if (upload.artifactType == type) return upload;
    }
    return null;
  }

  PassiveSelfieFrameSample _sampleFromNativeTelemetry(
    NativeSelfieFrameTelemetry telemetry,
  ) {
    return PassiveSelfieFrameSample(
      tMs: telemetry.tMs < 0 ? 0 : telemetry.tMs,
      faceCount: telemetry.faceCount,
      faceWidthRatio: telemetry.faceWidthRatio,
      centerOffsetX: telemetry.centerOffsetX,
      centerOffsetY: telemetry.centerOffsetY,
      yaw: telemetry.yaw,
      pitch: telemetry.pitch,
      roll: telemetry.roll,
      leftEyeOpenProbability: telemetry.leftEyeOpenProbability,
      rightEyeOpenProbability: telemetry.rightEyeOpenProbability,
    );
  }

  void _setInstruction(
    PassiveSelfieInstruction instruction, {
    bool force = false,
  }) {
    if (!force && _instruction == instruction) return;
    _instruction = instruction;
    final startedAt = _recordingStartedAt;
    final tMs = startedAt == null
        ? 0
        : DateTime.now().difference(startedAt).inMilliseconds.clamp(0, 999999);
    _instructionEvents.add(
      _InstructionEvent(tMs: tMs, instruction: instruction),
    );
  }

  Map<String, Object?> _buildSubmissionTelemetry() {
    final recordingSummary = PassiveSelfieLivenessPolicy.summarize(
      _recordingSamples,
    );
    final precheckSummary = PassiveSelfieLivenessPolicy.summarize(
      _positioningSamples,
    );
    final capability = _capability;
    return <String, Object?>{
      'capture_profile_version': _captureProfileVersion,
      'liveness_mode': _livenessMode,
      'provider': 'native_selfie_capture',
      'device_id_present': (_deviceId ?? '').isNotEmpty,
      'capture_mode': _submissionCaptureModeWire,
      'capture_quality_profile': capability?.qualityProfile ?? 'unknown',
      'parallel_mlkit_supported':
          _submissionCaptureModeWire ==
          NativeSelfieCaptureMode.parallelMlkit.wireValue,
      'detector_provider': capability?.detectorProvider ?? 'unknown',
      'fallback_reason': _submissionFallbackReason,
      'capture': <String, Object?>{
        'started_at_unix': _captureStartedAt,
        'completed_at_unix': _captureCompletedAt,
        'target_duration_ms': _targetRecordingDuration.inMilliseconds,
        'max_duration_ms': _hardMaxRecordingDuration.inMilliseconds,
        'fallback_blink_prompted': _fallbackBlinkPrompted,
      },
      'summary': recordingSummary.sampleCount > 0
          ? recordingSummary.toJson()
          : precheckSummary.toJson(),
      'precheck': <String, Object?>{
        'sample_count': _positioningSamples.length,
        'summary': precheckSummary.toJson(),
        'samples': _sampledTelemetry(_positioningSamples, limit: 30),
      },
      'recording': <String, Object?>{
        'sample_count': _recordingSamples.length,
        'summary': recordingSummary.toJson(),
        'samples': _sampledTelemetry(_recordingSamples, limit: 60),
      },
      'instruction_events': _instructionEvents
          .map((event) => event.toJson())
          .toList(growable: false),
    };
  }

  Map<String, Object?> _previewMetadata(PassiveSelfieCaptureSummary summary) {
    final video = _videoPath == null ? null : File(_videoPath!);
    final image = _stillImagePath == null ? null : File(_stillImagePath!);
    return <String, Object?>{
      'debug_preview': true,
      'capture_profile_version': _captureProfileVersion,
      'liveness_mode': _livenessMode,
      'capture_mode': _submissionCaptureModeWire,
      'capture_quality_profile': _capability?.qualityProfile ?? 'unknown',
      'parallel_mlkit_supported':
          _submissionCaptureModeWire ==
          NativeSelfieCaptureMode.parallelMlkit.wireValue,
      'detector_provider': _capability?.detectorProvider ?? 'unknown',
      'fallback_reason': _submissionFallbackReason,
      'capture': <String, Object?>{
        'started_at_unix': _captureStartedAt,
        'completed_at_unix': _captureCompletedAt,
        'duration_seconds': _captureCompletedAt > _captureStartedAt
            ? _captureCompletedAt - _captureStartedAt
            : 0,
        'target_duration_ms': _targetRecordingDuration.inMilliseconds,
        'max_duration_ms': _hardMaxRecordingDuration.inMilliseconds,
        'fallback_blink_prompted': _fallbackBlinkPrompted,
      },
      'summary': summary.toJson(),
      'samples': <String, Object?>{
        'precheck_count': _positioningSamples.length,
        'recording_count': _recordingSamples.length,
        'instruction_event_count': _instructionEvents.length,
      },
      'files': <String, Object?>{
        'video_path': video?.path,
        'video_bytes': video?.existsSync() == true ? video!.lengthSync() : null,
        'still_path': image?.path,
        'still_bytes': image?.existsSync() == true ? image!.lengthSync() : null,
      },
      'ml_kit_telemetry_json': _buildSubmissionTelemetry(),
    };
  }

  List<Map<String, Object?>> _sampledTelemetry(
    List<PassiveSelfieFrameSample> samples, {
    required int limit,
  }) {
    if (samples.length <= limit) {
      return samples
          .map((sample) => sample.toJson(_instruction))
          .toList(growable: false);
    }
    final step = (samples.length / limit).ceil();
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < samples.length; i += step) {
      out.add(samples[i].toJson(_instruction));
    }
    return out;
  }

  void _resetToIntro() {
    _captureSessionId++;
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    final previous = _previewVideoController;
    _previewVideoController = null;
    disposeVideoControllerSoon(previous);
    unawaited(_captureController.stopRecording());
    setState(() {
      _stage = _SelfieStage.intro;
      _instruction = PassiveSelfieInstruction.positionFace;
      _error = null;
      _attempt = null;
      _uploadProgress = 0;
      _stillImagePath = null;
      _videoPath = null;
      _previewVideoReady = false;
      _latestSample = null;
      _lastRecordingFrameAt = null;
      _recordingStartRequested = false;
      _positioningSamples.clear();
      _recordingSamples.clear();
      _instructionEvents.clear();
    });
  }

  String _modeLabel(NativeSelfieCaptureMode? mode) {
    final l10n = context.l10n;
    return switch (mode) {
      NativeSelfieCaptureMode.parallelMlkit => l10n.selfieCaptureModeParallel,
      NativeSelfieCaptureMode.precheckOnlyBackendValidation =>
        l10n.selfieCaptureModeBackendOnly,
      NativeSelfieCaptureMode.unsupported => l10n.selfieCaptureModeUnsupported,
      null => '-',
    };
  }

  String _localCheckLabel(PassiveSelfieCaptureSummary summary) {
    final l10n = context.l10n;
    if (!_isParallelCapture || _recordingSamples.isEmpty) {
      return l10n.selfieLocalCheckNeedsServer;
    }
    return summary.isLocalPass
        ? l10n.selfieLocalCheckPassed
        : l10n.selfieLocalCheckNeedsServer;
  }

  Color _localCheckColor(PassiveSelfieCaptureSummary summary) {
    final colors = context.colors;
    if (!_isParallelCapture || _recordingSamples.isEmpty) {
      return colors.textSecondary;
    }
    return summary.isLocalPass ? colors.success : colors.warning;
  }

  String _fileLabel(String? path) {
    if (path == null || path.isEmpty) return '-';
    final segments = path.split(Platform.pathSeparator);
    return segments.isEmpty ? path : segments.last;
  }

  int _unixSeconds() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  String _consentHash(String consentText) =>
      sha256.convert(utf8.encode(consentText)).toString();

  String _cleanError(Object error) {
    final value = error.toString();
    return value.startsWith('Bad state: ')
        ? value.substring('Bad state: '.length)
        : value;
  }
}

class _InstructionEvent {
  const _InstructionEvent({required this.tMs, required this.instruction});

  final int tMs;
  final PassiveSelfieInstruction instruction;

  Map<String, Object?> toJson() {
    return <String, Object?>{'t_ms': tMs, 'instruction': instruction.name};
  }
}

class _CircularNativeCameraPreview extends StatelessWidget {
  const _CircularNativeCameraPreview({
    required this.controller,
    required this.size,
    required this.statusColor,
    required this.showCheck,
    required this.showNativePreview,
    required this.showScanning,
  });

  final NativeSelfieCaptureController controller;
  final double size;
  final Color statusColor;
  final bool showCheck;
  final bool showNativePreview;
  final bool showScanning;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.bg,
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.08),
                  blurRadius: 28,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
          ),
          ClipOval(
            child: SizedBox(
              width: size - 10,
              height: size - 10,
              child: ColoredBox(
                color: colors.bg,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NativeSelfieCapturePreview(controller: controller),
                    IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: showNativePreview ? 0 : 1,
                        duration: const Duration(milliseconds: 180),
                        child: const _SelfiePreviewPlaceholder(),
                      ),
                    ),
                    if (showScanning) const _ScanningOverlay(),
                  ],
                ),
              ),
            ),
          ),
          CustomPaint(
            size: Size.square(size * 0.98),
            painter: _FaceGuidePainter(color: statusColor),
          ),
          Positioned(
            top: size * 0.14,
            right: size * 0.16,
            child: AnimatedScale(
              scale: showCheck ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: colors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelfiePreviewPlaceholder extends StatelessWidget {
  const _SelfiePreviewPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.bg,
      child: Image.asset(
        _selfiePlaceholderAsset,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              Icons.face_retouching_natural_outlined,
              size: 56,
              color: context.colors.textSecondary.withValues(alpha: 0.28),
            ),
          );
        },
      ),
    );
  }
}

class _ScanningOverlay extends StatefulWidget {
  const _ScanningOverlay();

  @override
  State<_ScanningOverlay> createState() => _ScanningOverlayState();
}

class _ScanningOverlayState extends State<_ScanningOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _ScanningPainter(progress: _controller.value),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ScanningPainter extends CustomPainter {
  const _ScanningPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * (0.16 + progress * 0.68);
    final rect = Rect.fromLTWH(0, y - 22, size.width, 44);
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00FF6A2F), Color(0x66FF6A2F), Color(0x00FF6A2F)],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
    final linePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.50)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(size.width * 0.16, y),
      Offset(size.width * 0.84, y),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanningPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _FaceGuidePainter extends CustomPainter {
  const _FaceGuidePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.92,
      height: size.height * 0.92,
    );
    _drawDashedOval(canvas, rect, paint);
  }

  void _drawDashedOval(Canvas canvas, Rect rect, Paint paint) {
    const segments = 56;
    const visible = 0.56;
    for (var i = 0; i < segments; i++) {
      final start = i / segments * 360;
      canvas.drawArc(
        rect,
        start * 3.141592653589793 / 180,
        (360 / segments * visible) * 3.141592653589793 / 180,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FaceGuidePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ResultContent extends StatelessWidget {
  const _ResultContent({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 64),
        const SizedBox(height: AppSpacing.xl),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: colors.textSecondary,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _PreviewSummaryRow extends StatelessWidget {
  const _PreviewSummaryRow({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final valueColor = color ?? colors.textPrimary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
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
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
