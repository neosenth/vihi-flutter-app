import 'package:flutter/material.dart';

/// Warm ViHi gradient stand-ins per top-level category slug (seeded categories
/// have no image_url yet; these mirror the design's G.* tokens).
LinearGradient categoryGradient(String slug) {
  switch (slug) {
    case 'hair':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3B2A22), Color(0xFF8C6A3C)],
      );
    case 'salon':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2D2236), Color(0xFF7A567F)],
      );
    case 'spa':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1F2E2A), Color(0xFF4F7A66)],
      );
    case 'makeup':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3A1F2A), Color(0xFF9C5A6C)],
      );
    default:
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4A3326), Color(0xFFA06B46)],
      );
  }
}

/// A warm sub-gradient for subcategory / service tiles, varied by index.
LinearGradient serviceGradient(int i) {
  const palettes = [
    [Color(0xFF4A3326), Color(0xFFA06B46)],
    [Color(0xFF2A2230), Color(0xFF7C5A7A)],
    [Color(0xFF243029), Color(0xFF5E8A6E)],
    [Color(0xFF3A232C), Color(0xFF9C5A6C)],
    [Color(0xFF322A1C), Color(0xFFB59148)],
    [Color(0xFF1F2733), Color(0xFF4F6F8F)],
  ];
  final p = palettes[i % palettes.length];
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: p,
  );
}

/// Maps a category icon token (from the taxonomy seed) to a Material glyph.
IconData iconForToken(String token) {
  switch (token) {
    case 'scissors':
      return Icons.content_cut_rounded;
    case 'sparkle':
      return Icons.auto_awesome_rounded;
    case 'droplet':
      return Icons.water_drop_rounded;
    case 'brush':
      return Icons.brush_rounded;
    default:
      return Icons.spa_rounded;
  }
}
