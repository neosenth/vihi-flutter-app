import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// Full-screen preview of a single video file (e.g. exported post video).
/// Route extra: [path] (String) or [filePath] (String).
class VideoPreviewScreen extends StatefulWidget {
  final String filePath;

  const VideoPreviewScreen({super.key, required this.filePath});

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

class _VideoPreviewScreenState extends State<VideoPreviewScreen> {
  late final Player _player;
  late final VideoController _videoController;
  bool _initialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _videoController = VideoController(
      _player,
      configuration: const VideoControllerConfiguration(
        enableHardwareAcceleration: false,
      ),
    );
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
      await _player.open(Media(path));
      await _player.play();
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
    _player.dispose();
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
              child: Video(
                controller: _videoController,
                fit: BoxFit.contain,
                fill: Colors.black,
              ),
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
