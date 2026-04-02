import 'dart:ui';

/// Base for overlay layers (text, sticker, drawing) in the video editor.
abstract class OverlayLayer {
  const OverlayLayer();

  String get id;
  Offset get position;
  Rect get rect;
  Duration? get startTime;
  Duration? get endTime;

  /// Short label to display in the timeline track row.
  String get timelineLabel;

  /// Color used for the timeline track row background.
  int get timelineColor;

  OverlayLayer copyWithPositionSize(Offset position, Size size);
}

/// Text overlay: content, style, position.
/// [rotationRadians] is applied around the layer center.
/// [textDecoration] 0=none, 1=underline, 2=overline, 3=lineThrough (null = none).
/// [fontWeight] 100–900 (null = normal/400).
class TextLayer extends OverlayLayer {
  @override
  final String id;
  @override
  final Offset position;
  @override
  final Rect rect;
  final String text;
  final double fontSize;
  final int color;
  final String? fontFamily;
  final int backgroundColor;

  /// Rotation in radians around the layer center (0 = no rotation).
  final double rotationRadians;

  /// 0=none, 1=underline, 2=overline, 3=lineThrough. Null treated as none.
  final int? textDecoration;

  /// Font weight 100–900. Null = normal (400).
  final int? fontWeight;

  /// Whether the text is italicized.
  final bool italic;

  /// Optional style preset id (e.g. 'none', 'hardShadow', 'neon', 'shimmer').
  final String? stylePresetId;

  @override
  final Duration? startTime;
  @override
  final Duration? endTime;

  @override
  String get timelineLabel => text;

  @override
  int get timelineColor => 0xFF9C27B0; // Purple

  const TextLayer({
    required this.id,
    required this.position,
    required this.rect,
    required this.text,
    this.fontSize = 24.0,
    this.color = 0xFFFFFFFF,
    this.fontFamily,
    this.rotationRadians = 0.0,
    this.textDecoration,
    this.fontWeight,
    this.italic = false,
    this.stylePresetId,
    this.backgroundColor = 0,
    this.startTime,
    this.endTime,
  });

  @override
  TextLayer copyWithPositionSize(Offset position, Size size) {
    return TextLayer(
      id: id,
      position: position,
      rect: Rect.fromLTWH(position.dx, position.dy, size.width, size.height),
      text: text,
      fontSize: fontSize,
      color: color,
      fontFamily: fontFamily,
      rotationRadians: rotationRadians,
      textDecoration: textDecoration,
      fontWeight: fontWeight,
      italic: italic,
      stylePresetId: stylePresetId,
      backgroundColor: backgroundColor,
      startTime: startTime,
      endTime: endTime,
    );
  }

  /// Copy with optional position, size, fontSize, rotation, and style.
  TextLayer copyWith({
    Offset? position,
    Rect? rect,
    double? fontSize,
    double? rotationRadians,
    int? textDecoration,
    int? fontWeight,
    bool? italic,
    String? stylePresetId,
    int? backgroundColor,
    Duration? startTime,
    Duration? endTime,
  }) {
    return TextLayer(
      id: id,
      position: position ?? this.position,
      rect: rect ?? this.rect,
      text: text,
      fontSize: fontSize ?? this.fontSize,
      color: color,
      fontFamily: fontFamily,
      rotationRadians: rotationRadians ?? this.rotationRadians,
      textDecoration: textDecoration ?? this.textDecoration,
      fontWeight: fontWeight ?? this.fontWeight,
      italic: italic ?? this.italic,
      stylePresetId: stylePresetId ?? this.stylePresetId,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

/// Sticker overlay: image path or bytes, position, size.
class StickerLayer extends OverlayLayer {
  @override
  final String id;
  @override
  final Offset position;
  @override
  final Rect rect;
  final String? imagePath;
  final List<int>? imageBytes;
  @override
  final Duration? startTime;
  @override
  final Duration? endTime;

  @override
  String get timelineLabel => 'Sticker';

  @override
  int get timelineColor => 0xFF009688; // Teal

  const StickerLayer({
    required this.id,
    required this.position,
    required this.rect,
    this.imagePath,
    this.imageBytes,
    this.startTime,
    this.endTime,
  });

  @override
  StickerLayer copyWithPositionSize(Offset position, Size size) {
    return StickerLayer(
      id: id,
      position: position,
      rect: Rect.fromLTWH(position.dx, position.dy, size.width, size.height),
      imagePath: imagePath,
      imageBytes: imageBytes,
      startTime: startTime,
      endTime: endTime,
    );
  }
}

/// Freehand drawing overlay: rasterized image path (or bytes). v1: one image for full duration.
class DrawingLayer extends OverlayLayer {
  @override
  final String id;
  @override
  final Offset position;
  @override
  final Rect rect;
  final String? imagePath;
  final List<int>? imageBytes;
  @override
  final Duration? startTime;
  @override
  final Duration? endTime;

  @override
  String get timelineLabel => 'Drawing';

  @override
  int get timelineColor => 0xFFFF9800; // Orange

  const DrawingLayer({
    required this.id,
    required this.position,
    required this.rect,
    this.imagePath,
    this.imageBytes,
    this.startTime,
    this.endTime,
  });

  @override
  DrawingLayer copyWithPositionSize(Offset position, Size size) {
    return DrawingLayer(
      id: id,
      position: position,
      rect: Rect.fromLTWH(position.dx, position.dy, size.width, size.height),
      imagePath: imagePath,
      imageBytes: imageBytes,
      startTime: startTime,
      endTime: endTime,
    );
  }
}
