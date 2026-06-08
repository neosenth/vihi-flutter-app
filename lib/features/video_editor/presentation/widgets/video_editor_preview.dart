import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../app.dart';
import '../../domain/color_pipeline.dart';
import '../../domain/overlay_layer.dart';
import '../../domain/video_editor_composition.dart';
import '../utils/video_editor_text_style.dart';
import 'editor_floating_icon_button.dart';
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
  final Map<String, OverlayLayer> liveLayerOverrides;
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
  final void Function(String layerId)? onLayerScaleEnd;
  final VoidCallback? onDeselect;
  final void Function(String layerId)? onLayerDelete;
  final void Function(int pointerId, String layerId)? onLayerPointerDown;
  final void Function(int pointerId)? onLayerPointerUp;

  const VideoEditorPreview({
    super.key,
    required this.controller,
    required this.composition,
    required this.currentPosition,
    this.selectedLayerId,
    this.hiddenLayerId,
    this.liveLayerOverrides = const {},
    this.onLayerTap,
    this.onLayerMove,
    this.onLayerScaleStart,
    this.onLayerScaleUpdate,
    this.onLayerScaleEnd,
    this.onDeselect,
    this.onLayerDelete,
    this.onLayerPointerDown,
    this.onLayerPointerUp,
  });

  @override
  State<VideoEditorPreview> createState() => _VideoEditorPreviewState();
}

class _VideoEditorPreviewState extends State<VideoEditorPreview> {
  static const double _deleteTargetTop = 12.0;
  static const double _deleteTargetHitSize = 72.0;
  static const double _deleteHoverLayerScale = 0.72;
  static const Duration _deleteTargetAnimDuration = Duration(milliseconds: 130);
  static const double _previewCornerRadius = 24.0;

  String? _scaleTargetLayerId;
  int? _firstPointerId;
  Offset? _firstPointerDownLocal;
  bool _isOverDeleteTarget = false;
  final GlobalKey _deleteTargetKey = GlobalKey();
  final Map<String, List<int>> _layerBytesSources = {};
  final Map<String, Uint8List> _layerBytesCache = {};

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
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_previewCornerRadius),
                    clipBehavior: Clip.antiAlias,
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
            ),
            if (widget.selectedLayerId != null && widget.onLayerDelete != null)
              _buildDeleteDropTarget(),
          ],
        );
      },
    );
  }

  Widget _buildVideoPartWithAdj(
    BuildContext context,
    double canvasW,
    double canvasH,
  ) {
    Widget video = _buildVideoPart(canvasW, canvasH);
    final hasColorAdjustments =
        widget.composition.filterId != null &&
            widget.composition.filterId != 'none' ||
        widget.composition.brightness != 0 ||
        (widget.composition.contrast != 0 && widget.composition.contrast != 1);
    if (!hasColorAdjustments) return video;
    final matrix = buildCanonicalColorMatrix(
      filterId: widget.composition.filterId,
      brightness: widget.composition.brightness,
      contrast: widget.composition.contrast,
    );
    return ColorFiltered(colorFilter: ColorFilter.matrix(matrix), child: video);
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

  Widget _buildDeleteDropTarget() {
    final isArmed = _isOverDeleteTarget && _scaleTargetLayerId != null;
    return Positioned(
      top: _deleteTargetTop,
      left: 0,
      right: 0,
      child: Center(
        child: SizedBox(
          key: _deleteTargetKey,
          width: _deleteTargetHitSize,
          height: _deleteTargetHitSize,
          child: Center(
            child: AnimatedScale(
              key: const ValueKey('video_editor_delete_drop_target_scale'),
              scale: isArmed ? 1.16 : 1.0,
              duration: _deleteTargetAnimDuration,
              curve: Curves.easeOutBack,
              child: EditorFloatingIconButton(
                key: const ValueKey('video_editor_delete_drop_target'),
                icon: Icons.delete_outline,
                iconSize: 26,
                backgroundColor: isArmed
                    ? const Color(0xFFE53935)
                    : const Color(0x8A000000),
                foregroundColor: Colors.white,
                tooltip: context.l10n.editorTooltipDelete,
                onPressed: () {
                  widget.onLayerDelete!(widget.selectedLayerId!);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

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
    final visibleLayers = widget.composition.layers
        .where((layer) {
          if (layer.id == widget.hiddenLayerId) return false;
          if (layer.startTime != null || layer.endTime != null) {
            if (layer.startTime != null &&
                widget.currentPosition < layer.startTime!) {
              return false;
            }
            if (layer.endTime != null &&
                widget.currentPosition > layer.endTime!) {
              return false;
            }
          }
          return true;
        })
        .map((layer) => widget.liveLayerOverrides[layer.id] ?? layer)
        .toList();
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
        RenderBox? stackBox() => stackCtx.findRenderObject() as RenderBox?;
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            final box = stackBox();
            if (box == null) return;
            final local = box.globalToLocal(event.position);
            final layerId = _findLayerAtPoint(local, visibleLayers);
            if (layerId != null) {
              widget.onLayerPointerDown?.call(event.pointer, layerId);
            }
            if (_firstPointerId == null) {
              _firstPointerId = event.pointer;
              _firstPointerDownLocal = local;
            }
          },
          onPointerUp: (event) {
            widget.onLayerPointerUp?.call(event.pointer);
            if (_firstPointerId == event.pointer) {
              _firstPointerId = null;
              _firstPointerDownLocal = null;
            }
          },
          onPointerCancel: (event) {
            widget.onLayerPointerUp?.call(event.pointer);
            if (_firstPointerId == event.pointer) {
              _firstPointerId = null;
              _firstPointerDownLocal = null;
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onScaleStart: (details) {
              final box = stackBox();
              if (box == null) return;
              final local = box.globalToLocal(details.focalPoint);
              String? layerId = _findLayerAtPoint(local, visibleLayers);
              if (layerId == null && _firstPointerDownLocal != null) {
                layerId = _findLayerAtPoint(
                  _firstPointerDownLocal!,
                  visibleLayers,
                );
              }
              if (layerId == null) return;
              _scaleTargetLayerId = layerId;
              _firstPointerId = null;
              _firstPointerDownLocal = null;
              _updateDeleteTargetHover(details.focalPoint);
              widget.onLayerScaleStart?.call(layerId, details, stackCtx);
            },
            onScaleUpdate: (details) {
              if (_scaleTargetLayerId == null) return;
              _updateDeleteTargetHover(details.focalPoint);
              widget.onLayerScaleUpdate?.call(
                _scaleTargetLayerId!,
                details,
                stackCtx,
                canvasW,
                canvasH,
              );
            },
            onScaleEnd: (_) {
              final layerId = _scaleTargetLayerId;
              if (layerId == null) return;
              final shouldDelete =
                  _isOverDeleteTarget && widget.onLayerDelete != null;
              _clearScaleTargetState();
              if (shouldDelete) {
                widget.onLayerDelete?.call(layerId);
              } else {
                widget.onLayerScaleEnd?.call(layerId);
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
    final isDeleteHover =
        _isOverDeleteTarget && _scaleTargetLayerId == layer.id;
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
      key: ValueKey('video_editor_preview_layer_${layer.id}'),
      left: r.left,
      top: r.top,
      width: r.width,
      height: r.height,
      child: AnimatedScale(
        key: ValueKey('video_editor_preview_layer_scale_${layer.id}'),
        scale: isDeleteHover ? _deleteHoverLayerScale : 1.0,
        duration: _deleteTargetAnimDuration,
        curve: Curves.easeOutBack,
        child: content,
      ),
    );
  }

  bool _globalPointHitsDeleteTarget(Offset globalPoint) {
    final context = _deleteTargetKey.currentContext;
    if (context == null) return false;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return false;
    final local = box.globalToLocal(globalPoint);
    return (Offset.zero & box.size).contains(local);
  }

  void _updateDeleteTargetHover(Offset globalPoint) {
    final next =
        widget.onLayerDelete != null &&
        _globalPointHitsDeleteTarget(globalPoint);
    if (next == _isOverDeleteTarget) return;
    setState(() => _isOverDeleteTarget = next);
  }

  void _clearScaleTargetState() {
    if (mounted && (_isOverDeleteTarget || _scaleTargetLayerId != null)) {
      setState(() {
        _scaleTargetLayerId = null;
        _isOverDeleteTarget = false;
      });
      return;
    }
    _scaleTargetLayerId = null;
    _isOverDeleteTarget = false;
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

  Uint8List _stableBytesForLayer(String layerId, List<int> bytes) {
    if (bytes is Uint8List) return bytes;
    final cached = _layerBytesCache[layerId];
    if (cached != null && identical(_layerBytesSources[layerId], bytes)) {
      return cached;
    }
    final typed = Uint8List.fromList(bytes);
    _layerBytesSources[layerId] = bytes;
    _layerBytesCache[layerId] = typed;
    return typed;
  }

  Widget _layerContent(OverlayLayer layer) {
    if (layer is TextLayer) {
      final style = getOverlayTextStyle(
        layer.fontFamily,
        layer.fontSize,
        Color(layer.color),
        fontWeight: _fontWeightFromLayer(layer),
        fontStyle: layer.italic ? FontStyle.italic : FontStyle.normal,
        decoration: _decorationFromLayer(layer),
        stylePresetId: layer.stylePresetId,
      );

      const padding = EdgeInsets.symmetric(horizontal: 8, vertical: 1);

      Widget textWidget = FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: layer.backgroundColor != 0
                ? Color(layer.backgroundColor)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: layer.backgroundColor != 0
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
              : padding,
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
      if (layer.imagePath != null) {
        final f = File(layer.imagePath!);
        if (f.existsSync()) {
          return Image.file(
            f,
            fit: BoxFit.fill,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          );
        }
      }
      if (layer.imageBytes != null && layer.imageBytes!.isNotEmpty) {
        return Image.memory(
          _stableBytesForLayer(layer.id, layer.imageBytes!),
          fit: BoxFit.fill,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        );
      }
      return const SizedBox.shrink();
    }
    if (layer is DrawingLayer) {
      if (layer.imagePath != null) {
        final f = File(layer.imagePath!);
        if (f.existsSync()) {
          return Image.file(
            f,
            fit: BoxFit.fill,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          );
        }
      }
      if (layer.imageBytes != null && layer.imageBytes!.isNotEmpty) {
        return Image.memory(
          _stableBytesForLayer(layer.id, layer.imageBytes!),
          fit: BoxFit.fill,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        );
      }
      return const SizedBox.shrink();
    }
    return const SizedBox.shrink();
  }
}
