import 'dart:io' as io;
import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// Pure-Dart avatar crop screen (1:1). Same behavior on Android and iOS;
/// no native UCrop/activity or iOS-specific setup required.
class AvatarCropScreen extends StatefulWidget {
  const AvatarCropScreen({super.key, required this.sourcePath});

  final String sourcePath;

  @override
  State<AvatarCropScreen> createState() => _AvatarCropScreenState();
}

class _AvatarCropScreenState extends State<AvatarCropScreen> {
  late final CropController _controller;
  bool _isCropping = false;

  @override
  void initState() {
    super.initState();
    _controller = CropController(
      aspectRatio: 1,
      defaultCrop: const Rect.fromLTRB(0.1, 0.1, 0.9, 0.9),
    );
  }

  Future<void> _cropAndPop() async {
    if (_isCropping) return;
    setState(() => _isCropping = true);
    try {
      final bitmap = await _controller.croppedBitmap();
      final data = await bitmap.toByteData(format: ui.ImageByteFormat.png);
      if (data == null || !mounted) return;
      final bytes = data.buffer.asUint8List();
      final dir = await getTemporaryDirectory();
      final file = io.File(
        '${dir.path}/cropped_avatar_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      Navigator.of(context).pop(file);
    } catch (e) {
      if (mounted) {
        setState(() => _isCropping = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Crop failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = io.File(widget.sourcePath);
    if (!file.existsSync()) {
      return Scaffold(
        appBar: AppBar(title: const Text('Crop avatar')),
        body: const Center(child: Text('Image not found')),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Crop avatar'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isCropping ? null : _cropAndPop,
            child: _isCropping
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Crop'),
          ),
        ],
      ),
      body: SafeArea(
        child: CropImage(
          controller: _controller,
          image: Image.file(
            file,
            fit: BoxFit.contain,
          ),
          gridColor: Colors.white70,
          gridInnerColor: Colors.white70,
          gridCornerColor: Colors.white,
          scrimColor: Colors.black54,
        ),
      ),
    );
  }
}
