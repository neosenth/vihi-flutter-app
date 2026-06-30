import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:vihi/features/chat/domain/media_export_tracker.dart';
import 'package:video_player/video_player.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:pro_video_editor/pro_video_editor.dart' as pve;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/media_picker/camera_capture_result.dart';
import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../../core/services/system_ui_styles.dart';
import '../../../../core/services/video_controller.dart';
import '../../../video_editor/data/video_thumbnail_service.dart';

enum MediaPreviewSource { gallery, camera, document }

class MediaPreviewScreen extends StatefulWidget {
  final List<XFile> files;
  final bool isDocument;
  final MediaPreviewSource source;
  final MediaFlow mediaFlow;

  const MediaPreviewScreen({
    super.key,
    required this.files,
    this.isDocument = false,
    this.source = MediaPreviewSource.gallery,
    this.mediaFlow = MediaFlow.chat,
  });

  @override
  State<MediaPreviewScreen> createState() => _MediaPreviewScreenState();
}

class _MediaPreviewScreenState extends State<MediaPreviewScreen> {
  // We need controllers for videos.
  // Map index -> Controller
  final Map<int, VideoPlayerController> _videoControllers = {};
  final Map<int, ProVideoController> _proVideoControllers = {};
  final Map<int, pve.VideoMetadata> _videoMetadatas = {};
  final Map<int, List<Uint8List>> _videoThumbnails = {};
  final Map<int, List<ImageProvider>> _videoThumbnailsProviders = {};
  final Map<int, TrimDurationSpan> _trimSpans = {};
  final Map<int, String> _videoThumbPaths = {};

  // Editor Keys for each image/video
  final Map<int, GlobalKey<ProImageEditorState>> _editorKeys = {};

  final Map<int, TextEditingController> _captionControllers = {};
  final PageController _pageController = PageController();
  late List<XFile> _files;
  int _currentIndex = 0;
  final Map<int, Completer<void>> _exportCompleters = {};

  // Track active thumbnail generations to prevent redundant work
  // Track active thumbnail generation
  final Map<int, Future<void>> _thumbnailFutures = {};

  // Cache configs to prevent recreation
  final Map<int, ProImageEditorConfigs> _editorConfigs = {};
  final Map<int, bool> _hasFullThumbnails = {};
  final Map<int, String> _futurePaths = {};
  final Object _shutdownHookToken = Object();

  @override
  void initState() {
    super.initState();
    AppShutdownCoordinator.instance.registerShutdownHook(
      _shutdownHookToken,
      _shutdownVideoControllers,
    );
    _files = List.from(widget.files);
    _initializeAllMedia();
    _initializeCurrentPage();
  }

  Future<void> _initializeAllMedia() async {
    for (int i = 0; i < _files.length; i++) {
      final file = _files[i];
      final path = file.path.toLowerCase();
      final isVideo =
          path.endsWith('.mp4') ||
          path.endsWith('.mov') ||
          path.endsWith('.avi');

      if (isVideo) {
        // Just generate the first thumbnail for the bottom strip quickly
        _generateThumbnails(file.path, i, onlyFirst: true);
      }
    }
  }

  void _initializeCurrentPage() {
    if (_files.isEmpty) return;
    final file = _files[_currentIndex];
    final path = file.path.toLowerCase();
    final isVideo =
        path.endsWith('.mp4') || path.endsWith('.mov') || path.endsWith('.avi');

    if (isVideo) {
      if (!_videoControllers.containsKey(_currentIndex)) {
        final controller = createFileVideoController(File(file.path));
        _videoControllers[_currentIndex] = controller;

        initializeVideoController(controller).then((initialized) {
          if (!initialized) {
            return;
          }
          if (mounted) {
            controller.setLooping(true);
            controller.addListener(() {
              if (mounted) setState(() {});
            });
            // Prioritize the current page's thumbnails
            _generateThumbnails(file.path, _currentIndex);
            _initProVideo(_currentIndex, file);
          }
        });
      }
    }
  }

  Future<void> _initProVideo(int index, XFile file) async {
    if (_proVideoControllers.containsKey(index)) return;

    try {
      final videoController = _videoControllers[index];
      if (videoController == null || !videoController.value.isInitialized) {
        return;
      }

      final video = pve.EditorVideo.file(File(file.path));
      final metadata = await pve.ProVideoEditor.instance.getMetadata(video);
      _videoMetadatas[index] = metadata;
      debugPrint(
        '[VideoInit] Meta: ${metadata.resolution}, Rot: ${metadata.rotation}',
      );

      _videoThumbnailsProviders[index] ??= [];
      _videoThumbnails[index] ??= [];

      // 1. FASTEST FIRST FRAME: Generate ONLY the first thumbnail to open the editor.
      // If a full gen is already running, this will still wait, but we'll optimize _generateThumbnails
      // to prioritize the first frame.
      if (_videoThumbnails[index]!.isEmpty) {
        await _generateThumbnails(file.path, index, onlyFirst: true);
      }

      // 2. WHATSAPP EFFECT: Pre-fill immediately.
      if (_videoThumbnailsProviders[index]!.isNotEmpty) {
        final firstThumb = _videoThumbnailsProviders[index]!.first;
        final firstBytes = _videoThumbnails[index]!.first;
        // Ensure we have 8 slots for the trimmer UI.
        while (_videoThumbnailsProviders[index]!.length < 8) {
          _videoThumbnailsProviders[index]!.add(firstThumb);
          _videoThumbnails[index]!.add(firstBytes);
        }
      }

      if (mounted) {
        setState(() {
          _videoMetadatas[index] = metadata;

          final proController = ProVideoController(
            videoPlayer: _buildVideoPlayerSurface(videoController),
            initialResolution: metadata.resolution,
            videoDuration: metadata.duration,
            fileSize: metadata.fileSize,
            thumbnails: _videoThumbnailsProviders[index]!,
          );

          proController.initialize(
            callbacksAudioFunction: () => const AudioEditorCallbacks(),
            callbacksFunction: () => VideoEditorCallbacks(),
            configsFunction: () =>
                _buildEditorConfigs(index + 1, _files.length).videoEditor,
          );

          _proVideoControllers[index] = proController;

          // 3. Background: Replace slots with correctly timed frames.
          _generateThumbnails(file.path, index, thumbCount: 8);
        });
      }
    } catch (e) {
      debugPrint('Error initializing pro video: $e');
    }
  }

  Widget _buildVideoPlayerSurface(VideoPlayerController controller) {
    if (widget.source != MediaPreviewSource.camera) {
      return Center(
        child: AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
      );
    }

    final aspectRatio = controller.value.aspectRatio;
    final portraitAspectRatio = aspectRatio > 1 ? 1 / aspectRatio : aspectRatio;

    return Center(
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.center,
            child: SizedBox(
              width: portraitAspectRatio * 1000,
              height: 1000,
              child: VideoPlayer(controller),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _generateThumbnails(
    String path,
    int index, {
    bool onlyFirst = false,
    int thumbCount = 8,
  }) async {
    if (_hasFullThumbnails[index] == true) return;
    _videoThumbnailsProviders[index] ??= [];
    _videoThumbnails[index] ??= [];

    // If waiting for another generation, wait for it to complete.
    if (_thumbnailFutures.containsKey(index)) {
      await _thumbnailFutures[index];
      if (onlyFirst || _hasFullThumbnails[index] == true) return;
    }

    final completer = Completer<void>();
    _thumbnailFutures[index] = completer.future;

    try {
      int duration =
          _videoControllers[index]?.value.duration.inMilliseconds ?? 0;
      if (duration == 0 && _videoMetadatas.containsKey(index)) {
        duration = _videoMetadatas[index]!.duration.inMilliseconds;
      }

      // First frame should be decent quality for the chat bubble thumbnail
      const int highResWidth = 480;
      const int highResQuality = 75;
      const int lowResWidth = 45;
      const int lowResQuality = 15;

      final iterations = onlyFirst ? 1 : thumbCount;

      if (duration >= 0) {
        final step = iterations > 1 ? duration ~/ thumbCount : 0;

        // Use file-based generation for the first frame so chat upload has a
        // stable thumbnail path, not just in-memory bytes for the editor UI.
        if (!_videoThumbPaths.containsKey(index)) {
          final tempDir = await getTemporaryDirectory();
          final thumbPath = await VideoThumbnailService.thumbnailFile(
            videoPath: path,
            thumbnailDirectory: tempDir.path,
            maxWidth: highResWidth,
            quality: highResQuality,
            timeMs: 0,
          );
          if (thumbPath != null) {
            _videoThumbPaths[index] = thumbPath;
            final data = await File(thumbPath).readAsBytes();
            if (mounted) {
              setState(() {
                if (_videoThumbnails[index]!.isEmpty) {
                  _videoThumbnails[index]!.add(data);
                  _videoThumbnailsProviders[index]!.add(MemoryImage(data));
                } else {
                  _videoThumbnails[index]![0] = data;
                  _videoThumbnailsProviders[index]![0] = MemoryImage(data);
                }
              });
            }
          }
        }

        if (onlyFirst || !mounted) {
          completer.complete();
          return;
        }

        final frameIndexes = <int>[for (int i = 1; i < iterations; i++) i];
        final frames = await VideoThumbnailService.thumbnailDataBatch(
          videoPath: path,
          timeMsList: frameIndexes.map((i) => i * step).toList(),
          maxWidth: lowResWidth,
          quality: lowResQuality,
        );

        if (mounted) {
          setState(() {
            for (int j = 0; j < frameIndexes.length; j++) {
              final data = j < frames.length ? frames[j] : null;
              if (data == null) continue;
              final frameIndex = frameIndexes[j];
              if (frameIndex < _videoThumbnails[index]!.length) {
                _videoThumbnails[index]![frameIndex] = data;
                _videoThumbnailsProviders[index]![frameIndex] = MemoryImage(
                  data,
                );
              } else {
                while (_videoThumbnails[index]!.length < frameIndex) {
                  final fallback = _videoThumbnails[index]!.isNotEmpty
                      ? _videoThumbnails[index]!.first
                      : data;
                  _videoThumbnails[index]!.add(fallback);
                  _videoThumbnailsProviders[index]!.add(MemoryImage(fallback));
                }
                _videoThumbnails[index]!.add(data);
                _videoThumbnailsProviders[index]!.add(MemoryImage(data));
              }
            }
          });
        }
        if (!onlyFirst && iterations > 1 && mounted) {
          _hasFullThumbnails[index] = true;
        }
      }
      completer.complete();
    } catch (e) {
      debugPrint('Error generating thumbnails for $index: $e');
      if (!completer.isCompleted) completer.complete();
    } finally {
      _thumbnailFutures.remove(index);
    }
  }

  Future<void> _shutdownVideoControllers() async {
    final controllers = List<VideoPlayerController>.from(
      _videoControllers.values,
    );
    final proControllers = List<ProVideoController>.from(
      _proVideoControllers.values,
    );
    _videoControllers.clear();
    _proVideoControllers.clear();
    if (mounted) {
      setState(() {});
    }
    for (final controller in proControllers) {
      controller.dispose();
    }
    for (final controller in controllers) {
      await disposeVideoController(controller);
    }
  }

  void _onPageChanged(int index) {
    // Pause all other videos
    _videoControllers.forEach((key, controller) {
      if (key != index && controller.value.isPlaying) {
        unawaited(pauseVideoController(controller));
      }
    });

    setState(() {
      _currentIndex = index;
    });
    _initializeCurrentPage();

    // Ensure pro video is initialized for current page if not already
    final file = _files[index];
    final path = file.path.toLowerCase();
    final isVideo =
        path.endsWith('.mp4') || path.endsWith('.mov') || path.endsWith('.avi');
    if (isVideo && !_proVideoControllers.containsKey(index)) {
      _initProVideo(index, file);
    }

    // Force rebuild for caption controller update
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppShutdownCoordinator.instance.unregisterShutdownHook(_shutdownHookToken);
    final controllers = List<VideoPlayerController>.from(
      _videoControllers.values,
    );
    _videoControllers.clear();
    for (final controller in controllers) {
      disposeVideoControllerSoon(controller, pauseFirst: true);
    }
    for (var controller in _proVideoControllers.values) {
      controller.dispose();
    }
    for (var controller in _captionControllers.values) {
      controller.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onSend() async {
    final List<String> captions = List<String>.generate(
      _files.length,
      (index) => _captionControllers[index]?.text ?? '',
    );

    final tempDir = await getTemporaryDirectory();

    final List<XFile> resultFiles = List.from(_files);
    final List<Future<void>> imageWaitFutures = [];

    // Trigger export for all modified editors
    for (int i = 0; i < _files.length; i++) {
      final editor = _editorKeys[i]?.currentState;
      final file = _files[i];
      final isVideo =
          file.path.toLowerCase().endsWith('.mp4') ||
          file.path.toLowerCase().endsWith('.mov') ||
          file.path.toLowerCase().endsWith('.avi');

      bool needsExport = false;
      if (editor != null && editor.canUndo) {
        needsExport = true;
      } else if (isVideo && _trimSpans.containsKey(i)) {
        needsExport = true;
      }

      if (needsExport && editor != null) {
        // Pre-calculate the path where the media WILL be saved
        final fileName = file.path.split('/').last;
        final nameWithoutExt = fileName.contains('.')
            ? fileName.substring(0, fileName.lastIndexOf('.'))
            : fileName;
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final ext = isVideo ? 'mp4' : 'jpg';
        final futurePath =
            '${tempDir.path}/${nameWithoutExt}_edited_${timestamp}_$i.$ext';

        _futurePaths[i] = futurePath;

        // Register a completer with the tracker so ChatScreen knows to wait for this path
        final completer = Completer<void>();
        _exportCompleters[i] = completer;
        MediaExportTracker.register(futurePath, completer.future);

        // Update the result file path immediately so ChatScreen receives the target path
        resultFiles[i] = XFile(futurePath);

        // For images, use the original as a temporary thumbnail while rendering
        if (!isVideo) {
          _videoThumbPaths[i] = file.path;
          imageWaitFutures.add(completer.future);
        }

        // Trigger the export task.
        editor.doneEditing();
      }
    }

    if (imageWaitFutures.isNotEmpty) {
      debugPrint(
        '[MediaPreview] Waiting for ${imageWaitFutures.length} images...',
      );
      try {
        await Future.wait(
          imageWaitFutures,
        ).timeout(const Duration(seconds: 5), onTimeout: () => []);
      } catch (e) {
        debugPrint('[MediaPreview] Image export wait error/timeout: $e');
      }
    }

    if (mounted) {
      debugPrint(
        '[MediaPreview] Popping with ${resultFiles.length} files. Tracks: ${_futurePaths.values}',
      );
      // Give the editors a tiny moment to acknowledge doneEditing() before disposition
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        context.pop({
          'files': resultFiles,
          'captions': captions,
          'videoThumbnails': _videoThumbPaths,
          'source': widget.source,
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Media Preview PageView
          Padding(
            padding: const EdgeInsets.only(top: 80, bottom: 100),
            child: PageView.builder(
              controller: _pageController,
              physics:
                  (_editorKeys[_currentIndex]?.currentState?.isSubEditorOpen ??
                      false)
                  ? const NeverScrollableScrollPhysics()
                  : const AlwaysScrollableScrollPhysics(),
              itemCount: _files.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                final file = _files[index];
                if (widget.isDocument) {
                  return _buildDocumentPreview(file);
                }
                final path = file.path.toLowerCase();
                final isVideo =
                    path.endsWith('.mp4') ||
                    path.endsWith('.mov') ||
                    path.endsWith('.avi');

                if (isVideo) {
                  final proController = _proVideoControllers[index];
                  if (proController != null) {
                    _editorKeys[index] ??= GlobalKey<ProImageEditorState>();
                    // Removed KeepAliveWrapper and HeroMode for exact match
                    if (index != _currentIndex) return const SizedBox.shrink();

                    return Theme(
                      data: Theme.of(context).copyWith(),
                      child: ShaderMask(
                        shaderCallback: (rect) {
                          return const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black, Colors.white],
                            stops: [0.15, 0.2],
                          ).createShader(rect);
                        },
                        blendMode: BlendMode.dstIn,
                        child: ProImageEditor.video(
                          proController,
                          key: _editorKeys[index],
                          callbacks: ProImageEditorCallbacks(
                            mainEditorCallbacks: MainEditorCallbacks(
                              onUpdateUI: () {
                                if (mounted) setState(() {});
                              },
                            ),
                            videoEditorCallbacks: VideoEditorCallbacks(
                              onTrimSpanEnd: (span) {
                                setState(() {
                                  _trimSpans[index] = span;
                                });
                              },
                            ),
                            onCompleteWithParameters: (parameters) async {
                              await _saveVideo(index, parameters);
                            },
                          ),
                          configs: _buildEditorConfigs(
                            index + 1,
                            _files.length,
                          ),
                        ),
                      ),
                    );
                  } else {
                    // Removed CircularProgressIndicator for instant feel.
                    // Show the video directly while the editor controller initializes.
                    final controller = _videoControllers[index];
                    if (controller != null && controller.value.isInitialized) {
                      return _buildVideoPlayerSurface(controller);
                    }
                    return const SizedBox.shrink();
                  }
                } else {
                  _editorKeys[index] ??= GlobalKey<ProImageEditorState>();
                  return KeepAliveWrapper(
                    child: HeroMode(
                      enabled: index == _currentIndex,
                      child: ProImageEditor.file(
                        File(file.path),
                        key: _editorKeys[index],
                        callbacks: ProImageEditorCallbacks(
                          mainEditorCallbacks: MainEditorCallbacks(
                            onUpdateUI: () {
                              if (mounted) setState(() {});
                            },
                          ),
                          onImageEditingComplete: (bytes) async {
                            try {
                              final path =
                                  _futurePaths[index] ??
                                  '${(await getTemporaryDirectory()).path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg';
                              await File(path).writeAsBytes(bytes);
                              if (mounted) {
                                setState(() {
                                  _files[index] = XFile(path);
                                });
                              }
                            } catch (e) {
                              debugPrint(
                                '[CameraPreview] Error auto-saving image: $e',
                              );
                            } finally {
                              final completer = _exportCompleters.remove(index);
                              if (completer != null && !completer.isCompleted) {
                                completer.complete();
                              }
                            }
                          },
                        ),
                        configs: _buildEditorConfigs(index + 1, _files.length),
                      ),
                    ),
                  );
                }
              },
            ),
          ),

          // Layers Overlay (If any editor has sub-editor open, hide our UI)
          Builder(
            builder: (context) {
              final activeEditor = _editorKeys[_currentIndex]?.currentState;
              final isSubEditorOpen = activeEditor?.isSubEditorOpen ?? false;

              if (isSubEditorOpen) return const SizedBox.shrink();

              return Stack(
                children: [
                  // Play/Pause Overlay for Video
                  if (_videoControllers[_currentIndex] != null)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          setState(() {
                            final controller =
                                _videoControllers[_currentIndex]!;
                            if (controller.value.isPlaying) {
                              unawaited(pauseVideoController(controller));
                            } else {
                              unawaited(playVideoController(controller));
                            }
                          });
                        },
                        child: const SizedBox.expand(),
                      ),
                    ),

                  // Top Shadow Overlay
                  // Top Shadow Overlay (Gradient only, ignore clicks)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 150,
                    child: IgnorePointer(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black87, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Top Buttons (Interactive)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _topButton(
                                  onTap: () => Navigator.pop(context, _files),
                                  icon: Icons.close,
                                ),
                                if (!widget.isDocument)
                                  Row(
                                    children: [
                                      if (activeEditor?.canUndo ?? false)
                                        _topButton(
                                          onTap: () =>
                                              activeEditor?.undoAction(),
                                          icon: Iconsax.undo_copy,
                                        ),
                                      if (activeEditor?.canUndo ?? false)
                                        const SizedBox(width: 8),
                                      if (activeEditor?.canRedo ?? false)
                                        _topButton(
                                          onTap: () =>
                                              activeEditor?.redoAction(),
                                          icon: Iconsax.redo_copy,
                                        ),
                                      if (activeEditor?.canRedo ?? false)
                                        const SizedBox(width: 8),
                                      _topButton(
                                        onTap: () => activeEditor
                                            ?.openCropRotateEditor(),
                                        icon: Iconsax.frame_copy,
                                      ),
                                      const SizedBox(width: 8),
                                      _topButton(
                                        onTap: () =>
                                            activeEditor?.openTextEditor(),
                                        icon: Iconsax.text_copy,
                                      ),
                                      const SizedBox(width: 8),
                                      _topButton(
                                        onTap: () =>
                                            activeEditor?.openPaintEditor(),
                                        icon: Iconsax.brush_1_copy,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Bottom Shadow Overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 250,
                    child: IgnorePointer(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black87, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Bottom Bar (Thumbnails + Caption + Send)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Thumbnail strip
                            if (_files.isNotEmpty)
                              Container(
                                height: 60,
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _files.length,
                                  itemBuilder: (context, index) {
                                    final file = _files[index];
                                    final isActive = index == _currentIndex;
                                    final path = file.path.toLowerCase();
                                    final isVideo =
                                        path.endsWith('.mp4') ||
                                        path.endsWith('.mov') ||
                                        path.endsWith('.avi');

                                    return GestureDetector(
                                      onTap: () {
                                        _pageController.animateToPage(
                                          index,
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeInOut,
                                        );
                                      },
                                      child: Container(
                                        width: 60,
                                        height: 60,
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: isActive
                                                ? Colors.white
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: isVideo
                                                  ? (_videoThumbnails[index]
                                                                ?.isNotEmpty ??
                                                            false)
                                                        ? Image.memory(
                                                            _videoThumbnails[index]!
                                                                .first,
                                                            fit: BoxFit.cover,
                                                          )
                                                        : Container(
                                                            color:
                                                                Colors.black54,
                                                            child: const Icon(
                                                              Icons
                                                                  .play_circle_outline,
                                                              color:
                                                                  Colors.white,
                                                              size: 24,
                                                            ),
                                                          )
                                                  : Image.file(
                                                      File(file.path),
                                                      fit: BoxFit.cover,
                                                    ),
                                            ),
                                            // Delete icon only on active thumbnail
                                            if (isActive)
                                              Positioned(
                                                top: 2,
                                                right: 2,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      // 1. Dispose the specific controller being removed
                                                      final removedController =
                                                          _videoControllers[index];
                                                      _videoControllers.remove(
                                                        index,
                                                      );
                                                      disposeVideoControllerSoon(
                                                        removedController,
                                                        pauseFirst: true,
                                                      );
                                                      _proVideoControllers[index]
                                                          ?.dispose();

                                                      // 2. Remove the file
                                                      _files.removeAt(index);

                                                      // 3. Rebuild all index-based maps
                                                      final newVideoControllers =
                                                          <
                                                            int,
                                                            VideoPlayerController
                                                          >{};
                                                      final newProVideoControllers =
                                                          <
                                                            int,
                                                            ProVideoController
                                                          >{};
                                                      final newVideoMetadatas =
                                                          <
                                                            int,
                                                            pve.VideoMetadata
                                                          >{};
                                                      final newVideoThumbnails =
                                                          <
                                                            int,
                                                            List<Uint8List>
                                                          >{};
                                                      final newVideoThumbnailsProviders =
                                                          <
                                                            int,
                                                            List<ImageProvider>
                                                          >{};
                                                      final newTrimSpans =
                                                          <
                                                            int,
                                                            TrimDurationSpan
                                                          >{};
                                                      final newEditorKeys =
                                                          <
                                                            int,
                                                            GlobalKey<
                                                              ProImageEditorState
                                                            >
                                                          >{};
                                                      final newVideoThumbPaths =
                                                          <int, String>{};

                                                      for (
                                                        int i = 0;
                                                        i < _files.length;
                                                        i++
                                                      ) {
                                                        final oldIdx = i < index
                                                            ? i
                                                            : i + 1;

                                                        if (_videoControllers
                                                            .containsKey(
                                                              oldIdx,
                                                            )) {
                                                          newVideoControllers[i] =
                                                              _videoControllers[oldIdx]!;
                                                        }
                                                        if (_proVideoControllers
                                                            .containsKey(
                                                              oldIdx,
                                                            )) {
                                                          newProVideoControllers[i] =
                                                              _proVideoControllers[oldIdx]!;
                                                        }
                                                        if (_videoMetadatas
                                                            .containsKey(
                                                              oldIdx,
                                                            )) {
                                                          newVideoMetadatas[i] =
                                                              _videoMetadatas[oldIdx]!;
                                                        }
                                                        if (_videoThumbnails
                                                            .containsKey(
                                                              oldIdx,
                                                            )) {
                                                          newVideoThumbnails[i] =
                                                              _videoThumbnails[oldIdx]!;
                                                        }
                                                        if (_videoThumbnailsProviders
                                                            .containsKey(
                                                              oldIdx,
                                                            )) {
                                                          newVideoThumbnailsProviders[i] =
                                                              _videoThumbnailsProviders[oldIdx]!;
                                                        }
                                                        if (_trimSpans
                                                            .containsKey(
                                                              oldIdx,
                                                            )) {
                                                          newTrimSpans[i] =
                                                              _trimSpans[oldIdx]!;
                                                        }
                                                        if (_editorKeys
                                                            .containsKey(
                                                              oldIdx,
                                                            )) {
                                                          newEditorKeys[i] =
                                                              _editorKeys[oldIdx]!;
                                                        }
                                                        if (_videoThumbPaths
                                                            .containsKey(
                                                              oldIdx,
                                                            )) {
                                                          newVideoThumbPaths[i] =
                                                              _videoThumbPaths[oldIdx]!;
                                                        }
                                                      }

                                                      // Clear and update all maps
                                                      _videoControllers.clear();
                                                      _videoControllers.addAll(
                                                        newVideoControllers,
                                                      );
                                                      _proVideoControllers
                                                          .clear();
                                                      _proVideoControllers.addAll(
                                                        newProVideoControllers,
                                                      );
                                                      _videoMetadatas.clear();
                                                      _videoMetadatas.addAll(
                                                        newVideoMetadatas,
                                                      );
                                                      _videoThumbnails.clear();
                                                      _videoThumbnails.addAll(
                                                        newVideoThumbnails,
                                                      );
                                                      _videoThumbnailsProviders
                                                          .clear();
                                                      _videoThumbnailsProviders
                                                          .addAll(
                                                            newVideoThumbnailsProviders,
                                                          );
                                                      _trimSpans.clear();
                                                      _trimSpans.addAll(
                                                        newTrimSpans,
                                                      );
                                                      _editorKeys.clear();
                                                      _editorKeys.addAll(
                                                        newEditorKeys,
                                                      );
                                                      _videoThumbPaths.clear();
                                                      _videoThumbPaths.addAll(
                                                        newVideoThumbPaths,
                                                      );

                                                      // 5. Check if all files are gone
                                                      if (_files.isEmpty) {
                                                        Navigator.pop(
                                                          context,
                                                          _files,
                                                        );
                                                        return;
                                                      }

                                                      // 6. Adjust current index
                                                      if (_currentIndex >=
                                                          _files.length) {
                                                        _currentIndex =
                                                            _files.length - 1;
                                                      }

                                                      // Sync PageController and re-init
                                                      WidgetsBinding.instance
                                                          .addPostFrameCallback((
                                                            _,
                                                          ) {
                                                            if (_pageController
                                                                .hasClients) {
                                                              _pageController
                                                                  .jumpToPage(
                                                                    _currentIndex,
                                                                  );
                                                            }
                                                            _initializeCurrentPage();
                                                          });
                                                    });
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(2),
                                                    decoration:
                                                        const BoxDecoration(
                                                          color: Colors.black54,
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                    child: const Icon(
                                                      Icons.close,
                                                      size: 14,
                                                      color: Colors.white,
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

                            // Caption and Send button
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF262A30),
                                      borderRadius: BorderRadius.circular(27),
                                    ),
                                    child: Row(
                                      children: [
                                        GestureDetector(
                                          onTap: _addMoreMedia,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 16,
                                              right: 12,
                                            ),
                                            child: Icon(
                                              widget.isDocument
                                                  ? Iconsax.document_copy
                                                  : Iconsax.gallery_add_copy,
                                              color: Colors.white,
                                              size: 24,
                                            ),
                                          ),
                                        ),
                                        if (widget.mediaFlow == MediaFlow.chat)
                                          Expanded(
                                            child: TextField(
                                              controller: _captionControllers
                                                  .putIfAbsent(
                                                    _currentIndex,
                                                    () =>
                                                        TextEditingController(),
                                                  ),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                              ),
                                              decoration: InputDecoration(
                                                hintText:
                                                    context.l10n.addCaptionHint,
                                                hintStyle: const TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 15,
                                                ),
                                                border: InputBorder.none,
                                                enabledBorder: InputBorder.none,
                                                focusedBorder: InputBorder.none,
                                                errorBorder: InputBorder.none,
                                                focusedErrorBorder:
                                                    InputBorder.none,
                                                isDense: true,
                                                contentPadding: EdgeInsets.only(
                                                  right: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                GestureDetector(
                                  onTap: _onSend,
                                  child: Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: context.colors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Iconsax.send_1_copy,
                                      color: Colors.white,
                                      size: 26,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentPreview(XFile file) {
    final fileName = file.name;
    final extension = fileName.split('.').last.toLowerCase();

    IconData iconData = Iconsax.document_copy;

    if (['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(extension)) {
      iconData = Iconsax.image_copy;
    } else if (['mp4', 'mov', 'avi'].contains(extension)) {
      iconData = Iconsax.video_play_copy;
    } else if (extension == 'pdf') {
      iconData = Iconsax.document_text_copy;
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Icon(iconData, size: 72, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              fileName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<int>(
            future: File(file.path).length(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final bytes = snapshot.data!;
                String sizeText;
                if (bytes < 1024) {
                  sizeText = '$bytes B';
                } else if (bytes < 1024 * 1024) {
                  sizeText = '${(bytes / 1024).toStringAsFixed(1)} KB';
                } else {
                  sizeText = '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
                }
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    sizeText,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  ProImageEditorConfigs _buildEditorConfigs(int index, int total) {
    if (_editorConfigs.containsKey(index)) {
      return _editorConfigs[index]!;
    }

    final config = ProImageEditorConfigs(
      designMode: ImageEditorDesignMode.material,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF00FF00),
        canvasColor: Colors.transparent,
        cardColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: const Color(0xFF00FF00),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor:
              Colors.black, // Keep App Bar Black for UI aesthetics if visible
          foregroundColor: Colors.white,
          elevation: 0,
          systemOverlayStyle: VihiSystemUiStyles.darkFullscreen,
        ),
        dialogTheme: DialogThemeData(backgroundColor: const Color(0xFF00FF00)),
      ),
      mainEditor: MainEditorConfigs(
        widgets: MainEditorWidgets(
          appBar: (editor, rebuildStream) => null,
          bottomBar: (editor, rebuildStream, key) => ReactiveWidget(
            stream: rebuildStream,
            builder: (_) => const SizedBox.shrink(),
          ),
        ),
      ),
      i18n: const I18n(doneLoadingMsg: '', importStateHistoryMsg: ''),
      dialogConfigs: DialogConfigs(
        widgets: DialogWidgets(
          loadingDialog: (msg, configs) => const SizedBox.shrink(),
        ),
      ),
      textEditor: TextEditorConfigs(
        initFontSize: 24.0,
        widgets: TextEditorWidgets(
          appBar: (editor, rebuildStream) => ReactiveAppbar(
            stream: rebuildStream,
            builder: (_) => PreferredSize(
              preferredSize: const Size.fromHeight(80),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _topButton(
                        onTap: () => editor.close(),
                        icon: Icons.close,
                      ),
                      _topButton(onTap: () => editor.done(), icon: Icons.check),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      paintEditor: PaintEditorConfigs(
        widgets: PaintEditorWidgets(
          appBar: (editor, rebuildStream) => ReactiveAppbar(
            stream: rebuildStream,
            builder: (_) => PreferredSize(
              preferredSize: const Size.fromHeight(80),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _topButton(
                        onTap: () => editor.close(),
                        icon: Iconsax.arrow_left_2_copy,
                      ),
                      Row(
                        children: [
                          _topButton(
                            onTap: () => editor.undoAction(),
                            icon: Iconsax.undo_copy,
                          ),
                          const SizedBox(width: 8),
                          _topButton(
                            onTap: () => editor.redoAction(),
                            icon: Iconsax.redo_copy,
                          ),
                          const SizedBox(width: 8),
                          _topButton(
                            onTap: () => editor.done(),
                            icon: Icons.check,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      cropRotateEditor: CropRotateEditorConfigs(
        widgets: CropRotateEditorWidgets(
          appBar: (editor, rebuildStream) => ReactiveAppbar(
            stream: rebuildStream,
            builder: (_) => PreferredSize(
              preferredSize: const Size.fromHeight(80),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _topButton(
                        onTap: () => editor.close(),
                        icon: Iconsax.arrow_left_2_copy,
                      ),
                      Row(
                        children: [
                          _topButton(
                            onTap: () => editor.undoAction(),
                            icon: Iconsax.undo_copy,
                          ),
                          const SizedBox(width: 8),
                          _topButton(
                            onTap: () => editor.redoAction(),
                            icon: Iconsax.redo_copy,
                          ),
                          const SizedBox(width: 8),
                          _topButton(
                            onTap: () => editor.done(),
                            icon: Icons.check,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      videoEditor: VideoEditorConfigs(
        initialMuted: false,
        initialPlay: true,
        isAudioSupported: true,
        controlsPosition: VideoEditorControlPosition.top,
        minTrimDuration: const Duration(milliseconds: 500),
        widgets: VideoEditorWidgets(
          playButton: (_) => const SizedBox.shrink(),
          muteButton: (_) => const SizedBox.shrink(),
          trimDurationInfo: (_) => const SizedBox.shrink(),
          infoBanner: (_) => const SizedBox.shrink(),
          trimBar: widget.isDocument ? const SizedBox.shrink() : null,
        ),
      ),
    );

    _editorConfigs[index] = config;
    return config;
  }

  Future<void> _addMoreMedia() async {
    List<XFile> newPicked = [];

    switch (widget.source) {
      case MediaPreviewSource.document:
        final result = await FilePicker.platform.pickFiles(allowMultiple: true);
        if (result != null) {
          newPicked = result.files
              .where((f) => f.path != null)
              .map((f) => XFile(f.path!))
              .toList();
        }
        break;

      case MediaPreviewSource.gallery:
        final result = await MediaPickerBottomSheet.show(
          context,
          config: widget.mediaFlow == MediaFlow.chat
              ? MediaPickerConfig.chat(
                  skipPreview: true,
                  initialSelectedPaths: _files.map((f) => f.path).toList(),
                )
              : MediaPickerConfig(
                  flow: widget.mediaFlow,
                  maxSelection: 30,
                  skipPreview: true,
                  initialSelectedPaths: _files.map((f) => f.path).toList(),
                ),
        );
        if (result != null && result.files.isNotEmpty) {
          newPicked = result.files;
        }
        break;

      case MediaPreviewSource.camera:
        final result = await context.push<CameraCaptureResult>(
          AppRoutes.camera,
          extra: {
            'isAddingMore': true,
            'initialSelectedPaths': _files.map((f) => f.path).toList(),
            'mediaFlow': widget.mediaFlow,
          },
        );
        if (result != null && result.files.isNotEmpty) {
          newPicked = result.files;
        }
        break;
    }

    if (newPicked.isNotEmpty) {
      setState(() {
        final existingPaths = _files.map((f) => f.path).toSet();
        for (var file in newPicked) {
          if (!existingPaths.contains(file.path)) {
            _files.add(file);
            existingPaths.add(file.path);
          }
        }
      });
      _initializeAllMedia();
    }
  }

  Future<void> _saveVideo(int index, CompleteParameters parameters) async {
    final file = _files[index];
    final metadata = _videoMetadatas[index];
    debugPrint(
      '[VideoExport] Starting for index $index, meta exists: ${metadata != null}',
    );
    if (metadata == null) return;

    try {
      final tempDir = await getTemporaryDirectory();
      final fileName = file.path.split('/').last;
      final nameWithoutExt = fileName.contains('.')
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;
      final newPath =
          _futurePaths[index] ??
          '${tempDir.path}/${nameWithoutExt}_edited_${DateTime.now().millisecondsSinceEpoch}.mp4';

      final exportTaskId = 'export_${DateTime.now().millisecondsSinceEpoch}';

      final trimSpan = _trimSpans[index];

      var srcW = metadata.resolution.width.toInt();
      var srcH = metadata.resolution.height.toInt();

      if (metadata.rotation % 180 == 90) {
        final temp = srcW;
        srcW = srcH;
        srcH = temp;
      }

      final int cropX = (parameters.cropX ?? 0).toInt().clamp(0, srcW - 1);
      final int cropY = (parameters.cropY ?? 0).toInt().clamp(0, srcH - 1);
      final int cropW = (parameters.cropWidth ?? srcW).toInt().clamp(
        1,
        srcW - cropX,
      );
      final int cropH = (parameters.cropHeight ?? srcH).toInt().clamp(
        1,
        srcH - cropY,
      );

      // Scale to fit max 1080p (preserve aspect, no cropping/letterboxing).
      // Unlike post creation (which enforces 9:16), chat media should respect original aspect.
      int targetW = 1080;
      int targetH = 1920;

      double aspectRatio = srcW / srcH;
      if (srcW > srcH) {
        // Landscape
        targetW = 1080;
        targetH = (1080 / aspectRatio).round();
      } else {
        // Portrait or Square
        // Cap height at 1920, width at 1080
        targetH = 1920;
        targetW = (1920 * aspectRatio).round();
        if (targetW > 1080) {
          targetW = 1080;
          targetH = (1080 / aspectRatio).round();
        }
      }

      final double scaleW = cropW > 0 ? targetW / cropW : 1.0;
      final double scaleH = cropH > 0 ? targetH / cropH : 1.0;
      final double scaleFit = (scaleW < scaleH) ? scaleW : scaleH;

      // Force output dimensions to be even numbers to prevent encoder artifacts
      int finalWidth = (cropW * scaleFit).round();
      if (finalWidth % 2 != 0) finalWidth--;

      int finalHeight = (cropH * scaleFit).round();
      if (finalHeight % 2 != 0) finalHeight--;

      // Protect against degenerate dimensions
      if (finalWidth < 2) finalWidth = 2;
      if (finalHeight < 2) finalHeight = 2;

      // Recalculate exact scales to hit the even target
      final double scaleX = finalWidth / cropW;
      final double scaleY = finalHeight / cropH;

      // Pause preview player before background render to avoid context conflicts
      if (_videoControllers[index]?.value.isPlaying ?? false) {
        await pauseVideoController(_videoControllers[index]);
      }

      final exportModel = pve.VideoRenderData(
        id: exportTaskId,
        videoSegments: [
          pve.VideoSegment(
            video: pve.EditorVideo.file(File(file.path)),
            startTime: (trimSpan != null && trimSpan.start < trimSpan.end)
                ? trimSpan.start
                : Duration.zero,
            endTime: (trimSpan != null && trimSpan.start < trimSpan.end)
                ? trimSpan.end
                : (metadata.duration > Duration.zero
                      ? metadata.duration
                      : (_videoControllers[index]?.value.duration ??
                            Duration.zero)),
          ),
        ],
        outputFormat: pve.VideoOutputFormat.mp4,
        enableAudio: true,
        startTime: (trimSpan != null && trimSpan.start < trimSpan.end)
            ? trimSpan.start
            : Duration.zero,
        endTime: (trimSpan != null && trimSpan.start < trimSpan.end)
            ? trimSpan.end
            : (metadata.duration > Duration.zero
                  ? metadata.duration
                  : (_videoControllers[index]?.value.duration ??
                        Duration.zero)),
        imageLayers: parameters.image.isNotEmpty
            ? [
                pve.ImageLayer(
                  image: pve.EditorLayerImage.memory(parameters.image),
                ),
              ]
            : const [],
        blur: parameters.blur,
        colorFilters: parameters.colorFilters
            .map((matrix) => pve.ColorFilter(matrix: matrix))
            .toList(),
        transform: pve.ExportTransform(
          width: cropW & ~1,
          height: cropH & ~1,
          rotateTurns: parameters.rotateTurns,
          x: cropX & ~1,
          y: cropY & ~1,
          flipX: parameters.flipX,
          flipY: parameters.flipY,
          scaleX: scaleX,
          scaleY: scaleY,
        ),
      );

      debugPrint('[VideoExport] Path: ${file.path}');
      debugPrint(
        '[VideoExport] Source: ${srcW}x$srcH, Rot: ${metadata.rotation}',
      );
      debugPrint('[VideoExport] Crop: ${cropW}x$cropH at ($cropX, $cropY)');
      debugPrint(
        '[VideoExport] Scale: $scaleX, Turned: ${parameters.rotateTurns}',
      );
      debugPrint('[VideoExport] Image bytes: ${parameters.image.length}');

      final queue = BackgroundMediaQueue.instance;
      final task = await queue.enqueueProcessing(
        tag: 'chat_export',
        execute: (onProgress) async {
          final renderedPath = await pve.ProVideoEditor.instance
              .renderVideoToFile(newPath, exportModel);
          final resultFile = File(renderedPath);
          if (!resultFile.existsSync() || await resultFile.length() == 0) {
            return ProcessingResult(error: 'Rendered file is missing or empty');
          }
          return ProcessingResult(outputPath: renderedPath);
        },
      );

      final completed = await queue.awaitTask(task.id);
      if (completed.status != MediaTaskStatus.completed) {
        debugPrint(
          '[VideoExport] Error: ProcessingTask failed: ${completed.error}',
        );
        final completer = _exportCompleters.remove(index);
        if (completer != null && !completer.isCompleted) {
          completer.complete();
        }
        return;
      }

      final resultPath = newPath;

      // Show original video at high quality during render in the thumbnail strip
      // We already have a thumb path for original, but let's ensure it's there
      if (!_videoThumbPaths.containsKey(index)) {
        try {
          final highResData = await VideoThumbnailService.thumbnailData(
            videoPath: file.path,
            maxWidth: 480,
            quality: 75,
            timeMs: 0,
          );
          if (highResData != null && mounted) {
            setState(() {
              if (_videoThumbnails[index] != null &&
                  _videoThumbnails[index]!.isNotEmpty) {
                _videoThumbnails[index]![0] = highResData;
                _videoThumbnailsProviders[index]![0] = MemoryImage(highResData);
              }
            });
          }
        } catch (e) {
          debugPrint('Error generating high-res original thumb: $e');
        }
      }

      // Update file list with the target path after render is done
      _files[index] = XFile(resultPath);

      // Generate a high-quality thumbnail from the RENDERED video
      try {
        final renderedThumb = await VideoThumbnailService.thumbnailFile(
          videoPath: resultPath,
          thumbnailDirectory: tempDir.path,
          maxWidth: 1280, // High quality for backend
          quality: 85,
        );
        if (renderedThumb != null) {
          // Generate blurred thumbnail for the chat bubble
          try {
            final File thumbFile = File(renderedThumb);
            final Uint8List thumbBytes = await thumbFile.readAsBytes();
            final img.Image? originalImage = img.decodeImage(thumbBytes);

            if (originalImage != null) {
              // Apply gaussian blur
              final img.Image blurredImage = img.gaussianBlur(
                originalImage,
                radius: 15,
              );

              final String blurredPath =
                  '${tempDir.path}/${nameWithoutExt}_blurred_${DateTime.now().millisecondsSinceEpoch}.jpg';
              final File blurredFile = File(blurredPath);
              await blurredFile.writeAsBytes(
                img.encodeJpg(blurredImage, quality: 85),
              );

              // Update the path to point to the blurred thumbnail for export
              _videoThumbPaths[index] = blurredPath;
            } else {
              // Fallback to clear thumbnail if decoding fails
              _videoThumbPaths[index] = renderedThumb;
            }
          } catch (e) {
            debugPrint('Error generating blurred thumbnail: $e');
            _videoThumbPaths[index] = renderedThumb;
          }

          // Also update the UI thumbnail strip with the rendered version (clear, not blurred)
          final renderedData = await File(renderedThumb).readAsBytes();
          if (mounted) {
            setState(() {
              if (_videoThumbnails[index] != null &&
                  _videoThumbnails[index]!.isNotEmpty) {
                _videoThumbnails[index]![0] = renderedData;
                _videoThumbnailsProviders[index]![0] = MemoryImage(
                  renderedData,
                );
              }
            });
          }
        }
      } catch (e) {
        debugPrint('Error generating rendered thumbnail: $e');
      }

      // Signal that we are "done" for the UI
      final completer = _exportCompleters.remove(index);
      if (completer != null && !completer.isCompleted) {
        completer.complete();
      }

      if (mounted) {
        setState(() {
          // Invalidate video controllers so they reload with new file if we didn't pop
          _proVideoControllers.remove(index);
          final removedController = _videoControllers.remove(index);
          disposeVideoControllerSoon(removedController, pauseFirst: true);
          // Don't remove thumbnails entirely as we just updated the first one with high quality
        });
        _initializeCurrentPage();
      }
    } catch (e) {
      debugPrint('[CameraPreview] Video auto-save error: $e');
      // If we failed, make sure to complete so we don't hang
      final completer = _exportCompleters.remove(index);
      if (completer != null && !completer.isCompleted) {
        completer.complete();
      }
    }
  }

  Widget _topButton({
    required VoidCallback onTap,
    IconData? icon,
    Widget? child,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, color: Colors.white, size: 20)
              : child,
        ),
      ),
    );
  }
}

class KeepAliveWrapper extends StatefulWidget {
  final Widget child;
  const KeepAliveWrapper({super.key, required this.child});

  @override
  State<KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }

  @override
  bool get wantKeepAlive => true;
}
