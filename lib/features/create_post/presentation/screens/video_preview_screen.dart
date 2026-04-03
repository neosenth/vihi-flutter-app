import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../../core/services/shutdown_aware_video_controller.dart';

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
  final controller = createShutdownAwareFileVideoController(
    file,
    videoPlayerOptions: VideoPlayerOptions(
      mixWithOthers: true,
      allowBackgroundPlayback: false,
    ),
  );
  final configured = await configureShutdownAwareVideoController(
    controller,
    looping: true,
    autoplay: true,
  );
  if (!configured) {
    await disposeShutdownAwareVideoController(controller, pauseFirst: false);
    throw StateError('Video preview cancelled during app shutdown');
  }
  return controller;
}

class _VideoPreviewScreenState extends State<VideoPreviewScreen> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  String? _error;
  final Object _shutdownHookToken = Object();

  @override
  void initState() {
    super.initState();
    AppShutdownCoordinator.instance.registerShutdownHook(
      _shutdownHookToken,
      _shutdownPreviewController,
    );
    _openAndPlay();
  }

  Future<void> _shutdownPreviewController() async {
    final controller = _controller;
    _controller = null;
    _initialized = false;
    if (mounted) {
      setState(() {});
    }
    await disposeShutdownAwareVideoController(controller);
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
        final configured = await configureShutdownAwareVideoController(
          resolvedController,
          looping: true,
          autoplay: true,
        );
        if (!configured) {
          await disposeShutdownAwareVideoController(
            resolvedController,
            pauseFirst: false,
          );
          return;
        }
      } else {
        resolvedController = await openCreatePostPreviewController(file);
      }
      _controller = resolvedController;
      if (!mounted || _controller != resolvedController) {
        await disposeShutdownAwareVideoController(
          resolvedController,
          pauseFirst: false,
        );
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
    AppShutdownCoordinator.instance.unregisterShutdownHook(_shutdownHookToken);
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      disposeShutdownAwareVideoControllerSoon(
        controller,
        pauseFirst: !isAppShuttingDown,
      );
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
              child:
                  _controller != null &&
                      _controller!.value.isInitialized &&
                      !isAppShuttingDown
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
