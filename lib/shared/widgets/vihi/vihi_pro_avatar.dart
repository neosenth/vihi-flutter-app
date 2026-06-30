import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';
import '../vihi_image.dart';

/// Circular pro/user avatar with an initials fallback, an optional gold ring
/// and an optional verified badge. Mirrors the design's `ProAvatar`.
class VihiProAvatar extends StatelessWidget {
  const VihiProAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 44,
    this.ring = false,
    this.verified = false,
    this.gradient,
  });

  final String name;
  final String? imageUrl;
  final double size;

  /// Draws a gold ring (with a background gap) around the avatar.
  final bool ring;

  /// Shows a gold verified badge at the bottom-right.
  final bool verified;

  /// Gradient used behind the initials when there is no [imageUrl].
  final Gradient? gradient;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final letters = parts.map((p) => p[0]).join();
    return letters.substring(0, letters.length >= 2 ? 2 : letters.length).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;

    Widget avatar = Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient,
        color: gradient == null ? colors.surface2 : null,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Text(
              _initials,
              style: TextStyle(
                fontFamily: scheme.headingFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: size * 0.4,
                color: const Color(0xEAFFFFFF),
              ),
            ),
          ),
          if (imageUrl != null && imageUrl!.isNotEmpty)
            Positioned.fill(
              child: VihiImage(
                url: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => const SizedBox.shrink(),
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    );

    if (ring) {
      avatar = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.bg,
          border: Border.all(color: colors.gold, width: 1.5),
        ),
        padding: const EdgeInsets.all(2),
        child: avatar,
      );
    }

    if (!verified) return avatar;

    final badge = size * 0.36;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.bg,
            ),
            padding: const EdgeInsets.all(1),
            child: Icon(Icons.verified_rounded, color: colors.gold, size: badge),
          ),
        ),
      ],
    );
  }
}
