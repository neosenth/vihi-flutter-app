import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/util/path_sandbox.dart';
import '../../domain/overlay_layer.dart';
import '../../domain/video_editor_composition.dart';
import '../utils/video_editor_text_style.dart';

/// Logical preview size used when placing layers; export scales to [exportWidth]x[exportHeight].
const double logicalPreviewWidth = 360;
const double logicalPreviewHeight = 640;
const int exportWidth = 1080;
const int exportHeight = 1920;

/// Returns true if [layer] is visible at [atTime] (same logic as preview: startTime/endTime).
bool overlayLayerVisibleAt(OverlayLayer layer, Duration atTime) {
  if (layer.startTime != null && atTime < layer.startTime!) return false;
  if (layer.endTime != null && atTime > layer.endTime!) return false;
  return true;
}

Future<RenderRepaintBoundary?> _waitForBoundary(GlobalKey key) {
  final completer = Completer<RenderRepaintBoundary?>();
  void check() {
    if (completer.isCompleted) return;
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    completer.complete(boundary);
  }

  WidgetsBinding.instance.addPostFrameCallback((_) => check());
  return completer.future;
}

/// Rasterizes the overlay layers visible at [atTime] at 1080x1920 to a PNG file.
/// Returns the temp file path or null. Use for pre-export thumbnails that match final video frames.
/// [sandboxRoots] when non-null restricts layer image paths to these directories.
Future<String?> rasterizeOverlayToPngAtTime(
  BuildContext context,
  VideoEditorComposition composition,
  Duration atTime, {
  List<String>? sandboxRoots,
}) async {
  final visibleLayers = composition.layers
      .where((layer) => overlayLayerVisibleAt(layer, atTime))
      .toList();
  if (visibleLayers.isEmpty) return null;
  final compAtTime = composition.copyWith(layers: visibleLayers);
  return rasterizeOverlayToPng(context, compAtTime, sandboxRoots: sandboxRoots);
}

/// Rasterizes the overlay layers at 1080x1920 to a PNG file. Returns the temp file path or null.
/// Call from a context that has an Overlay (e.g. Navigator overlay).
/// [sandboxRoots] when non-null restricts StickerLayer/DrawingLayer image paths to these dirs.
///
/// Time-aware overlay (Phase D): For export we use [rasterizeOverlayToPngAtTime] at the current
/// playback position (clamped to trim range), so one PNG represents the visible overlay at that
/// time for the whole exported video. Per-segment or per-frame overlays would require native
/// contract changes and are not implemented in v1.
Future<String?> rasterizeOverlayToPng(
  BuildContext context,
  VideoEditorComposition composition, {
  List<String>? sandboxRoots,
}) async {
  if (composition.layers.isEmpty) return null;

  final key = GlobalKey();
  final overlay = Overlay.of(context);
  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (ctx) => Positioned(
      left: -exportWidth - 100,
      top: 0,
      child: SizedBox(
        width: exportWidth.toDouble(),
        height: exportHeight.toDouble(),
        child: RepaintBoundary(
          key: key,
          child: _OverlayExportContent(
            composition: composition,
            sandboxRoots: sandboxRoots,
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);

  try {
    final boundary = await _waitForBoundary(key);
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 1);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/video_editor_overlay_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File(path);
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return path;
  } finally {
    entry.remove();
  }
}

class _OverlayExportContent extends StatelessWidget {
  final VideoEditorComposition composition;
  final List<String>? sandboxRoots;

  const _OverlayExportContent({required this.composition, this.sandboxRoots});

  static const double _scaleX = exportWidth / logicalPreviewWidth;
  static const double _scaleY = exportHeight / logicalPreviewHeight;

  static const double _maxPositionExtent = 2.0 * exportWidth;
  static const double _maxSize = 2.0 * exportWidth;
  static const double _minSize = 1.0;
  static const double _maxFontSize = 500.0;
  static const double _minFontSize = 1.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Stack(
        clipBehavior: Clip.none,
        children: composition.layers
            .map((layer) => _buildLayer(layer))
            .toList(),
      ),
    );
  }

  /// Ensures rect has finite values and positive size so export painting never gets non-finite Matrix4.
  static Rect _sanitizeRect(Rect r) {
    final left = r.left.isFinite ? r.left : 0.0;
    final top = r.top.isFinite ? r.top : 0.0;
    double w = r.width.isFinite && r.width > 0 ? r.width : 1.0;
    double h = r.height.isFinite && r.height > 0 ? r.height : 1.0;
    return Rect.fromLTWH(left, top, w, h);
  }

  static double _finite(double value, double fallback) =>
      value.isFinite ? value : fallback;

  Widget _buildLayer(OverlayLayer layer) {
    final r = _sanitizeRect(layer.rect);
    double left = _finite(r.left * _scaleX, 0);
    double top = _finite(r.top * _scaleY, 0);
    double width = _finite(r.width * _scaleX, _minSize);
    double height = _finite(r.height * _scaleY, _minSize);
    left = left.clamp(-_maxPositionExtent, _maxPositionExtent);
    top = top.clamp(-_maxPositionExtent, _maxPositionExtent);
    width = width.clamp(_minSize, _maxSize);
    height = height.clamp(_minSize, _maxSize);
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: _layerContent(layer),
    );
  }

  static TextDecoration? _decorationFromLayer(TextLayer layer) {
    final d = layer.textDecoration;
    if (d == null) return null;
    switch (d) {
      case 1:
        return TextDecoration.underline;
      case 2:
        return TextDecoration.overline;
      case 3:
        return TextDecoration.lineThrough;
      default:
        return null;
    }
  }

  static FontWeight? _fontWeightFromLayer(TextLayer layer) {
    final w = layer.fontWeight;
    if (w == null) return null;
    final clamped = w.clamp(100, 900).round();
    final hundred = (clamped / 100).round().clamp(1, 9);
    return FontWeight.values[hundred - 1];
  }

  Widget _layerContent(OverlayLayer layer) {
    if (layer is TextLayer) {
      double fontSize = layer.fontSize.isFinite && layer.fontSize > 0
          ? layer.fontSize * _scaleX
          : 24.0 * _scaleX;
      fontSize = fontSize.clamp(_minFontSize, _maxFontSize);
      fontSize = _finite(fontSize, 24.0 * _scaleX);
      final style = getOverlayTextStyle(
        layer.fontFamily,
        fontSize,
        Color(layer.color),
        fontWeight: _fontWeightFromLayer(layer),
        fontStyle: layer.italic ? FontStyle.italic : FontStyle.normal,
        decoration: _decorationFromLayer(layer),
        stylePresetId: layer.stylePresetId,
      );
      Widget textWidget = FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.center,
        child: Container(
          color: layer.backgroundColor != 0
              ? Color(layer.backgroundColor)
              : null,
          padding: layer.backgroundColor != 0
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
              : null,
          child: Text(layer.text, style: style, textAlign: TextAlign.center),
        ),
      );
      if (layer.rotationRadians != 0) {
        textWidget = Transform.rotate(
          angle: layer.rotationRadians,
          child: textWidget,
        );
      }
      return textWidget;
    }
    if (layer is StickerLayer) {
      if (layer.imagePath != null &&
          (sandboxRoots == null ||
              pathIfUnderAnyRoot(layer.imagePath!, sandboxRoots!) != null)) {
        final f = File(layer.imagePath!);
        if (f.existsSync()) {
          return Image.file(f, fit: BoxFit.fill);
        }
      }
      if (layer.imageBytes != null && layer.imageBytes!.isNotEmpty) {
        return Image.memory(
          Uint8List.fromList(layer.imageBytes!),
          fit: BoxFit.fill,
        );
      }
      return const SizedBox.shrink();
    }
    if (layer is DrawingLayer) {
      if (layer.imagePath != null &&
          (sandboxRoots == null ||
              pathIfUnderAnyRoot(layer.imagePath!, sandboxRoots!) != null)) {
        final f = File(layer.imagePath!);
        if (f.existsSync()) {
          return Image.file(f, fit: BoxFit.fill);
        }
      }
      if (layer.imageBytes != null && layer.imageBytes!.isNotEmpty) {
        return Image.memory(
          Uint8List.fromList(layer.imageBytes!),
          fit: BoxFit.fill,
        );
      }
      return const SizedBox.shrink();
    }
    return const SizedBox.shrink();
  }
}
