import 'dart:io' as io;
import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_typography.dart';

/// Standard avatar size used by many social apps (e.g. Discord, Slack).
/// Keeps uploads consistent and file size reasonable.
const int kAvatarResolution = 512;

/// Pure-Dart avatar crop screen (1:1). Same behavior on Android and iOS;
/// no native UCrop/activity or iOS-specific setup required.
/// Output is always [kAvatarResolution]×[kAvatarResolution] JPEG.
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
      final decoded = img.decodeImage(bytes);
      if (decoded == null || !mounted) return;
      final resized = img.copyResize(
        decoded,
        width: kAvatarResolution,
        height: kAvatarResolution,
        interpolation: img.Interpolation.linear,
      );
      final jpegBytes = img.encodeJpg(resized, quality: 90);
      if (!mounted) return;
      final dir = await getTemporaryDirectory();
      final file = io.File(
        '${dir.path}/cropped_avatar_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await file.writeAsBytes(jpegBytes, flush: true);
      if (!mounted) return;
      Navigator.of(context).pop(file);
    } catch (e) {
      if (mounted) {
        setState(() => _isCropping = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.cropFailedWithError(e.toString())),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = io.File(widget.sourcePath);
    if (!file.existsSync()) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.cropAvatarTitle)),
        body: Center(child: Text(context.l10n.imageNotFound)),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          context.l10n.cropAvatarTitle,
          style: context.appTypography.topBarTitle.copyWith(
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Iconsax.close_circle_copy),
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
                : Text(context.l10n.cropAvatarAction),
          ),
        ],
      ),
      body: SafeArea(
        child: CropImage(
          controller: _controller,
          image: Image.file(file, fit: BoxFit.contain),
          gridColor: Colors.white70,
          gridInnerColor: Colors.white70,
          gridCornerColor: Colors.white,
          scrimColor: Colors.black54,
        ),
      ),
    );
  }
}
