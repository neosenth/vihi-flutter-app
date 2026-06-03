import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:photo_manager/photo_manager.dart' show RequestType;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/safe_camera_controller_disposal.dart';
import '../../../../shared/widgets/media_picker/camera_capture_result.dart';
import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../widgets/camera_mode_selector.dart';
import 'camera_route_completion.dart';
import 'media_preview_screen.dart';

const double _kPortraitVideoAspectRatio = 9 / 16;
const double _kPreviewLayoutBaseHeight = 1000;
const Offset _kCenterMeteringPoint = Offset(0.5, 0.5);

class CameraScreen extends StatefulWidget {
  const CameraScreen({
    super.key,
    this.isAddingMore = false,
    this.initialSelectedPaths = const [],
    this.showGalleryShortcut = true,
    this.mediaFlow = MediaFlow.chat,
    this.pickerRequestType,
  });

  final bool isAddingMore;

  /// Kept for route compatibility with older callers. The camera no longer
  /// renders inline recents or uses preselected gallery state.
  final List<String> initialSelectedPaths;

  /// When false, the in-camera gallery shortcut is hidden.
  final bool showGalleryShortcut;
  final MediaFlow mediaFlow;

  /// When non-null, capture mode follows this [RequestType].
  final RequestType? pickerRequestType;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

enum _CameraOperationState {
  booting,
  idle,
  preparingVideo,
  recording,
  stopping,
  completing,
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _selectedCameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;
  late bool _isPhotoMode;
  bool _controllerHasAudio = false;
  bool _hasPreparedVideoMode = false;
  bool _didRequestCameraPermission = false;
  bool _isInitializingCamera = false;
  bool _isVideoExposureLocked = false;
  int _initializeRequestId = 0;
  int _previewIdentity = 0;
  Widget? _previewLayer;
  PermissionAccessStatus _cameraPermissionStatus =
      PermissionAccessStatus.denied;
  _CameraOperationState _operationState = _CameraOperationState.booting;
  final CameraRouteCompletion _routeCompletion = CameraRouteCompletion();
  final ValueNotifier<int> _recordSeconds = ValueNotifier<int>(0);
  Timer? _recordTimer;

  bool get _imageOnlyCapture => widget.pickerRequestType == RequestType.image;

  bool get _videoOnlyCapture => widget.pickerRequestType == RequestType.video;

  bool get _bothCaptureModes {
    final t = widget.pickerRequestType;
    if (t == null) {
      return true;
    }
    return t != RequestType.image && t != RequestType.video;
  }

  bool get _controllerReady =>
      _controller != null && _controller!.value.isInitialized;

  bool get _canToggleFlash => _operationState == _CameraOperationState.idle;

  bool get _canToggleCamera =>
      _operationState == _CameraOperationState.idle && _cameras.length > 1;

  bool get _canOpenGallery =>
      widget.showGalleryShortcut &&
      _operationState == _CameraOperationState.idle;

  bool get _canChangeMode =>
      _bothCaptureModes && _operationState == _CameraOperationState.idle;

  bool get _canCloseRoute =>
      _operationState != _CameraOperationState.stopping &&
      _operationState != _CameraOperationState.completing;

  @override
  void initState() {
    super.initState();
    _isPhotoMode = !_videoOnlyCapture;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_prepareCamera(promptUser: true));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _recordTimer?.cancel();
    _recordSeconds.dispose();
    _initializeRequestId++;
    final controller = _controller;
    _controller = null;
    _previewLayer = null;
    unawaited(
      disposeCameraControllerSafely(
        controller,
        reason: 'camera_screen_dispose',
      ),
    );
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted || !_cameraPermissionStatus.hasAccess) {
      return;
    }

    if (state == AppLifecycleState.resumed) {
      if (!_controllerReady &&
          !_isInitializingCamera &&
          _operationState != _CameraOperationState.stopping &&
          _operationState != _CameraOperationState.completing) {
        unawaited(
          _initializeCamera(
            enableAudio: _controllerHasAudio,
            prepareForVideo: !_isPhotoMode || _videoOnlyCapture,
          ),
        );
      }
    }
  }

  Future<void> _prepareCamera({required bool promptUser}) async {
    final status = await PermissionService.getStatus(AppPermissionKind.camera);
    if (!mounted) {
      return;
    }

    setState(() => _cameraPermissionStatus = status);
    if (!status.hasAccess) {
      if (!promptUser) {
        return;
      }
      _didRequestCameraPermission = true;
      final outcome = await PermissionService.requestPermission(
        context,
        kind: AppPermissionKind.camera,
        deniedRationale: null,
      );
      if (!mounted) {
        return;
      }
      _cameraPermissionStatus = await PermissionService.getStatus(
        AppPermissionKind.camera,
      );
      if (!_cameraPermissionStatus.hasAccess ||
          outcome != PermissionRequestOutcome.granted) {
        setState(() {});
        return;
      }
      setState(() {});
    }

    if (_videoOnlyCapture) {
      await _prepareVideoMode(promptUser: promptUser, switchMode: false);
      return;
    }

    final initialized = await _initializeCamera(
      enableAudio: _controllerHasAudio,
      prepareForVideo: false,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _operationState = initialized
          ? _CameraOperationState.idle
          : _CameraOperationState.booting;
    });
  }

  Future<void> _handleCameraPermissionAction() async {
    if (_cameraPermissionStatus.isBlocked) {
      await PermissionService.openSettings();
      if (!mounted) return;
      final status = await PermissionService.getStatus(
        AppPermissionKind.camera,
      );
      if (!mounted) return;
      setState(() => _cameraPermissionStatus = status);
      return;
    }
    await _prepareCamera(promptUser: true);
  }

  Future<bool> _initializeCamera({
    required bool enableAudio,
    required bool prepareForVideo,
  }) async {
    if (_isInitializingCamera) {
      return false;
    }

    _isInitializingCamera = true;
    final requestId = ++_initializeRequestId;
    final previousController = _controller;

    try {
      if (previousController != null) {
        _controller = null;
        _previewLayer = null;
        _hasPreparedVideoMode = false;
        if (mounted) {
          setState(() {});
        }
        await disposeCameraControllerSafely(
          previousController,
          reason: 'camera_screen_reinitialize_controller',
        );
        if (!mounted || requestId != _initializeRequestId) {
          return false;
        }
      }

      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }
      if (_cameras.isEmpty) {
        return false;
      }
      if (_selectedCameraIndex >= _cameras.length) {
        _selectedCameraIndex = 0;
      }

      final controller = CameraController(
        _cameras[_selectedCameraIndex],
        ResolutionPreset.high,
        enableAudio: enableAudio,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await controller.initialize();
      await _applyInitializedControllerDefaults(controller);
      if (prepareForVideo) {
        try {
          await controller.prepareForVideoRecording();
        } catch (error) {
          debugPrint('Camera video preparation error: $error');
        }
      }

      if (!mounted || requestId != _initializeRequestId) {
        await disposeCameraControllerSafely(
          controller,
          reason: 'camera_screen_stale_initialize',
        );
        return false;
      }

      _controller = controller;
      _controllerHasAudio = enableAudio;
      _hasPreparedVideoMode = prepareForVideo;
      _isVideoExposureLocked = false;
      _flashMode = FlashMode.off;
      _previewIdentity++;
      _previewLayer = _CameraPreviewViewport(
        key: ValueKey<int>(_previewIdentity),
        controller: controller,
      );

      return true;
    } catch (error) {
      debugPrint('Camera initialization error: $error');
      return false;
    } finally {
      _isInitializingCamera = false;
    }
  }

  Future<void> _applyInitializedControllerDefaults(
    CameraController controller,
  ) async {
    try {
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
    } catch (error) {
      debugPrint('Error locking portrait capture orientation: $error');
    }

    try {
      await controller.setFlashMode(FlashMode.off);
    } catch (error) {
      debugPrint('Error resetting initialized flash mode: $error');
    }

    try {
      await controller.setExposurePoint(_kCenterMeteringPoint);
    } catch (error) {
      debugPrint('Error centering exposure metering: $error');
    }

    try {
      await controller.setFocusPoint(_kCenterMeteringPoint);
    } catch (error) {
      debugPrint('Error centering focus metering: $error');
    }
  }

  Future<void> _setVideoExposureLocked(bool locked) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      _isVideoExposureLocked = false;
      return;
    }

    if (_isVideoExposureLocked == locked) {
      return;
    }

    try {
      await controller.setExposurePoint(_kCenterMeteringPoint);
      await controller.setExposureMode(
        locked ? ExposureMode.locked : ExposureMode.auto,
      );
      _isVideoExposureLocked = locked;
    } catch (error) {
      debugPrint('Error updating video exposure lock: $error');
      if (!locked) {
        _isVideoExposureLocked = false;
      }
    }
  }

  Future<bool> _prepareVideoMode({
    required bool promptUser,
    required bool switchMode,
  }) async {
    if (_hasPreparedVideoMode && _controllerReady) {
      if (switchMode && mounted) {
        setState(() {
          _isPhotoMode = false;
          _operationState = _CameraOperationState.idle;
        });
      }
      return true;
    }

    if (mounted) {
      setState(() {
        if (switchMode) {
          _isPhotoMode = false;
        }
        _operationState = _CameraOperationState.preparingVideo;
      });
    }

    bool enableAudio = _controllerHasAudio;
    final messenger = ScaffoldMessenger.of(context);
    final microphoneMessage = context.l10n.permissionMicrophonePrimerMessage;
    final microphoneStatus = await PermissionService.getStatus(
      AppPermissionKind.microphone,
    );
    if (!mounted) {
      return false;
    }
    enableAudio = microphoneStatus.hasAccess;

    if (!enableAudio && promptUser) {
      final outcome = await PermissionService.requestPermission(
        context,
        kind: AppPermissionKind.microphone,
        deniedRationale: PermissionService.defaultDeniedRationale(
          context,
          AppPermissionKind.microphone,
        ),
      );
      if (!mounted) {
        return false;
      }
      enableAudio = outcome == PermissionRequestOutcome.granted;
      if (!enableAudio && mounted) {
        messenger.showSnackBar(SnackBar(content: Text(microphoneMessage)));
      }
    }

    final initialized = await _initializeCamera(
      enableAudio: enableAudio,
      prepareForVideo: true,
    );
    if (!mounted) {
      return false;
    }

    setState(() {
      _hasPreparedVideoMode = initialized;
      if (switchMode && !initialized) {
        _isPhotoMode = true;
      }
      _operationState = initialized
          ? _CameraOperationState.idle
          : _CameraOperationState.booting;
    });
    return initialized;
  }

  Future<void> _resetFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      _flashMode = FlashMode.off;
      return;
    }

    try {
      await controller.setFlashMode(FlashMode.off);
    } catch (error) {
      debugPrint('Error resetting flash mode: $error');
    } finally {
      if (mounted) {
        setState(() => _flashMode = FlashMode.off);
      } else {
        _flashMode = FlashMode.off;
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (!_canToggleFlash || !_controllerReady) {
      return;
    }

    final controller = _controller!;
    FlashMode nextMode;
    if (_isPhotoMode) {
      if (_flashMode == FlashMode.off) {
        nextMode = FlashMode.always;
      } else if (_flashMode == FlashMode.always) {
        nextMode = FlashMode.auto;
      } else {
        nextMode = FlashMode.off;
      }
    } else {
      nextMode = _flashMode == FlashMode.torch
          ? FlashMode.off
          : FlashMode.torch;
    }

    try {
      await controller.setFlashMode(nextMode);
      if (mounted) {
        setState(() => _flashMode = nextMode);
      }
    } catch (error) {
      debugPrint('Error setting flash mode: $error');
    }
  }

  Future<void> _toggleCamera() async {
    if (!_canToggleCamera) {
      return;
    }

    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    setState(() => _operationState = _CameraOperationState.booting);
    final initialized = await _initializeCamera(
      enableAudio: _controllerHasAudio,
      prepareForVideo: _hasPreparedVideoMode || !_isPhotoMode,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _operationState = initialized
          ? _CameraOperationState.idle
          : _CameraOperationState.booting;
    });
  }

  Future<void> _switchCaptureMode({required bool photoMode}) async {
    if (!_canChangeMode || photoMode == _isPhotoMode) {
      return;
    }

    if (photoMode) {
      if (mounted) {
        setState(() => _isPhotoMode = true);
      }
      await _setVideoExposureLocked(false);
      await _resetFlash();
      return;
    }

    await _prepareVideoMode(promptUser: true, switchMode: true);
    if (!mounted) {
      return;
    }
    await _resetFlash();
  }

  void _startRecordTimer() {
    _recordTimer?.cancel();
    _recordSeconds.value = 0;
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _recordSeconds.value = _recordSeconds.value + 1;
    });
  }

  void _stopRecordTimer() {
    _recordTimer?.cancel();
    _recordTimer = null;
    _recordSeconds.value = 0;
  }

  String _formatDuration(int seconds) {
    final int min = seconds ~/ 60;
    final int sec = seconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void _popRoute([CameraCaptureResult? result]) {
    if (!_routeCompletion.markCompleted()) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (result == null) {
        context.pop();
      } else {
        context.pop(result);
      }
    });
  }

  Future<void> _completeSelection(List<XFile> files) async {
    if (files.isEmpty || _routeCompletion.isCompleted || !mounted) {
      return;
    }

    setState(() => _operationState = _CameraOperationState.completing);

    if (widget.isAddingMore || widget.mediaFlow != MediaFlow.chat) {
      _popRoute(CameraCaptureResult(files: files));
      return;
    }

    final previewResult = await context.push<Object?>(
      AppRoutes.mediaPreview,
      extra: {
        'files': files,
        'source': MediaPreviewSource.camera,
        'mediaFlow': widget.mediaFlow,
      },
    );
    if (!mounted || _routeCompletion.isCompleted) {
      return;
    }

    final result = CameraCaptureResult.tryParsePreviewResult(previewResult);
    if (result == null || !result.hasFiles) {
      setState(() => _operationState = _CameraOperationState.idle);
      return;
    }

    _popRoute(result);
  }

  Future<void> _openGalleryShortcut() async {
    if (!_canOpenGallery) {
      return;
    }

    final result = await MediaPickerBottomSheet.show(
      context,
      config: widget.mediaFlow == MediaFlow.chat
          ? const MediaPickerConfig(
              flow: MediaFlow.chat,
              maxSelection: 30,
              requestType: RequestType.common,
              showCameraTile: false,
              showHdToggle: false,
              showPreviewButton: false,
              skipPreview: true,
            )
          : MediaPickerConfig(
              flow: widget.mediaFlow,
              maxSelection: widget.mediaFlow == MediaFlow.avatar ? 1 : 30,
              requestType: widget.mediaFlow == MediaFlow.avatar
                  ? RequestType.image
                  : RequestType.common,
              showCameraTile: false,
              showHdToggle: false,
              showPreviewButton: false,
              skipPreview: true,
            ),
    );
    if (result != null && result.files.isNotEmpty && mounted) {
      await _completeSelection(result.files);
    }
  }

  Future<void> _onCapturePressed() async {
    if (!_controllerReady || _routeCompletion.isCompleted) {
      return;
    }

    if (_operationState == _CameraOperationState.recording) {
      await _stopVideoRecordingAndComplete();
      return;
    }

    if (_operationState != _CameraOperationState.idle) {
      return;
    }

    if (_imageOnlyCapture && !_isPhotoMode) {
      return;
    }
    if (_videoOnlyCapture && _isPhotoMode) {
      return;
    }

    if (_isPhotoMode) {
      await _capturePhotoAndComplete();
      return;
    }

    if (!_hasPreparedVideoMode) {
      final ready = await _prepareVideoMode(
        promptUser: true,
        switchMode: false,
      );
      if (!ready || !mounted) {
        return;
      }
    }
    await _startVideoRecording();
  }

  Future<void> _capturePhotoAndComplete() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }

    setState(() => _operationState = _CameraOperationState.completing);
    try {
      final photo = await controller.takePicture();
      if (!mounted) {
        return;
      }
      await _completeSelection([photo]);
    } catch (error) {
      debugPrint('Error taking photo: $error');
      if (mounted && !_routeCompletion.isCompleted) {
        setState(() => _operationState = _CameraOperationState.idle);
      }
    }
  }

  Future<void> _startVideoRecording() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    try {
      await _setVideoExposureLocked(true);
      if (_flashMode == FlashMode.torch) {
        try {
          await controller.setFlashMode(FlashMode.torch);
        } catch (error) {
          debugPrint('Error applying video torch before recording: $error');
        }
      }
      await controller.startVideoRecording();
      if (!mounted) {
        return;
      }
      setState(() => _operationState = _CameraOperationState.recording);
      _startRecordTimer();
    } catch (error) {
      debugPrint('Error starting video recording: $error');
      await _setVideoExposureLocked(false);
      if (mounted) {
        setState(() => _operationState = _CameraOperationState.idle);
      }
    }
  }

  Future<XFile?> _stopVideoRecordingInternal() async {
    final controller = _controller;
    if (controller == null || !controller.value.isRecordingVideo) {
      return null;
    }

    try {
      final video = await controller.stopVideoRecording();
      return video;
    } catch (error) {
      debugPrint('Error stopping video recording: $error');
      return null;
    } finally {
      _stopRecordTimer();
    }
  }

  Future<void> _stopVideoRecordingAndComplete() async {
    if (_operationState != _CameraOperationState.recording) {
      return;
    }

    setState(() => _operationState = _CameraOperationState.stopping);
    final video = await _stopVideoRecordingInternal();
    await _setVideoExposureLocked(false);
    if (!mounted) {
      return;
    }
    if (video == null) {
      setState(() => _operationState = _CameraOperationState.idle);
      return;
    }
    await _completeSelection([video]);
  }

  Future<bool> _confirmDiscardRecording() async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Discard recording?'),
            content: const Text(
              'Your current recording will be deleted and won\'t be sent.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _discardRecordingAndExit() async {
    if (_operationState != _CameraOperationState.recording) {
      return;
    }

    setState(() => _operationState = _CameraOperationState.stopping);
    final video = await _stopVideoRecordingInternal();
    await _setVideoExposureLocked(false);
    if (video != null) {
      try {
        await File(video.path).delete();
      } catch (error) {
        debugPrint('Error deleting discarded recording: $error');
      }
    }

    if (!mounted) {
      return;
    }
    setState(() => _operationState = _CameraOperationState.completing);
    _popRoute();
  }

  Future<void> _handleCloseRequested() async {
    if (_routeCompletion.isCompleted || !_canCloseRoute) {
      return;
    }

    if (_operationState == _CameraOperationState.recording) {
      final discard = await _confirmDiscardRecording();
      if (!mounted || !discard) {
        return;
      }
      await _discardRecordingAndExit();
      return;
    }

    setState(() => _operationState = _CameraOperationState.completing);
    _popRoute();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final blockingSystemPop =
        _operationState == _CameraOperationState.recording ||
        _operationState == _CameraOperationState.stopping ||
        _operationState == _CameraOperationState.completing;

    return PopScope(
      canPop: !blockingSystemPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || !mounted) {
          return;
        }
        if (_operationState == _CameraOperationState.recording) {
          unawaited(_handleCloseRequested());
        }
      },
      child: Builder(
        builder: (context) {
          if (!_cameraPermissionStatus.hasAccess) {
            return _buildCameraPermissionState();
          }

          if (!_controllerReady ||
              _operationState == _CameraOperationState.booting) {
            return const Scaffold(
              backgroundColor: Colors.black,
              body: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }

          return Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                Positioned.fill(
                  child: _previewLayer ?? const SizedBox.expand(),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _circleButton(
                          onTap: () => unawaited(_handleCloseRequested()),
                          icon: Icons.close,
                          size: 24,
                        ),
                        ValueListenableBuilder<int>(
                          valueListenable: _recordSeconds,
                          builder: (context, seconds, _) {
                            if (_operationState !=
                                    _CameraOperationState.recording &&
                                _operationState !=
                                    _CameraOperationState.stopping) {
                              return const SizedBox(width: 40);
                            }
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _formatDuration(seconds),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          },
                        ),
                        if (_cameras.isNotEmpty &&
                            _cameras[_selectedCameraIndex].lensDirection !=
                                CameraLensDirection.front)
                          _circleButton(
                            onTap: _canToggleFlash
                                ? () => unawaited(_toggleFlash())
                                : null,
                            icon:
                                (_flashMode == FlashMode.always ||
                                    _flashMode == FlashMode.torch)
                                ? Iconsax.flash_copy
                                : (_flashMode == FlashMode.auto
                                      ? Iconsax.flash_slash_copy
                                      : Iconsax.flash_1_copy),
                            size: 24,
                          )
                        else
                          const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (widget.showGalleryShortcut)
                                _circleButton(
                                  onTap: _canOpenGallery
                                      ? () => unawaited(_openGalleryShortcut())
                                      : null,
                                  icon: Iconsax.gallery_copy,
                                  size: 26,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.15,
                                  ),
                                )
                              else
                                const SizedBox(width: 50, height: 50),
                              GestureDetector(
                                onTap: _onCapturePressed,
                                child: Container(
                                  width: 86,
                                  height: 86,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 4,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(6),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _isPhotoMode
                                          ? Colors.white
                                          : AppColors.primary,
                                    ),
                                    child:
                                        (_operationState ==
                                                    _CameraOperationState
                                                        .preparingVideo ||
                                                _operationState ==
                                                    _CameraOperationState
                                                        .completing) &&
                                            _operationState !=
                                                _CameraOperationState.recording
                                        ? const Center(
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : (_operationState ==
                                                  _CameraOperationState
                                                      .recording
                                              ? const Center(
                                                  child: Icon(
                                                    Icons.stop,
                                                    color: Colors.white,
                                                    size: 36,
                                                  ),
                                                )
                                              : (_operationState ==
                                                        _CameraOperationState
                                                            .stopping
                                                    ? const Center(
                                                        child:
                                                            CircularProgressIndicator(
                                                              color:
                                                                  Colors.white,
                                                              strokeWidth: 2,
                                                            ),
                                                      )
                                                    : null)),
                                  ),
                                ),
                              ),
                              _circleButton(
                                onTap: _canToggleCamera
                                    ? () => unawaited(_toggleCamera())
                                    : null,
                                icon: Icons.cached,
                                size: 26,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (_bothCaptureModes)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: CameraModeSelector(
                              photoLabel: l10n.cameraModePhoto.toUpperCase(),
                              videoLabel: l10n.cameraModeVideo.toUpperCase(),
                              isPhotoMode: _isPhotoMode,
                              enabled: _canChangeMode,
                              onPhotoTap: () => unawaited(
                                _switchCaptureMode(photoMode: true),
                              ),
                              onVideoTap: () => unawaited(
                                _switchCaptureMode(photoMode: false),
                              ),
                            ),
                          )
                        else
                          const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _circleButton({
    required VoidCallback? onTap,
    required IconData icon,
    double size = 24,
    Color backgroundColor = const Color(0xFF2D2D2D),
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor.withValues(alpha: onTap == null ? 0.25 : 0.6),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: onTap == null ? Colors.white54 : Colors.white,
          size: size,
        ),
      ),
    );
  }

  Widget _buildCameraPermissionState() {
    final l10n = context.l10n;
    final primaryLabel = _cameraPermissionStatus.isBlocked
        ? l10n.openSettings
        : l10n.continueButton;
    final message = _cameraPermissionStatus.isBlocked
        ? l10n.cameraDisabledMessage
        : l10n.cameraScreenPermissionMessage;
    final showGalleryShortcut =
        widget.showGalleryShortcut &&
        (_cameraPermissionStatus.isBlocked || _didRequestCameraPermission);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Iconsax.camera_copy,
                    color: AppColors.primary,
                    size: 34,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.cameraAccess,
                  textAlign: TextAlign.center,
                  style: context.appTypography.h5.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.appTypography.bodyMedium.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                VihiButton(
                  text: primaryLabel,
                  onPressed: _handleCameraPermissionAction,
                ),
                if (showGalleryShortcut) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: _openGalleryShortcut,
                    child: Text(
                      l10n.useGallery,
                      style: context.appTypography.buttonMedium.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CameraPreviewViewport extends StatelessWidget {
  const _CameraPreviewViewport({super.key, required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewportSize = _fitViewport(constraints.biggest);
          final previewAspectRatio = _portraitPreviewAspectRatio();

          return Center(
            child: SizedBox(
              width: viewportSize.width,
              height: viewportSize.height,
              child: ClipRect(
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: _kPreviewLayoutBaseHeight * previewAspectRatio,
                    height: _kPreviewLayoutBaseHeight,
                    child: CameraPreview(controller),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Size _fitViewport(Size bounds) {
    if (bounds.width <= 0 || bounds.height <= 0) {
      return Size.zero;
    }

    final width = math.min(
      bounds.width,
      bounds.height * _kPortraitVideoAspectRatio,
    );
    return Size(width, width / _kPortraitVideoAspectRatio);
  }

  double _portraitPreviewAspectRatio() {
    final previewSize = controller.value.previewSize;
    if (previewSize != null &&
        previewSize.width > 0 &&
        previewSize.height > 0) {
      final shortSide = math.min(previewSize.width, previewSize.height);
      final longSide = math.max(previewSize.width, previewSize.height);
      return shortSide / longSide;
    }

    final aspectRatio = controller.value.aspectRatio;
    if (aspectRatio.isFinite && aspectRatio > 0) {
      return aspectRatio > 1 ? 1 / aspectRatio : aspectRatio;
    }

    return _kPortraitVideoAspectRatio;
  }
}
