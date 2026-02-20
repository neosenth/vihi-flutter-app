import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../domain/overlay_layer.dart';
import '../../domain/video_editor_composition.dart';
import '../utils/video_editor_text_style.dart';
import 'overlay_rasterizer.dart';

/// 9:16 preview: video (FittedBox contain) + overlay stack. Driven by [composition] and [currentPosition].
/// When [selectedLayerId], [onLayerTap], [onLayerMove], etc. are set, layers can be selected, moved, and resized.
/// Scale/pan is at stack level: one finger on element + second finger anywhere in frame scales that element.
class VideoEditorPreview extends StatefulWidget {
  final VideoPlayerController? controller;
  final VideoEditorComposition composition;
  final Duration currentPosition;
  final String? selectedLayerId;
  final String? hiddenLayerId;
  final void Function(String layerId)? onLayerTap;
  final void Function(String layerId, Rect newRect)? onLayerMove;
  final void Function(
    String layerId,
    ScaleStartDetails details,
    BuildContext context,
  )?
  onLayerScaleStart;
  final void Function(
    String layerId,
    ScaleUpdateDetails details,
    BuildContext context,
    double canvasW,
    double canvasH,
  )?
  onLayerScaleUpdate;
  final VoidCallback? onDeselect;
  final void Function(String layerId)? onLayerDelete;

  const VideoEditorPreview({
    super.key,
    required this.controller,
    required this.composition,
    required this.currentPosition,
    this.selectedLayerId,
    this.hiddenLayerId,
    this.onLayerTap,
    this.onLayerMove,
    this.onLayerScaleStart,
    this.onLayerScaleUpdate,
    this.onDeselect,
    this.onLayerDelete,
  });

  @override
  State<VideoEditorPreview> createState() => _VideoEditorPreviewState();
}

class _VideoEditorPreviewState extends State<VideoEditorPreview> {
  String? _scaleTargetLayerId;
  int? _firstPointerId;
  Offset? _firstPointerLocal;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double maxW = constraints.maxWidth;
        double maxH = constraints.maxHeight;
        if (!maxW.isFinite || maxW <= 0 || !maxH.isFinite || maxH <= 0) {
          final media = MediaQuery.sizeOf(context);
          if (!maxW.isFinite || maxW <= 0) maxW = media.width;
          if (!maxH.isFinite || maxH <= 0) maxH = media.height;
        }
        if (maxW <= 0) maxW = 360;
        if (maxH <= 0) maxH = 640;
        // Use fixed logical size (360×640) so overlay rects match export rasterizer.
        const double canvasW = logicalPreviewWidth;
        const double canvasH = logicalPreviewHeight;
        return Stack(
          children: [
            SizedBox(
              width: maxW,
              height: maxH,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: canvasW,
                    height: canvasH,
                    child: Container(
                      color: Colors.black,
                      child: Stack(
                        fit: StackFit.expand,
                        clipBehavior: Clip.hardEdge,
                        children: [
                          _buildVideoPartWithAdj(context, canvasW, canvasH),
                          _buildOverlayStack(context, canvasW, canvasH),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.selectedLayerId != null && widget.onLayerDelete != null)
              Positioned(
                right: 12,
                top: 12,
                child: Material(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(24),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.white),
                    onPressed: () {
                      widget.onLayerDelete!(widget.selectedLayerId!);
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Color matrix for a filter id (4x5 column-major). Identity if unknown.
  static List<double>? _filterMatrix(String? filterId) {
    if (filterId == null || filterId == 'none') return null;
    switch (filterId) {
      case 'vintage':
        return [
          0.9,
          0.05,
          0.05,
          0,
          20,
          0.05,
          0.9,
          0.05,
          0,
          20,
          0.05,
          0.05,
          0.9,
          0,
          20,
          0,
          0,
          0,
          1,
          0,
        ];
      case 'bw':
        return [
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      case 'vivid':
        return [
          1.2,
          0,
          0,
          0,
          0,
          0,
          1.2,
          0,
          0,
          0,
          0,
          0,
          1.2,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      case 'warm':
        return [
          1.1,
          0.05,
          0,
          0,
          0,
          0.05,
          1.0,
          0,
          0,
          0,
          0,
          0,
          0.9,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      case 'cool':
        return [
          0.9,
          0,
          0.05,
          0,
          0,
          0,
          1.0,
          0.05,
          0,
          0,
          0.05,
          0.05,
          1.1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      default:
        return null;
    }
  }

  /// Builds a 4x5 color matrix for brightness (-1..1) and contrast (0.5..2, 1 = identity).
  static List<double> _brightnessContrastMatrix(
    double brightness,
    double contrast,
  ) {
    final c = contrast <= 0 ? 1.0 : contrast;
    final b = brightness.clamp(-1.0, 1.0);
    final offset = 128 * (1 - c) + b * 128;
    return [
      c,
      0,
      0,
      0,
      offset,
      0,
      c,
      0,
      0,
      offset,
      0,
      0,
      c,
      0,
      offset,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  Widget _buildVideoPartWithAdj(
    BuildContext context,
    double canvasW,
    double canvasH,
  ) {
    Widget video = _buildVideoPart(canvasW, canvasH);
    final filterMatrix = _filterMatrix(widget.composition.filterId);
    if (filterMatrix != null) {
      video = ColorFiltered(
        colorFilter: ColorFilter.matrix(filterMatrix),
        child: video,
      );
    }
    final brightness = widget.composition.brightness;
    final contrast = widget.composition.contrast;
    final hasAdj = brightness != 0 || (contrast != 0 && contrast != 1);
    if (!hasAdj) return video;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(
        _brightnessContrastMatrix(brightness, contrast),
      ),
      child: video,
    );
  }

  Widget _buildVideoPart(double canvasW, double canvasH) {
    if (widget.controller == null || !widget.controller!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white54),
      );
    }
    final size = widget.controller!.value.size;
    final ar = widget.controller!.value.aspectRatio;
    final w = size.width > 0 && size.height > 0
        ? size.width
        : (ar > 0 ? 1000.0 : 1.0);
    final h = size.width > 0 && size.height > 0
        ? size.height
        : (ar > 0 ? 1000.0 / ar : 1.0);
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: w,
        height: h,
        child: VideoPlayer(widget.controller!),
      ),
    );
  }

  bool get _interactionEnabled =>
      widget.onLayerTap != null ||
      widget.onLayerMove != null ||
      widget.onLayerScaleStart != null ||
      widget.onLayerScaleUpdate != null ||
      widget.onDeselect != null ||
      widget.onLayerDelete != null;

  bool get _scaleGestureEnabled =>
      widget.onLayerScaleStart != null && widget.onLayerScaleUpdate != null;

  /// Topmost layer whose rect contains [localPoint] in canvas coordinates, or null.
  static String? _findLayerAtPoint(
    Offset localPoint,
    List<OverlayLayer> layers,
  ) {
    for (var i = layers.length - 1; i >= 0; i--) {
      if (layers[i].rect.contains(localPoint)) return layers[i].id;
    }
    return null;
  }

  Widget _buildOverlayStack(
    BuildContext context,
    double canvasW,
    double canvasH,
  ) {
    final visibleLayers = widget.composition.layers.where((layer) {
      if (layer.id == widget.hiddenLayerId) return false;
      if (layer.startTime != null || layer.endTime != null) {
        if (layer.startTime != null &&
            widget.currentPosition < layer.startTime!) {
          return false;
        }
        if (layer.endTime != null && widget.currentPosition > layer.endTime!) {
          return false;
        }
      }
      return true;
    }).toList();
    if (visibleLayers.isEmpty) return const SizedBox.shrink();
    return Builder(
      builder: (stackCtx) {
        final stackChildren = <Widget>[
          if (_interactionEnabled && widget.onDeselect != null)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: widget.onDeselect,
              ),
            ),
          ...visibleLayers.map(
            (layer) => _buildLayer(layer, canvasW, canvasH, stackCtx),
          ),
        ];
        if (!_scaleGestureEnabled) {
          return Stack(clipBehavior: Clip.hardEdge, children: stackChildren);
        }
        final box = stackCtx.findRenderObject() as RenderBox?;
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            if (box == null) return;
            if (_firstPointerId == null) {
              setState(() {
                _firstPointerId = event.pointer;
                _firstPointerLocal = box.globalToLocal(event.position);
              });
            }
          },
          onPointerMove: (event) {
            if (box == null || _firstPointerId != event.pointer) return;
            setState(() {
              _firstPointerLocal = box.globalToLocal(event.position);
            });
          },
          onPointerUp: (event) {
            if (_firstPointerId == event.pointer) {
              setState(() {
                _firstPointerId = null;
                _firstPointerLocal = null;
              });
            }
          },
          onPointerCancel: (event) {
            if (_firstPointerId == event.pointer) {
              setState(() {
                _firstPointerId = null;
                _firstPointerLocal = null;
              });
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onScaleStart: (details) {
              if (box == null) return;
              final local = box.globalToLocal(details.focalPoint);
              String? layerId = _findLayerAtPoint(local, visibleLayers);
              if (layerId == null && _firstPointerLocal != null) {
                layerId = _findLayerAtPoint(_firstPointerLocal!, visibleLayers);
              }
              if (layerId == null &&
                  widget.selectedLayerId != null &&
                  visibleLayers.any((l) => l.id == widget.selectedLayerId)) {
                layerId = widget.selectedLayerId;
              }
              if (layerId == null) return;
              setState(() {
                _scaleTargetLayerId = layerId;
                _firstPointerId = null;
                _firstPointerLocal = null;
              });
              widget.onLayerScaleStart?.call(layerId, details, stackCtx);
            },
            onScaleUpdate: (details) {
              if (_scaleTargetLayerId == null) return;
              widget.onLayerScaleUpdate?.call(
                _scaleTargetLayerId!,
                details,
                stackCtx,
                canvasW,
                canvasH,
              );
            },
            onScaleEnd: (_) {
              if (_scaleTargetLayerId != null) {
                setState(() => _scaleTargetLayerId = null);
              }
            },
            child: Stack(clipBehavior: Clip.hardEdge, children: stackChildren),
          ),
        );
      },
    );
  }

  Widget _buildLayer(
    OverlayLayer layer,
    double canvasW,
    double canvasH,
    BuildContext? stackContext,
  ) {
    final r = layer.rect;
    final isSelected =
        _interactionEnabled && widget.selectedLayerId == layer.id;
    Widget content = _layerContent(layer);
    if (_interactionEnabled) {
      content = SizedBox(
        width: r.width,
        height: r.height,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (widget.onLayerTap != null) widget.onLayerTap!(layer.id);
          },
          child: content,
        ),
      );
    }

    // Wrap with selection indicator + resize handles when selected
    if (isSelected) {
      const handleSize = 10.0;
      const halfHandle = handleSize / 2;
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          // Selection border
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.lightBlueAccent, width: 1.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          // Layer content
          content,
          // Corner handles (visual only, pinch-to-resize handles actual resize)
          ..._buildResizeHandles(r.width, r.height, handleSize, halfHandle),
        ],
      );
    }

    return Positioned(
      left: r.left,
      top: r.top,
      width: r.width,
      height: r.height,
      child: content,
    );
  }

  List<Widget> _buildResizeHandles(
    double w,
    double h,
    double handleSize,
    double halfHandle,
  ) {
    Widget handle(double left, double top) {
      return Positioned(
        left: left,
        top: top,
        child: IgnorePointer(
          child: Container(
            width: handleSize,
            height: handleSize,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.lightBlueAccent, width: 1.5),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 2),
              ],
            ),
          ),
        ),
      );
    }

    return [
      handle(-halfHandle, -halfHandle), // top-left
      handle(w - halfHandle, -halfHandle), // top-right
      handle(-halfHandle, h - halfHandle), // bottom-left
      handle(w - halfHandle, h - halfHandle), // bottom-right
    ];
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
      final style = getOverlayTextStyle(
        layer.fontFamily,
        layer.fontSize,
        Color(layer.color),
        fontWeight: _fontWeightFromLayer(layer),
        decoration: _decorationFromLayer(layer),
        stylePresetId: layer.stylePresetId,
      );

      Widget textWidget = FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.center,
        child: Text(layer.text, style: style, textAlign: TextAlign.center),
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
      if (layer.imagePath != null) {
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
      if (layer.imagePath != null) {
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
