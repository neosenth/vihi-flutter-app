import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:crypto/crypto.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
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
import '../utils/verification_error_messages.dart';

const String _selfieConsentVersion = 'selfie-video-liveness-v1';

enum _SelfieStage {
  intro,
  preparing,
  camera,
  prechecking,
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
  verificationv1.InitiateSelfieVerificationResponse? _session;
  verificationv1.GeoEvidence? _geoEvidence;
  verificationv1.VerificationAttempt? _attempt;
  XFile? _stillImage;
  XFile? _video;
  Map<String, Object?> _mlKitTelemetry = const {};
  _SelfieStage _stage = _SelfieStage.intro;
  String? _error;
  String? _deviceId;
  int _recordElapsedMs = 0;
  int _pollCount = 0;
  double _uploadProgress = 0;
  bool _isInitializingCamera = false;
  Timer? _recordTimer;

  bool get _isBusy =>
      _stage == _SelfieStage.preparing ||
      _stage == _SelfieStage.prechecking ||
      _stage == _SelfieStage.recording ||
      _stage == _SelfieStage.uploading ||
      _stage == _SelfieStage.processing;

  bool get _cameraReady =>
      _controller != null && _controller!.value.isInitialized;

  verificationv1.SelfieCaptureConstraints? get _constraints =>
      _session?.constraints;

  List<verificationv1.SelfieChallengeStep> get _challengeSteps =>
      _constraints?.challengeSteps ?? const [];

  int get _targetVideoDurationMs {
    final constraints = _constraints;
    if (constraints == null) return 7000;
    if (constraints.targetVideoDurationMs > 0) {
      return constraints.targetVideoDurationMs;
    }
    if (constraints.maxVideoDurationMs > 0) {
      return constraints.maxVideoDurationMs;
    }
    return 7000;
  }

  verificationv1.SelfieChallengeStep? get _activeStep {
    for (final step in _challengeSteps) {
      if (_recordElapsedMs >= step.startMs && _recordElapsedMs <= step.endMs) {
        return step;
      }
    }
    return _challengeSteps.isEmpty ? null : _challengeSteps.last;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _recordTimer?.cancel();
      unawaited(_failInterruptedRecording());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
          onPressed: _isBusy
              ? null
              : () => context.go(AppRoutes.identityVerification),
        ),
        title: Text(
          l10n.identitySelfieVerificationTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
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
                color: AppColors.error,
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

  Widget _buildHero() {
    final l10n = context.l10n;
    final status = switch (_stage) {
      _SelfieStage.success => l10n.verificationStatusVerified,
      _SelfieStage.failed => l10n.verificationStatusFailed,
      _SelfieStage.processing => l10n.selfieStageCheckingVideo,
      _SelfieStage.uploading => l10n.selfieStageUploadingSecurely,
      _SelfieStage.recording => l10n.selfieStageRecordingChallenge,
      _SelfieStage.prechecking => l10n.selfieStageCheckingFace,
      _SelfieStage.camera => l10n.verificationStatusReady,
      _SelfieStage.preparing => l10n.verificationStatusPreparing,
      _SelfieStage.intro => l10n.selfieStageRequiredBeforeQuoting,
    };
    final color = switch (_stage) {
      _SelfieStage.success => AppColors.success,
      _SelfieStage.failed => AppColors.error,
      _SelfieStage.processing ||
      _SelfieStage.uploading ||
      _SelfieStage.recording ||
      _SelfieStage.prechecking ||
      _SelfieStage.preparing => AppColors.info,
      _SelfieStage.camera || _SelfieStage.intro => AppColors.primary,
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.border),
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
            child: Icon(Icons.face_retouching_natural, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.selfieHeroSubtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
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
    return switch (_stage) {
      _SelfieStage.intro => _IntroPanel(onStart: _beginVerification),
      _SelfieStage.preparing => _BusyPanel(
        title: l10n.selfiePreparingTitle,
        message: l10n.selfiePreparingMessage,
      ),
      _SelfieStage.camera => _buildCameraPanel(),
      _SelfieStage.prechecking => _BusyPanel(
        title: l10n.selfieStageCheckingFace,
        message: l10n.selfieCheckingFaceMessage,
      ),
      _SelfieStage.recording => _buildRecordingPanel(),
      _SelfieStage.uploading => _BusyPanel(
        title: l10n.selfieStageUploadingSecurely,
        message: l10n.selfieUploadingMessage((_uploadProgress * 100).round()),
        progress: _uploadProgress,
      ),
      _SelfieStage.processing => _BusyPanel(
        title: l10n.selfieStageCheckingVideo,
        message: l10n.selfieProcessingMessage(_pollCount + 1),
      ),
      _SelfieStage.success => _ResultPanel(
        icon: Icons.verified_user_outlined,
        color: AppColors.success,
        title: l10n.selfieVerifiedTitle,
        message: l10n.selfieVerifiedMessage,
        primaryLabel: l10n.done,
        onPrimary: () => context.go(AppRoutes.identityVerification),
      ),
      _SelfieStage.failed => _ResultPanel(
        icon: Icons.error_outline,
        color: AppColors.error,
        title: l10n.verificationFailedTitle,
        message: _attempt?.failureMessage.trim().isNotEmpty == true
            ? _attempt!.failureMessage
            : l10n.selfieFailedMessage,
        primaryLabel: l10n.tryAgain,
        onPrimary: _resetToIntro,
        secondaryLabel: l10n.back,
        onSecondary: () => context.go(AppRoutes.identityVerification),
      ),
    };
  }

  Widget _buildCameraPanel() {
    final preview = _cameraReady
        ? ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: CameraPreview(_controller!),
            ),
          )
        : Container(
            height: 420,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: const CircularProgressIndicator(),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        preview,
        const SizedBox(height: AppSpacing.lg),
        _ChallengeList(steps: _challengeSteps),
        const SizedBox(height: AppSpacing.lg),
        VihiButton(
          text: context.l10n.selfieRecordVideo,
          icon: Icons.videocam_outlined,
          isLoading: _isInitializingCamera,
          onPressed: _cameraReady && !_isInitializingCamera
              ? _captureAndSubmit
              : null,
        ),
      ],
    );
  }

  Widget _buildRecordingPanel() {
    final activeStep = _activeStep;
    final total = _targetVideoDurationMs <= 0 ? 1 : _targetVideoDurationMs;
    final progress = (_recordElapsedMs / total).clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_cameraReady)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: CameraPreview(_controller!),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(
                activeStep?.prompt ?? context.l10n.selfieKeepFaceCentered,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE9ECEF),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _beginVerification() async {
    if (!mounted) return;
    final l10n = context.l10n;
    final cameraPermissionRequired = l10n.selfieCameraPermissionRequired;
    final couldNotStart = l10n.selfieCouldNotStart;
    final consentTextHash = _consentHash(l10n.selfieConsentText);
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

      final geoEvidence = await _captureGeoEvidence();
      final deviceMetadata = await ref.read(appDeviceMetadataProvider).load();
      final now = _unixSeconds();
      final request = verificationv1.InitiateSelfieVerificationRequest(
        clientRequestId: const Uuid().v4(),
        consent: verificationv1.ConsentEvidence(
          consentVersion: _selfieConsentVersion,
          consentTextHash: consentTextHash,
          consentedAt: Int64(now),
          explicitConsent: true,
        ),
        geoEvidence: geoEvidence,
        deviceId: deviceMetadata.installDeviceId,
      );
      final result = await ref
          .read(verificationRepositoryProvider)
          .initiateSelfieVerification(request);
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

      _geoEvidence = geoEvidence;
      _deviceId = deviceMetadata.installDeviceId;
      _session = result.data;
      _attempt = result.data!.attempt;
      await _initializeCamera();
      if (!mounted) return;
      setState(() => _stage = _SelfieStage.camera);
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
    setState(() => _isInitializingCamera = true);
    try {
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
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await nextController.initialize();
      await nextController.setFlashMode(FlashMode.off);
      await disposeCameraControllerSafely(
        _controller,
        reason: 'selfie_verification_replace_controller',
      );
      _controller = nextController;
    } finally {
      if (mounted) setState(() => _isInitializingCamera = false);
    }
  }

  Future<void> _captureAndSubmit() async {
    final l10n = context.l10n;
    final oneFaceRequired = l10n.selfieOneFaceRequired;
    final failedMessage = l10n.selfieFailedMessage;
    final controller = _controller;
    final session = _session;
    final geoEvidence = _geoEvidence;
    if (controller == null ||
        !controller.value.isInitialized ||
        session == null ||
        geoEvidence == null) {
      return;
    }

    try {
      setState(() {
        _stage = _SelfieStage.prechecking;
        _error = null;
        _uploadProgress = 0;
      });

      _stillImage = await controller.takePicture();
      final faces = await _faceDetector.processImage(
        InputImage.fromFilePath(_stillImage!.path),
      );
      _mlKitTelemetry = _buildMlKitTelemetry(faces);
      if (faces.length != 1) {
        setState(() {
          _stage = _SelfieStage.camera;
          _error = oneFaceRequired;
        });
        return;
      }

      final startedAt = _unixSeconds();
      await _recordChallengeVideo(controller);
      final completedAt = _unixSeconds();
      await _uploadAndSubmit(
        session: session,
        geoEvidence: geoEvidence,
        captureStartedAt: startedAt,
        captureCompletedAt: completedAt,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _SelfieStage.failed;
        _error = localizeVerificationError(
          l10n,
          _cleanError(e),
          fallback: failedMessage,
        );
      });
    }
  }

  Future<void> _recordChallengeVideo(CameraController controller) async {
    final videoTooShort = context.l10n.selfieVideoTooShort;
    if (controller.value.isRecordingVideo) {
      await controller.stopVideoRecording();
    }

    setState(() {
      _stage = _SelfieStage.recording;
      _recordElapsedMs = 0;
    });

    await controller.prepareForVideoRecording();
    await controller.startVideoRecording();
    final startedAt = DateTime.now();
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (!mounted) return;
      setState(() {
        _recordElapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
      });
    });

    await Future<void>.delayed(Duration(milliseconds: _targetVideoDurationMs));
    _recordTimer?.cancel();
    _video = await controller.stopVideoRecording();

    final minDurationMs = _constraints?.minVideoDurationMs ?? 0;
    if (_recordElapsedMs < minDurationMs) {
      throw StateError(videoTooShort);
    }
  }

  Future<void> _failInterruptedRecording() async {
    final recordingInterrupted = context.l10n.selfieRecordingInterrupted;
    final controller = _controller;
    if (controller == null || !controller.value.isRecordingVideo) {
      return;
    }
    try {
      await controller.stopVideoRecording();
    } catch (_) {
      // The camera plugin may already have stopped the recording on app pause.
    }
    if (!mounted) return;
    setState(() {
      _stage = _SelfieStage.failed;
      _error = recordingInterrupted;
    });
  }

  Future<void> _uploadAndSubmit({
    required verificationv1.InitiateSelfieVerificationResponse session,
    required verificationv1.GeoEvidence geoEvidence,
    required int captureStartedAt,
    required int captureCompletedAt,
  }) async {
    final l10n = context.l10n;
    final videoNotRecorded = l10n.selfieVideoNotRecorded;
    final videoUploadTargetMissing = l10n.selfieVideoUploadTargetMissing;
    final imageUploadFailed = l10n.selfieImageUploadFailed;
    final videoUploadFailed = l10n.selfieVideoUploadFailed;
    final couldNotSubmit = l10n.selfieCouldNotSubmit;
    final video = _video;
    final image = _stillImage;
    if (video == null) {
      throw StateError(videoNotRecorded);
    }

    setState(() => _stage = _SelfieStage.uploading);

    final repo = ref.read(verificationRepositoryProvider);
    final uploadedArtifacts = <verificationv1.UploadedVerificationArtifact>[];
    final videoUpload = _uploadFor(
      session.uploads,
      verificationv1
          .VerificationArtifactType
          .VERIFICATION_ARTIFACT_TYPE_SELFIE_VIDEO,
    );
    if (videoUpload == null) {
      throw StateError(videoUploadTargetMissing);
    }

    if (image != null) {
      final imageUpload = _uploadFor(
        session.uploads,
        verificationv1
            .VerificationArtifactType
            .VERIFICATION_ARTIFACT_TYPE_SELFIE_IMAGE,
      );
      if (imageUpload != null) {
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
      }
    }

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
        clientCaptureStartedAt: Int64(captureStartedAt),
        clientCaptureCompletedAt: Int64(captureCompletedAt),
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
      if (!result.isSuccess || result.data == null) {
        continue;
      }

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

  Map<String, Object?> _buildMlKitTelemetry(List<Face> faces) {
    return <String, Object?>{
      'provider': 'google_mlkit_face_detection',
      'check': 'pre_video_still',
      'captured_at': _unixSeconds(),
      'face_count': faces.length,
      'one_face_detected': faces.length == 1,
      'faces': faces.map(_faceTelemetry).toList(growable: false),
    };
  }

  Map<String, Object?> _faceTelemetry(Face face) {
    final box = face.boundingBox;
    return <String, Object?>{
      'tracking_id': face.trackingId,
      'bounding_box': <String, double>{
        'left': box.left,
        'top': box.top,
        'width': box.width,
        'height': box.height,
      },
      'head_euler_x': face.headEulerAngleX,
      'head_euler_y': face.headEulerAngleY,
      'head_euler_z': face.headEulerAngleZ,
      'left_eye_open_probability': face.leftEyeOpenProbability,
      'right_eye_open_probability': face.rightEyeOpenProbability,
      'smiling_probability': face.smilingProbability,
    };
  }

  Map<String, Object?> _buildSubmissionTelemetry() {
    return <String, Object?>{
      'app_phase': 'selfie_video_liveness_v1',
      'device_id_present': (_deviceId ?? '').isNotEmpty,
      'ml_kit': _mlKitTelemetry,
      'challenge': <String, Object?>{
        'nonce': _constraints?.challengeNonce ?? '',
        'target_video_duration_ms': _targetVideoDurationMs,
        'steps': _challengeSteps
            .map((step) {
              return <String, Object?>{
                'action': step.action,
                'prompt': step.prompt,
                'start_ms': step.startMs,
                'end_ms': step.endMs,
              };
            })
            .toList(growable: false),
      },
    };
  }

  void _resetToIntro() {
    setState(() {
      _stage = _SelfieStage.intro;
      _error = null;
      _attempt = null;
      _uploadProgress = 0;
      _pollCount = 0;
      _recordElapsedMs = 0;
      _stillImage = null;
      _video = null;
      _session = null;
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

class _IntroPanel extends StatelessWidget {
  const _IntroPanel({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CheckRow(text: l10n.selfieChecklistFrontCamera),
              const SizedBox(height: AppSpacing.sm),
              _CheckRow(text: l10n.selfieChecklistOneFace),
              const SizedBox(height: AppSpacing.sm),
              _CheckRow(text: l10n.selfieChecklistLocation),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.selfieConsentText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        VihiButton(
          text: l10n.agreeAndStart,
          icon: Icons.arrow_forward_rounded,
          onPressed: onStart,
        ),
      ],
    );
  }
}

class _ChallengeList extends StatelessWidget {
  const _ChallengeList({required this.steps});

  final List<verificationv1.SelfieChallengeStep> steps;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return _InlineMessage(
        icon: Icons.info_outline,
        color: AppColors.info,
        message: context.l10n.selfieRecordingAutoStops,
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.selfieDuringRecordingTitle,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final step in steps) ...[
            _CheckRow(text: step.prompt),
            if (step != steps.last) const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_outline,
          color: AppColors.success,
          size: 20,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _BusyPanel extends StatelessWidget {
  const _BusyPanel({required this.title, required this.message, this.progress});

  final String title;
  final String message;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: AppSpacing.lg),
            LinearProgressIndicator(value: progress),
          ],
        ],
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(icon, color: color, size: 44),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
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
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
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
