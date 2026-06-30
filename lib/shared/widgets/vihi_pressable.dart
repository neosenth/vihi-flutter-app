import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/vihi_colors.dart';

enum VihiPressableTone { surface, inverse, custom }

class VihiPressable extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final ShapeBorder? customBorder;
  final Decoration? decoration;
  final Color? color;
  final VihiPressableTone tone;
  final Color? overlayBaseColor;
  final bool enableFeedback;
  final String? semanticLabel;
  final Clip clipBehavior;
  final Clip contentClipBehavior;
  final bool overlayAboveChild;

  const VihiPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.borderRadius,
    this.customBorder,
    this.decoration,
    this.color,
    this.tone = VihiPressableTone.surface,
    this.overlayBaseColor,
    this.enableFeedback = true,
    this.semanticLabel,
    this.clipBehavior = Clip.antiAlias,
    this.contentClipBehavior = Clip.none,
    this.overlayAboveChild = false,
  });

  bool get _isInteractive => onTap != null || onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final shape = _resolveShapeBorder(
      customBorder: customBorder,
      borderRadius: borderRadius,
    );
    final content = _buildContent(shape);
    final inkWell = InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      customBorder: customBorder,
      borderRadius: customBorder == null ? borderRadius : null,
      overlayColor: AppTheme.overlayColorFor(_baseOverlayColor(context)),
      enableFeedback: enableFeedback,
      excludeFromSemantics: semanticLabel != null,
      child: overlayAboveChild ? const SizedBox.expand() : content,
    );
    final pressable = Material(
      type: MaterialType.transparency,
      shape: shape,
      clipBehavior: Clip.none,
      child: Ink(
        decoration: decoration ?? _buildDecoration(),
        child: overlayAboveChild
            ? Stack(
                fit: StackFit.passthrough,
                clipBehavior: Clip.none,
                children: [
                  content,
                  Positioned.fill(
                    child: Material(
                      type: MaterialType.transparency,
                      shape: shape,
                      clipBehavior: clipBehavior,
                      child: inkWell,
                    ),
                  ),
                ],
              )
            : inkWell,
      ),
    );

    if (semanticLabel == null) {
      return pressable;
    }

    return Semantics(
      button: true,
      enabled: _isInteractive,
      label: semanticLabel,
      child: pressable,
    );
  }

  Decoration? _buildDecoration() {
    if (color == null) return null;

    if (customBorder != null) {
      return ShapeDecoration(color: color, shape: customBorder!);
    }

    return BoxDecoration(color: color, borderRadius: borderRadius);
  }

  Widget _buildContent(ShapeBorder shape) {
    final content = padding == null
        ? child
        : Padding(padding: padding!, child: child);
    if (contentClipBehavior == Clip.none) {
      return content;
    }

    return ClipPath(
      clipBehavior: contentClipBehavior,
      clipper: ShapeBorderClipper(shape: shape),
      child: content,
    );
  }

  Color _baseOverlayColor(BuildContext context) {
    final colors = context.colors;
    return switch (tone) {
      VihiPressableTone.inverse => Colors.white,
      VihiPressableTone.custom => overlayBaseColor ?? colors.primary,
      VihiPressableTone.surface => colors.primary,
    };
  }

  static ShapeBorder _resolveShapeBorder({
    ShapeBorder? customBorder,
    BorderRadius? borderRadius,
  }) {
    if (customBorder != null) return customBorder;
    return RoundedRectangleBorder(
      borderRadius: borderRadius ?? BorderRadius.zero,
    );
  }
}

class VihiIconPressable extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double? size;
  final double? width;
  final double? height;
  final bool expandChild;
  final BorderRadius? borderRadius;
  final ShapeBorder? customBorder;
  final Decoration? decoration;
  final Color? color;
  final VihiPressableTone tone;
  final Color? overlayBaseColor;
  final bool enableFeedback;
  final String? semanticLabel;
  final Clip clipBehavior;
  final Clip contentClipBehavior;
  final bool overlayAboveChild;

  const VihiIconPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.size,
    this.width,
    this.height,
    this.expandChild = false,
    this.borderRadius,
    this.customBorder,
    this.decoration,
    this.color,
    this.tone = VihiPressableTone.surface,
    this.overlayBaseColor,
    this.enableFeedback = true,
    this.semanticLabel,
    this.clipBehavior = Clip.antiAlias,
    this.contentClipBehavior = Clip.none,
    this.overlayAboveChild = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveShape =
        customBorder ??
        RoundedRectangleBorder(
          borderRadius:
              borderRadius ??
              BorderRadius.circular((size ?? width ?? height ?? 40) / 2),
        );

    return VihiPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      customBorder: effectiveShape,
      decoration: decoration,
      color: color,
      tone: tone,
      overlayBaseColor: overlayBaseColor,
      enableFeedback: enableFeedback,
      semanticLabel: semanticLabel,
      clipBehavior: clipBehavior,
      contentClipBehavior: contentClipBehavior,
      overlayAboveChild: overlayAboveChild,
      child: SizedBox(
        width: width ?? size,
        height: height ?? size,
        child: expandChild ? child : Center(child: child),
      ),
    );
  }
}
