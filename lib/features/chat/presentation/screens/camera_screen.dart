import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:go_router/go_router.dart';
import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/services/permission_service.dart';
import 'media_preview_screen.dart';

import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../shared/widgets/vihi_button.dart';

class CameraScreen extends StatefulWidget {
  final bool isAddingMore;
  final List<String> initialSelectedPaths;

  /// When false, the in-camera gallery shortcut is hidden (e.g. opened from [MediaPickerBottomSheet]).
  final bool showGalleryShortcut;
  final MediaFlow mediaFlow;

  /// When non-null, recents strip and capture modes follow this [RequestType] (from media picker).
  /// When null (e.g. chat FAB), recents use [RequestType.common] and both photo/video are available.
  final RequestType? pickerRequestType;

  const CameraScreen({
    super.key,
    this.isAddingMore = false,
    this.initialSelectedPaths = const [],
    this.showGalleryShortcut = true,
    this.mediaFlow = MediaFlow.chat,
    this.pickerRequestType,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  bool _isRecording = false;
  bool _isProcessing = false;
  int _selectedCameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;
  late bool _isPhotoMode;
  bool _controllerHasAudio = false;
  bool _isInitializingCamera = false;
  PermissionAccessStatus _cameraPermissionStatus =
      PermissionAccessStatus.denied;
  PermissionAccessStatus _photosPermissionStatus =
      PermissionAccessStatus.denied;
  bool _didRequestCameraPermission = false;
  bool _microphoneGranted = false;

  List<AssetEntity> _recentMedia = [];
  final Set<AssetEntity> _selectedMedia = {};
  Timer? _timer;
  int _recordSeconds = 0;

  bool get _imageOnlyCapture => widget.pickerRequestType == RequestType.image;

  bool get _videoOnlyCapture => widget.pickerRequestType == RequestType.video;

  bool get _bothCaptureModes {
    final t = widget.pickerRequestType;
    if (t == null) return true;
    return t != RequestType.image && t != RequestType.video;
  }

  RequestType get _recentsRequestType =>
      widget.pickerRequestType ?? RequestType.common;

  @override
  void initState() {
    super.initState();
    _isPhotoMode = widget.pickerRequestType == RequestType.image;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_prepareCamera(promptUser: true));
      unawaited(_loadPhotoPermissionState());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
      _controller = null; // Fix: Clear reference to disposed controller
    } else if (state == AppLifecycleState.resumed) {
      if (_cameraPermissionStatus.hasAccess) {
        _initializeCamera(enableAudio: _controllerHasAudio);
      }
    }
  }

  Future<void> _loadPhotoPermissionState() async {
    final status = await PermissionService.getStatus(AppPermissionKind.photos);
    if (!mounted) return;
    setState(() {
      _photosPermissionStatus = status;
    });
    if (status.hasAccess) {
      await _fetchRecentMedia();
    } else if (mounted) {
      setState(() => _recentMedia = []);
    }
  }

  Future<void> _prepareCamera({required bool promptUser}) async {
    final status = await PermissionService.getStatus(AppPermissionKind.camera);
    if (!mounted) return;
    setState(() => _cameraPermissionStatus = status);
    if (status.hasAccess) {
      await _initializeCamera(enableAudio: false);
      return;
    }
    if (!promptUser) return;

    _didRequestCameraPermission = true;
    final outcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.camera,
    );
    if (!mounted) return;
    _cameraPermissionStatus = await PermissionService.getStatus(
      AppPermissionKind.camera,
    );
    if (_cameraPermissionStatus.hasAccess &&
        outcome == PermissionRequestOutcome.granted) {
      await _initializeCamera(enableAudio: false);
      return;
    }
    setState(() {});
  }

  Future<void> _initializeCamera({required bool enableAudio}) async {
    if (_isInitializingCamera) return;
    setState(() => _isInitializingCamera = true);
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;

      await _controller?.dispose();
      _controller = null;
      _controller = CameraController(
        _cameras[_selectedCameraIndex],
        ResolutionPreset.high,
        enableAudio: enableAudio && !_imageOnlyCapture,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
          _controllerHasAudio = enableAudio && !_imageOnlyCapture;
        });
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
      if (mounted) {
        setState(() => _isInitialized = false);
      }
    } finally {
      if (mounted) {
        setState(() => _isInitializingCamera = false);
      }
    }
  }

  Future<void> _fetchRecentMedia() async {
    if (!_photosPermissionStatus.hasAccess) return;
    final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
      type: _recentsRequestType,
    );
    if (albums.isNotEmpty) {
      final List<AssetEntity> media = await albums.first.getAssetListPaged(
        page: 0,
        size: 20, // Fetch more for selection
      );
      if (mounted) {
        setState(() {
          _recentMedia = media;

          // Pre-select if initialSelectedPaths provided
          if (widget.initialSelectedPaths.isNotEmpty) {
            final List<Future<void>> matchFutures = [];
            for (final asset in media) {
              matchFutures.add(
                asset.file.then((f) {
                  if (f != null &&
                      widget.initialSelectedPaths.any((p) => p == f.path)) {
                    if (mounted) {
                      setState(() {
                        _selectedMedia.add(asset);
                      });
                    }
                  }
                }),
              );
            }
            // Wait for all checks to complete to ensure UI is stable
            Future.wait(matchFutures);
          }
        });
      }
    }
  }

  void _toggleCamera() async {
    if (_cameras.length < 2) return;
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _controller?.dispose();
    _controller = null;
    setState(() {
      _flashMode = FlashMode.off;
    });
    _initializeCamera(enableAudio: _controllerHasAudio);
  }

  Future<bool> _ensureMicrophoneReady() async {
    if (_microphoneGranted && _controllerHasAudio) {
      return true;
    }
    final outcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.microphone,
    );
    if (!mounted || outcome != PermissionRequestOutcome.granted) {
      return false;
    }
    _microphoneGranted = true;
    if (!_controllerHasAudio) {
      await _initializeCamera(enableAudio: true);
    }
    return _controller != null && _isInitialized;
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    FlashMode nextMode;
    if (_isPhotoMode) {
      // Photo modes: off -> always -> auto -> off
      if (_flashMode == FlashMode.off) {
        nextMode = FlashMode.always;
      } else if (_flashMode == FlashMode.always) {
        nextMode = FlashMode.auto;
      } else {
        nextMode = FlashMode.off;
      }
    } else {
      // Video modes: off -> torch -> off (Torch is needed to keep the light on for video)
      if (_flashMode == FlashMode.off ||
          _flashMode == FlashMode.auto ||
          _flashMode == FlashMode.always) {
        nextMode = FlashMode.torch;
      } else {
        nextMode = FlashMode.off;
      }
    }

    try {
      await _controller!.setFlashMode(nextMode);
      setState(() {
        _flashMode = nextMode;
      });
    } catch (e) {
      debugPrint('Error setting flash mode: $e');
      // If torch fails/not supported, try always
      if (nextMode == FlashMode.torch) {
        try {
          await _controller!.setFlashMode(FlashMode.always);
          setState(() {
            _flashMode = FlashMode.always;
          });
        } catch (_) {}
      }
    }
  }

  void _startTimer() {
    _recordSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordSeconds++;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _recordSeconds = 0;
    });
  }

  String _formatDuration(int seconds) {
    final int min = seconds ~/ 60;
    final int sec = seconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  Future<void> _completeSelection(List<XFile> files) async {
    if (files.isEmpty) return;
    if (widget.isAddingMore || widget.mediaFlow != MediaFlow.chat) {
      context.pop(files);
      return;
    }
    final result = await context.push(
      AppRoutes.mediaPreview,
      extra: {
        'files': files,
        'source': MediaPreviewSource.camera,
        'mediaFlow': widget.mediaFlow,
      },
    );
    if (result != null && mounted) {
      context.pop(result);
    }
  }

  Future<void> _openGalleryShortcut() async {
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
      _completeSelection(result.files);
    }
  }

  Future<void> _processSelectionAndNavigate() async {
    if (_selectedMedia.isEmpty || _isProcessing) return;

    setState(() => _isProcessing = true);
    try {
      final List<XFile> files = [];
      for (final asset in _selectedMedia) {
        final file = await asset.file;
        if (file != null) {
          files.add(XFile(file.path));
        }
      }

      if (mounted && files.isNotEmpty) {
        await _completeSelection(files);
        setState(() {
          _selectedMedia.clear();
        });
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _onCapturePressed() async {
    if (!_isInitialized || _controller == null || _isProcessing) return;
    if (_imageOnlyCapture && !_isPhotoMode) return;
    if (_videoOnlyCapture && _isPhotoMode) return;

    if (_isPhotoMode) {
      // Photo capture
      try {
        setState(() => _isProcessing = true);
        final XFile photo = await _controller!.takePicture();
        final List<XFile> allFiles = [photo];

        // Combine with selected media from strip
        for (final asset in _selectedMedia) {
          final file = await asset.file;
          if (file != null) allFiles.add(XFile(file.path));
        }

        if (mounted) _completeSelection(allFiles);
      } catch (e) {
        debugPrint('Error taking photo: $e');
      } finally {
        if (mounted) setState(() => _isProcessing = false);
      }
    } else {
      // Video recording
      if (_isRecording) {
        try {
          setState(() => _isProcessing = true);
          final XFile video = await _controller!.stopVideoRecording();
          _isRecording = false;
          _stopTimer();

          final List<XFile> allFiles = [video];
          // Combine with selected media from strip
          for (final asset in _selectedMedia) {
            final file = await asset.file;
            if (file != null) allFiles.add(XFile(file.path));
          }

          if (mounted) _completeSelection(allFiles);
        } catch (e) {
          debugPrint('Error stopping video recording: $e');
        } finally {
          if (mounted) setState(() => _isProcessing = false);
        }
      } else {
        try {
          final microphoneReady = await _ensureMicrophoneReady();
          if (!microphoneReady || _controller == null) {
            return;
          }
          await _controller!.startVideoRecording();
          setState(() {
            _isRecording = true;
          });
          _startTimer();
        } catch (e) {
          debugPrint('Error starting video recording: $e');
        }
      }
    }
  }

  void _handleMediaTap(AssetEntity asset) async {
    if (_selectedMedia.isNotEmpty || widget.isAddingMore) {
      setState(() {
        if (_selectedMedia.contains(asset)) {
          _selectedMedia.remove(asset);
        } else {
          _selectedMedia.add(asset);
        }
      });
    } else {
      // Single preview immediately (standard start)
      final file = await asset.file;
      if (file != null && mounted) {
        _completeSelection([XFile(file.path)]);
      }
    }
  }

  void _handleMediaLongPress(AssetEntity asset) {
    setState(() {
      _selectedMedia.add(asset);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (!_cameraPermissionStatus.hasAccess) {
      return _buildCameraPermissionState();
    }

    if (_isInitializingCamera || !_isInitialized || _controller == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full screen camera preview (with aspect ratio correction to avoid stretching)
          Positioned.fill(
            child: ClipRect(
              child: Builder(
                builder: (context) {
                  final size = MediaQuery.of(context).size;
                  var scale = _controller!.value.aspectRatio * size.aspectRatio;

                  // If scale < 1, the camera is narrower than the screen
                  // If scale > 1, the camera is wider than the screen
                  // We need to scale it up to cover the full area.
                  if (scale < 1) scale = 1 / scale;

                  return Transform.scale(
                    scale: scale,
                    child: Center(child: CameraPreview(_controller!)),
                  );
                },
              ),
            ),
          ),

          // Top Controls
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
                    onTap: () => context.pop(),
                    icon: Icons.close,
                    size: 24,
                  ),
                  if (!_isPhotoMode)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _formatDuration(_recordSeconds),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 40),
                  if (_cameras.isNotEmpty &&
                      _cameras[_selectedCameraIndex].lensDirection !=
                          CameraLensDirection.front)
                    _circleButton(
                      onTap: _toggleFlash,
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
                    const SizedBox(width: 48), // Spacer to maintain alignment
                ],
              ),
            ),
          ),

          // Bottom Section
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Horizontal dash/separator
                  Center(
                    child: Container(
                      width: 44,
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Recent Media Strip (Horizontal thumbnails)
                  if (_recentMedia.isNotEmpty)
                    SizedBox(
                      height: 84,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        itemCount: _recentMedia.length,
                        itemBuilder: (context, index) {
                          final asset = _recentMedia[index];
                          final isSelected = _selectedMedia.contains(asset);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: GestureDetector(
                              onTap: () => _handleMediaTap(asset),
                              onLongPress: () => _handleMediaLongPress(asset),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: SizedBox(
                                      width: 62,
                                      height: 84,
                                      child: AssetEntityImage(
                                        asset,
                                        isOriginal: false,
                                        thumbnailSize:
                                            const ThumbnailSize.square(250),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.4,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: AppColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Primary Controls
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Gallery button or Done Button
                        if (_selectedMedia.isNotEmpty)
                          GestureDetector(
                            onTap: _processSelectionAndNavigate,
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          )
                        else if (widget.showGalleryShortcut)
                          _circleButton(
                            onTap: _openGalleryShortcut,
                            icon: Iconsax.gallery_copy,
                            size: 26,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.15,
                            ),
                          )
                        else
                          const SizedBox(width: 50, height: 50),

                        // Capture button
                        GestureDetector(
                          onTap: _onCapturePressed,
                          child: Container(
                            width: 86,
                            height: 86,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _isPhotoMode
                                    ? Colors.white
                                    : AppColors.primary,
                              ),
                              child: _isProcessing
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : (_isRecording
                                        ? const Center(
                                            child: Icon(
                                              Icons.stop,
                                              color: Colors.white,
                                              size: 36,
                                            ),
                                          )
                                        : null),
                            ),
                          ),
                        ),

                        // Switch Camera Toggle
                        _circleButton(
                          onTap: _toggleCamera,
                          icon: Icons.cached,
                          size: 26,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Mode Selectors (hidden when picker constrained to image or video only)
                  if (_bothCaptureModes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              // Distance between PHOTO/VIDEO centers with 48px gap
                              transform: Matrix4.translationValues(
                                _isPhotoMode ? -52 : 52,
                                0,
                                0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 56,
                                    child: Center(
                                      child: _modeButton(
                                        l10n.cameraModeVideo.toUpperCase(),
                                        !_isPhotoMode,
                                        () {
                                          if (mounted)
                                            setState(
                                              () => _isPhotoMode = false,
                                            );
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 48),
                                  SizedBox(
                                    width: 56,
                                    child: Center(
                                      child: _modeButton(
                                        l10n.cameraModePhoto.toUpperCase(),
                                        _isPhotoMode,
                                        () {
                                          if (mounted)
                                            setState(() => _isPhotoMode = true);
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Indicator dot below the selected mode
                            Positioned(
                              bottom: -10,
                              child: Container(
                                width: 4,
                                height: 4,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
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
  }

  Widget _circleButton({
    required VoidCallback onTap,
    required IconData icon,
    double size = 24,
    Color backgroundColor = const Color(0xFF2D2D2D),
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor.withValues(alpha: 0.6),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: size),
      ),
    );
  }

  Widget _buildCameraPermissionState() {
    final l10n = context.l10n;
    final primaryLabel = _cameraPermissionStatus.isBlocked
        ? l10n.openSettings
        : (_didRequestCameraPermission ? l10n.tryAgain : l10n.allowAccess);
    final message = _cameraPermissionStatus.isBlocked
        ? l10n.cameraDisabledMessage
        : l10n.cameraScreenPermissionMessage;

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
                  onPressed: () => _prepareCamera(promptUser: true),
                ),
                if (widget.showGalleryShortcut) ...[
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

  Widget _modeButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.35),
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// Simple AssetEntityImage helper (reusing the logic usually found in media picker)
class AssetEntityImage extends StatelessWidget {
  final AssetEntity asset;
  final bool isOriginal;
  final ThumbnailSize? thumbnailSize;
  final BoxFit fit;

  const AssetEntityImage(
    this.asset, {
    super.key,
    this.isOriginal = false,
    this.thumbnailSize,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: asset.thumbnailDataWithSize(
        thumbnailSize ?? const ThumbnailSize.square(200),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          return Image.memory(snapshot.data!, fit: fit);
        }
        return Container(color: Colors.grey.shade900);
      },
    );
  }
}
