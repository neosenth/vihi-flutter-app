import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import 'lume_image_fill.dart';
import 'lume_pro_avatar.dart';

/// Thumbnail for a "Take" (short service video). Play glyph, duration, caption
/// and an optional pro chip over a [LumeImageFill]. Mirrors `ReelThumb`
/// (renamed "Takes" per the product naming).
class LumeTakeThumb extends StatelessWidget {
  const LumeTakeThumb({
    super.key,
    this.imageUrl,
    this.gradient,
    required this.caption,
    this.duration,
    this.proName,
    this.proImageUrl,
    this.width,
    this.height = 220,
    this.radius = AppSpacing.radiusCard,
    this.onTap,
  });

  final String? imageUrl;
  final Gradient? gradient;
  final String caption;
  final String? duration;
  final String? proName;
  final String? proImageUrl;
  final double? width;
  final double height;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: LumeImageFill(
          gradient: gradient,
          imageUrl: imageUrl,
          radius: radius,
          child: Stack(
            children: [
              Positioned(top: 12, left: 12, child: _playGlyph()),
              if (duration != null)
                Positioned(
                  top: 16,
                  right: 12,
                  child: Text(
                    duration!,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                      color: const Color(0xE6FFFFFF),
                    ),
                  ),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        height: 1.25,
                        color: Colors.white,
                        shadows: const [
                          Shadow(
                            color: Color(0x80000000),
                            blurRadius: 8,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    if (proName != null && proName!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LumeProAvatar(
                              name: proName!,
                              imageUrl: proImageUrl,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              proName!.split(' ').first,
                              style: TextStyle(
                                fontFamily: scheme.bodyFontFamily,
                                fontFamilyFallback: scheme.fontFamilyFallback,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: const Color(0xEAFFFFFF),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _playGlyph() {
    // Solid translucent circle (no per-thumb BackdropFilter) to avoid scroll
    // jank when many Takes render in a list/grid.
    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(
        color: Color(0xAA14110D),
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Icon(Icons.play_arrow_rounded, size: 18, color: Colors.white),
      ),
    );
  }
}
