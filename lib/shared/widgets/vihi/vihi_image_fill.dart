import 'package:flutter/material.dart';

import '../../../core/theme/vihi_colors.dart';
import '../vihi_image.dart';

/// Gradient stand-in OR network image with the ViHi sheen + vignette overlay,
/// so media reads as premium imagery even before / without a real photo.
///
/// Mirrors the design's `ImageFill`. For gated/cached media prefer `VihiImage`;
/// this primitive is a lightweight decorative fill for cards, heroes and tiles.
class VihiImageFill extends StatelessWidget {
  const VihiImageFill({
    super.key,
    this.gradient,
    this.imageUrl,
    this.radius = 0,
    this.dim = 0,
    this.label,
    this.fit = BoxFit.cover,
    this.child,
  });

  /// Premium gradient placeholder shown when there is no [imageUrl].
  final Gradient? gradient;

  /// Optional network image painted over the gradient.
  final String? imageUrl;

  /// Corner radius for the whole fill.
  final double radius;

  /// Extra black scrim in the range [0, 1] painted over the fill.
  final double dim;

  /// Optional uppercase mono caption pinned bottom-left.
  final String? label;

  final BoxFit fit;

  /// Foreground content stacked above the sheen (e.g. play glyph, captions).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: gradient,
              color: gradient == null ? context.colors.surface2 : null,
            ),
          ),
          // Gated/cached media via VihiImage (auth cookie + disk cache). The
          // gradient base shows through while loading or on error.
          if (imageUrl != null && imageUrl!.isNotEmpty)
            Positioned.fill(
              child: VihiImage(
                url: imageUrl!,
                fit: fit,
                placeholder: (_, _) => const SizedBox.shrink(),
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          // Top-right sheen highlight.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.5, -1.0),
                radius: 1.1,
                colors: [Color(0x2EFFFFFF), Color(0x00FFFFFF)],
                stops: [0.0, 0.55],
              ),
            ),
          ),
          // Bottom vignette so overlaid text stays legible.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0x73000000)],
                stops: [0.45, 1.0],
              ),
            ),
          ),
          if (dim > 0) ColoredBox(color: Colors.black.withValues(alpha: dim)),
          if (label != null && label!.isNotEmpty)
            Positioned(
              left: 10,
              bottom: 8,
              child: Text(
                label!.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 9.5,
                  letterSpacing: 1,
                  color: Color(0x80FFFFFF),
                ),
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}
