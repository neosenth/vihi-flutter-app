import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:crypto/crypto.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/device/app_device_metadata.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/safe_camera_controller_disposal.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../data/repositories/verification_repository.dart';
import '../providers/identity_verification_provider.dart';
import '../utils/passive_selfie_liveness.dart';
import '../utils/verification_error_messages.dart';

const String _selfieConsentVersion = 'selfie-passive-mlkit-v2';
const String _captureProfileVersion = 'selfie-passive-mlkit-v2';
const String _livenessMode = 'passive_mlkit';
const Duration _stableFramingRequired = Duration(milliseconds: 800);
const Duration _positioningTimeout = Duration(seconds: 25);
const Duration _frameLossTolerance = Duration(milliseconds: 700);
const Duration _targetRecordingDuration = Duration(seconds: 5);
const Duration _hardMaxRecordingDuration = Duration(seconds: 7);
const Duration _blinkFallbackAfter = Duration(seconds: 3);
const Duration _frameAnalysisThrottle = Duration(milliseconds: 180);

const Map<DeviceOrientation, int> _deviceOrientationDegrees = {
  DeviceOrientation.portraitUp: 0,
  DeviceOrientation.landscapeLeft: 90,
  DeviceOrientation.portraitDown: 180,
  DeviceOrientation.landscapeRight: 270,
};

enum _SelfieStage {
  intro,
  preparing,
  positioning,
  recording,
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
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableLandmarks: true,
      enableTracking: true,
      performanceMode: FaceDetectorMode.accurate,
      minFaceSize: 0.18,
    ),
  );

  CameraController? _controller;
  CameraDescription? _cameraDescription;
  verificationv1.GeoEvidence? _geoEvidence;
  verificationv1.VerificationAttempt? _attempt;
  XFile? _stillImage;
  XFile? _video;

  _SelfieStage _stage = _SelfieStage.intro;
  PassiveSelfieInstruction _instruction = PassiveSelfieInstruction.positionFace;
  PassiveSelfieFrameSample? _latestSample;
  String? _error;
  String? _deviceId;
  int _pollCount = 0;
  double _uploadProgress = 0;
  bool _isProcessingFrame = false;
  bool _isRestarting = false;
  bool _isStoppingRecording = false;
  bool _fallbackBlinkPrompted = false;
  DateTime? _stableFramingSince;
  DateTime? _lastFrameAnalyzedAt;
  DateTime? _invalidRecordingSince;
  DateTime? _positioningStartedAt;
  DateTime? _recordingStartedAt;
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

  bool get _cameraReady =>
      _controller != null && _controller!.value.isInitialized;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _positioningTimer?.cancel();
      _recordTimer?.cancel();
      unawaited(_failInterruptedRecording());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    _faceDetector.close();
    final controller = _controller;
    _controller = null;
    unawaited(
      disposeCameraControllerSafely(
        controller,
        reason: 'selfie_verification_dispose',
      ),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: AppColors.primary),
          onPressed: _isBusy
              ? null
              : () => context.go(AppRoutes.identityVerification),
        ),
        title: Text(
          l10n.identitySelfieVerificationTitle,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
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
                          ? AppColors.error
                          : AppColors.primary,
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
    if (_stage == _SelfieStage.success) {
      return _ResultContent(
        icon: Icons.verified_user_outlined,
        color: AppColors.success,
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
        color: AppColors.error,
        title: context.l10n.verificationFailedTitle,
        message: message,
      );
    }

    final title = _headlineForStage();
    final helper = _helperForStage();
    return Column(
      children: [
        const Spacer(),
        _CircularCameraPreview(
          controller: _controller,
          size: previewSize,
          cameraReady: _cameraReady,
          statusColor: _statusColor,
          showCheck:
              _latestSample?.acceptable == true &&
              (_stage == _SelfieStage.positioning ||
                  _stage == _SelfieStage.recording),
        ),
        SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xxl),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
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
            color: AppColors.textSecondary,
            height: 1.35,
          ),
        ),
        const Spacer(),
      ],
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
      _SelfieStage.uploading => VihiButton(
        text: l10n.selfieUploadingMessage((_uploadProgress * 100).round()),
        isLoading: true,
        onPressed: null,
      ),
      _SelfieStage.processing => VihiButton(
        text: l10n.verificationStatusCheckingResult,
        isLoading: true,
        onPressed: null,
      ),
      _SelfieStage.success => VihiButton(
        text: l10n.done,
        onPressed: () => context.go(AppRoutes.identityVerification),
      ),
      _SelfieStage.failed => VihiButton(
        text: l10n.tryAgain,
        icon: Icons.refresh_rounded,
        onPressed: _resetToIntro,
      ),
    };
  }

  Color get _statusColor {
    if (_stage == _SelfieStage.failed) return AppColors.error;
    if (_stage == _SelfieStage.success) return AppColors.success;
    if (_latestSample?.acceptable == true) return AppColors.success;
    return AppColors.primary;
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
      _SelfieStage.recording => l10n.selfiePassiveRecordingHelper,
      _SelfieStage.uploading => l10n.selfieUploadingHelper,
      _SelfieStage.processing => l10n.selfieProcessingMessage(_pollCount + 1),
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
      _uploadProgress = 0;
      _pollCount = 0;
    });

    try {
      final cameraOutcome = await PermissionService.requestPermission(
        context,
        kind: AppPermissionKind.camera,
      );
      if (!mounted) return;
      if (cameraOutcome != PermissionRequestOutcome.granted) {
        throw StateError(cameraPermissionRequired);
      }

      _geoEvidence = await _captureGeoEvidence();
      final deviceMetadata = await ref.read(appDeviceMetadataProvider).load();
      _deviceId = deviceMetadata.installDeviceId;
      await _initializeCamera();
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

  Future<void> _initializeCamera() async {
    final noCameraAvailable = context.l10n.selfieNoCameraAvailable;
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw StateError(noCameraAvailable);
    }

    final selected = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    final nextController = CameraController(
      selected,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isIOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.nv21,
    );
    await nextController.initialize();
    await nextController.setFlashMode(FlashMode.off);
    await disposeCameraControllerSafely(
      _controller,
      reason: 'selfie_verification_replace_controller',
    );
    _cameraDescription = selected;
    _controller = nextController;
  }

  Future<void> _startPositioning({String? message}) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    _positioningSamples.clear();
    _recordingSamples.clear();
    _instructionEvents.clear();
    _latestSample = null;
    _stableFramingSince = null;
    _lastFrameAnalyzedAt = null;
    _invalidRecordingSince = null;
    _positioningStartedAt = DateTime.now();
    _recordingStartedAt = null;
    _fallbackBlinkPrompted = false;
    _setInstruction(PassiveSelfieInstruction.positionFace, force: true);

    if (mounted) {
      setState(() {
        _stage = _SelfieStage.positioning;
        _error = message;
      });
    }

    if (!controller.value.isStreamingImages) {
      await controller.startImageStream(_handlePositioningImage);
    }
    _positioningTimer = Timer(_positioningTimeout, () {
      if (!mounted || _stage != _SelfieStage.positioning) return;
      unawaited(_restartLocalCapture(context.l10n.selfiePositioningTimedOut));
    });
  }

  void _handlePositioningImage(CameraImage image) {
    unawaited(_processCameraImage(image, recording: false));
  }

  void _handleRecordingImage(CameraImage image) {
    unawaited(_processCameraImage(image, recording: true));
  }

  Future<void> _processCameraImage(
    CameraImage image, {
    required bool recording,
  }) async {
    if (_isProcessingFrame || !mounted) return;
    final now = DateTime.now();
    final last = _lastFrameAnalyzedAt;
    if (last != null && now.difference(last) < _frameAnalysisThrottle) return;
    _lastFrameAnalyzedAt = now;

    final inputImage = _inputImageFromCameraImage(image);
    if (inputImage == null) return;

    _isProcessingFrame = true;
    try {
      final faces = await _faceDetector.processImage(inputImage);
      if (!mounted) return;
      final startedAt = recording ? _recordingStartedAt : _positioningStartedAt;
      final elapsedMs = now.difference(startedAt ?? now).inMilliseconds;
      final sample = _sampleFromFaces(faces, image, elapsedMs);
      _latestSample = sample;

      if (recording) {
        _handleRecordingSample(sample, now);
      } else {
        await _handlePositioningSample(sample, now);
      }
    } catch (_) {
      // Camera frames can arrive while native camera resources are settling.
    } finally {
      _isProcessingFrame = false;
    }
  }

  Future<void> _handlePositioningSample(
    PassiveSelfieFrameSample sample,
    DateTime now,
  ) async {
    if (_stage != _SelfieStage.positioning || _isRestarting) return;
    _positioningSamples.add(sample);
    final nextInstruction = PassiveSelfieLivenessPolicy.instructionFor(
      sample,
      needsBlink: false,
      isRecording: false,
    );
    _setInstruction(nextInstruction);

    if (sample.faceCount > 1) {
      await _restartLocalCapture(context.l10n.selfieMultipleFacesRestart);
      return;
    }

    if (sample.acceptable) {
      _stableFramingSince ??= now;
      if (now.difference(_stableFramingSince!) >= _stableFramingRequired) {
        await _beginPassiveRecording();
      }
    } else {
      _stableFramingSince = null;
    }

    if (mounted) setState(() {});
  }

  void _handleRecordingSample(PassiveSelfieFrameSample sample, DateTime now) {
    if (_stage != _SelfieStage.recording || _isStoppingRecording) return;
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

    final invalid = sample.faceCount != 1 || !sample.acceptable;
    if (invalid) {
      _invalidRecordingSince ??= now;
      if (now.difference(_invalidRecordingSince!) >= _frameLossTolerance) {
        final message = sample.faceCount > 1
            ? context.l10n.selfieMultipleFacesRestart
            : context.l10n.selfieFramingLostRestart;
        unawaited(_restartLocalCapture(message));
      }
    } else {
      _invalidRecordingSince = null;
    }

    if (mounted) setState(() {});
  }

  Future<void> _beginPassiveRecording() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _stage != _SelfieStage.positioning) {
      return;
    }

    _positioningTimer?.cancel();
    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }

    _stillImage = await controller.takePicture();
    _recordingSamples.clear();
    _recordingStartedAt = DateTime.now();
    _captureStartedAt = _unixSeconds();
    _invalidRecordingSince = null;
    _fallbackBlinkPrompted = false;
    _setInstruction(PassiveSelfieInstruction.recording, force: true);

    if (!mounted) return;
    setState(() {
      _stage = _SelfieStage.recording;
      _error = null;
    });

    await controller.prepareForVideoRecording();
    await controller.startVideoRecording(onAvailable: _handleRecordingImage);

    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final startedAt = _recordingStartedAt;
      if (!mounted || startedAt == null || _stage != _SelfieStage.recording) {
        return;
      }
      final elapsed = DateTime.now().difference(startedAt);
      final summary = PassiveSelfieLivenessPolicy.summarize(_recordingSamples);
      if (elapsed >= _targetRecordingDuration && summary.isLocalPass) {
        unawaited(_finishRecordingAndSubmit());
      } else if (elapsed >= _hardMaxRecordingDuration) {
        if (summary.isLocalPass) {
          unawaited(_finishRecordingAndSubmit());
        } else {
          unawaited(
            _restartLocalCapture(context.l10n.selfiePassiveCheckFailed),
          );
        }
      }
    });
  }

  Future<void> _finishRecordingAndSubmit() async {
    if (_isStoppingRecording) return;
    final controller = _controller;
    if (controller == null || !controller.value.isRecordingVideo) return;
    final passiveCheckFailed = context.l10n.selfiePassiveCheckFailed;
    _isStoppingRecording = true;
    _recordTimer?.cancel();
    try {
      _video = await controller.stopVideoRecording();
      _captureCompletedAt = _unixSeconds();
      final summary = PassiveSelfieLivenessPolicy.summarize(_recordingSamples);
      if (!summary.isLocalPass) {
        await _restartLocalCapture(passiveCheckFailed);
        return;
      }
      await _uploadAndSubmit();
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
    }
  }

  Future<void> _restartLocalCapture(String message) async {
    if (_isRestarting) return;
    _isRestarting = true;
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    final controller = _controller;
    try {
      if (controller != null && controller.value.isRecordingVideo) {
        try {
          await controller.stopVideoRecording();
        } catch (_) {}
      }
      if (controller != null && controller.value.isStreamingImages) {
        try {
          await controller.stopImageStream();
        } catch (_) {}
      }
    } finally {
      _isStoppingRecording = false;
      _isRestarting = false;
    }
    if (!mounted) return;
    await _startPositioning(message: message);
  }

  Future<void> _failInterruptedRecording() async {
    final recordingInterrupted = context.l10n.selfieRecordingInterrupted;
    final controller = _controller;
    if (controller == null) return;
    try {
      if (controller.value.isRecordingVideo) {
        await controller.stopVideoRecording();
      }
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (_) {
      // The camera plugin may already have stopped streaming on app pause.
    }
    if (!mounted) return;
    if (_stage == _SelfieStage.positioning ||
        _stage == _SelfieStage.recording) {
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
    _attempt = result.data!.attempt;
    return result.data!;
  }

  Future<void> _uploadAndSubmit() async {
    final l10n = context.l10n;
    final videoNotRecorded = l10n.selfieVideoNotRecorded;
    final videoUploadTargetMissing = l10n.selfieVideoUploadTargetMissing;
    final imageUploadTargetMissing = l10n.selfieImageUploadTargetMissing;
    final imageUploadFailed = l10n.selfieImageUploadFailed;
    final videoUploadFailed = l10n.selfieVideoUploadFailed;
    final couldNotSubmit = l10n.selfieCouldNotSubmit;
    final video = _video;
    final image = _stillImage;
    final geoEvidence = _geoEvidence;
    if (video == null) {
      throw StateError(videoNotRecorded);
    }
    if (image == null) {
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
      file: File(image.path),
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
      file: File(video.path),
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
    await _waitForDecision(session.attempt.id);
  }

  Future<void> _waitForDecision(String attemptId) async {
    final verificationTimedOut = context.l10n.verificationTimedOut;
    if (!mounted) return;
    setState(() {
      _stage = _SelfieStage.processing;
      _pollCount = 0;
    });

    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      setState(() => _pollCount = i);

      final result = await ref
          .read(verificationRepositoryProvider)
          .refreshVerificationAttempt(attemptId);
      if (!mounted) return;
      if (!result.isSuccess || result.data == null) continue;

      _attempt = result.data!.attempt;

      switch (_attempt!.status) {
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED:
          await ref.read(identityVerificationProvider.notifier).refresh();
          if (!mounted) return;
          setState(() => _stage = _SelfieStage.success);
          return;
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_FAILED:
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_EXPIRED:
        case verificationv1.VerificationStatus.VERIFICATION_STATUS_REVOKED:
          await ref.read(identityVerificationProvider.notifier).refresh();
          if (!mounted) return;
          setState(() => _stage = _SelfieStage.failed);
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

    if (!mounted) return;
    setState(() {
      _stage = _SelfieStage.failed;
      _error = verificationTimedOut;
    });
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

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final camera = _cameraDescription;
    final controller = _controller;
    if (camera == null || controller == null) return null;

    final rotation = _inputImageRotation(camera, controller);
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (rotation == null || format == null) return null;

    final bytes = _cameraImageBytes(image);
    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _cameraImageBytes(CameraImage image) {
    final allBytes = WriteBuffer();
    for (final plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
  }

  InputImageRotation? _inputImageRotation(
    CameraDescription camera,
    CameraController controller,
  ) {
    final sensorOrientation = camera.sensorOrientation;
    if (Platform.isIOS) {
      return InputImageRotationValue.fromRawValue(sensorOrientation);
    }
    final rotationCompensation =
        _deviceOrientationDegrees[controller.value.deviceOrientation];
    if (rotationCompensation == null) return null;
    final degrees = camera.lensDirection == CameraLensDirection.front
        ? (sensorOrientation + rotationCompensation) % 360
        : (sensorOrientation - rotationCompensation + 360) % 360;
    return InputImageRotationValue.fromRawValue(degrees);
  }

  PassiveSelfieFrameSample _sampleFromFaces(
    List<Face> faces,
    CameraImage image,
    int elapsedMs,
  ) {
    if (faces.length != 1) {
      return PassiveSelfieFrameSample(
        tMs: elapsedMs < 0 ? 0 : elapsedMs,
        faceCount: faces.length,
        faceWidthRatio: 0,
        centerOffsetX: 0,
        centerOffsetY: 0,
        yaw: 0,
        pitch: 0,
        roll: 0,
      );
    }

    final face = faces.first;
    final box = face.boundingBox;
    final width = image.width.toDouble();
    final height = image.height.toDouble();
    final centerX = box.left + box.width / 2;
    final centerY = box.top + box.height / 2;
    return PassiveSelfieFrameSample(
      tMs: elapsedMs < 0 ? 0 : elapsedMs,
      faceCount: 1,
      faceWidthRatio: width <= 0 ? 0 : box.width / width,
      centerOffsetX: width <= 0 ? 0 : ((centerX / width) - 0.5) * 2,
      centerOffsetY: height <= 0 ? 0 : ((centerY / height) - 0.5) * 2,
      yaw: face.headEulerAngleY ?? 0,
      pitch: face.headEulerAngleX ?? 0,
      roll: face.headEulerAngleZ ?? 0,
      leftEyeOpenProbability: face.leftEyeOpenProbability,
      rightEyeOpenProbability: face.rightEyeOpenProbability,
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
    final summary = PassiveSelfieLivenessPolicy.summarize(_recordingSamples);
    return <String, Object?>{
      'capture_profile_version': _captureProfileVersion,
      'liveness_mode': _livenessMode,
      'provider': 'google_mlkit_face_detection',
      'device_id_present': (_deviceId ?? '').isNotEmpty,
      'capture': <String, Object?>{
        'started_at_unix': _captureStartedAt,
        'completed_at_unix': _captureCompletedAt,
        'target_duration_ms': _targetRecordingDuration.inMilliseconds,
        'max_duration_ms': _hardMaxRecordingDuration.inMilliseconds,
        'fallback_blink_prompted': _fallbackBlinkPrompted,
      },
      'summary': summary.toJson(),
      'positioning': <String, Object?>{
        'sample_count': _positioningSamples.length,
      },
      'frames': _sampledFrameTelemetry(),
      'instruction_events': _instructionEvents
          .map((event) => event.toJson())
          .toList(growable: false),
    };
  }

  List<Map<String, Object?>> _sampledFrameTelemetry() {
    if (_recordingSamples.length <= 40) {
      return _recordingSamples
          .map((sample) => sample.toJson(_instruction))
          .toList(growable: false);
    }
    final step = (_recordingSamples.length / 40).ceil();
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < _recordingSamples.length; i += step) {
      out.add(_recordingSamples[i].toJson(_instruction));
    }
    return out;
  }

  void _resetToIntro() {
    _positioningTimer?.cancel();
    _recordTimer?.cancel();
    setState(() {
      _stage = _SelfieStage.intro;
      _instruction = PassiveSelfieInstruction.positionFace;
      _error = null;
      _attempt = null;
      _uploadProgress = 0;
      _pollCount = 0;
      _stillImage = null;
      _video = null;
      _latestSample = null;
      _positioningSamples.clear();
      _recordingSamples.clear();
      _instructionEvents.clear();
    });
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

class _CircularCameraPreview extends StatelessWidget {
  const _CircularCameraPreview({
    required this.controller,
    required this.size,
    required this.cameraReady,
    required this.statusColor,
    required this.showCheck,
  });

  final CameraController? controller;
  final double size;
  final bool cameraReady;
  final Color statusColor;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final camera = controller;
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
              color: const Color(0xFFF4F5F6),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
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
              child: cameraReady && camera != null
                  ? FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: size,
                        height: size / camera.value.aspectRatio,
                        child: CameraPreview(camera),
                      ),
                    )
                  : Container(
                      color: const Color(0xFFF4F5F6),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.face_retouching_natural,
                        color: AppColors.iconSecondary,
                        size: size * 0.22,
                      ),
                    ),
            ),
          ),
          CustomPaint(
            size: Size.square(size * 0.64),
            painter: _FaceGuidePainter(color: statusColor),
          ),
          Positioned(
            top: size * 0.18,
            right: size * 0.20,
            child: AnimatedScale(
              scale: showCheck ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColors.success,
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
      width: size.width * 0.68,
      height: size.height * 0.86,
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 64),
        const SizedBox(height: AppSpacing.xl),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            height: 1.35,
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
