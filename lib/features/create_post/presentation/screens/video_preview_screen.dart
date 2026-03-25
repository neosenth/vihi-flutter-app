import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:video_player/video_player.dart';

/// Full-screen preview of a single video file (e.g. exported post video).
/// Route extra: [path] (String) or [filePath] (String).
class VideoPreviewScreen extends StatefulWidget {
  final String filePath;
  final Widget Function(VideoPlayerController controller)? videoBuilder;
  final VideoPlayerController Function(File file)? controllerFactory;

  const VideoPreviewScreen({
    super.key,
    required this.filePath,
    this.videoBuilder,
    this.controllerFactory,
  });

  static String? pathFromExtra(Object? extra) {
    if (extra is String) return extra;
    if (extra is Map) {
      return extra['path'] as String? ?? extra['filePath'] as String?;
    }
    return null;
  }

  @override
  State<VideoPreviewScreen> createState() => _VideoPreviewScreenState();
}

Future<VideoPlayerController> openCreatePostPreviewController(File file) async {
  final controller = VideoPlayerController.file(
    file,
    videoPlayerOptions: VideoPlayerOptions(
      mixWithOthers: true,
      allowBackgroundPlayback: false,
    ),
  );
  await controller.initialize();
  await controller.setLooping(true);
  await controller.play();
  return controller;
}

class _VideoPreviewScreenState extends State<VideoPreviewScreen> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _openAndPlay();
  }

  Future<void> _openAndPlay() async {
    final path = widget.filePath;
    if (path.isEmpty) {
      if (mounted) setState(() => _error = 'No file path');
      return;
    }
    final file = File(path);
    if (!file.existsSync()) {
      if (mounted) setState(() => _error = 'File not found');
      return;
    }
    try {
      final controller = widget.controllerFactory?.call(file);
      final VideoPlayerController resolvedController;
      if (controller != null) {
        resolvedController = controller;
        await resolvedController.initialize();
        await resolvedController.setLooping(true);
        await resolvedController.play();
      } else {
        resolvedController = await openCreatePostPreviewController(file);
      }
      _controller = resolvedController;
      if (!mounted || _controller != resolvedController) {
        await resolvedController.dispose();
        return;
      }
      if (mounted) setState(() => _initialized = true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      unawaited(controller.pause());
      unawaited(controller.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else if (_initialized)
            Center(
              child: _controller != null && _controller!.value.isInitialized
                  ? AspectRatio(
                      aspectRatio: _controller!.value.aspectRatio > 0
                          ? _controller!.value.aspectRatio
                          : 1,
                      child:
                          widget.videoBuilder?.call(_controller!) ??
                          VideoPlayer(_controller!),
                    )
                  : const SizedBox.shrink(),
            )
          else
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(
                  Iconsax.close_circle,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () => context.pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
