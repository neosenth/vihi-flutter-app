import 'package:flutter/material.dart';

/// ViHi color palette — **Lumé** visual system (dark-luxury, gold accent).
///
/// The product name stays "ViHi"; "Lumé" is the design language only.
/// This is a single dark theme (no light variant). The canonical Lumé tokens
/// are defined first; the legacy semantic names (primary/background/surface/…)
/// are kept as aliases pointing at Lumé tokens so existing screens adopt the
/// dark-gold look without touching every call site.
class AppColors {
  AppColors._();

  // ── Lumé canonical tokens (source of truth) ───────────────────────────────
  /// Page background — the darkest surface (`--bg`).
  static const Color bg = Color(0xFF141009);

  /// Raised card / sheet surface (`--surface`).
  static const Color lumeSurface = Color(0xFF1D1810);

  /// Subtle inset fill for chips, ghost buttons, pills (`--surface-2`, ~57%).
  static const Color surface2 = Color(0x91272015);

  /// Frosted-glass fill for the floating tab bar (`--surface-glass`, 60%).
  static const Color glass = Color(0x99282116);

  /// Hairline border, low contrast (`--line`, 10%).
  static const Color line = Color(0x1AE8D2AA);

  /// Stronger hairline / outline (`--line-strong`, 28%).
  static const Color lineStrong = Color(0x47E8D2AA);

  /// Primary text on dark (`--text`).
  static const Color text = Color(0xFFF6EFE2);

  /// Muted / secondary text (`--muted`).
  static const Color muted = Color(0xFFA89B82);

  /// Gold accent (`--gold`).
  static const Color gold = Color(0xFFD9B68C);

  /// Gold glow for primary-button shadow (`--gold-glow`, ~55%).
  static const Color goldGlow = Color(0x8CD9B68C);

  /// Gold tint over surface, for selected/active fills (`--gold-tint`).
  static const Color goldTint = Color(0xFF3B3124);

  /// Text/icon on a gold fill (`--on-gold`).
  static const Color onGold = Color(0xFF1A130A);

  // ── Legacy semantic names (aliases → Lumé tokens) ─────────────────────────
  // Primary colors
  static const Color primary = gold;
  static const Color primaryLight = Color(0xFFE6CCA8);
  static const Color primaryDark = Color(0xFFB8946A);

  // Background colors
  static const Color background = bg;
  static const Color backgroundSecondary = lumeSurface;
  static const Color surface = lumeSurface;

  // Text colors
  static const Color textPrimary = text;
  static const Color textSecondary = muted;
  static const Color textTertiary = Color(0xFF7C7059);
  static const Color textOnPrimary = onGold;

  // Border and outline colors
  static const Color border = lineStrong;
  static const Color borderFocused = gold;
  static const Color divider = line;

  // Status colors (tuned for legibility on the dark Lumé surface)
  static const Color success = Color(0xFF53C08D);
  static const Color error = Color(0xFFE5575C);
  static const Color warning = Color(0xFFE0A458);
  static const Color info = Color(0xFF6FA8C7);

  // Button colors
  static const Color buttonDisabled = Color(0xFF2A2417);
  static const Color buttonTextDisabled = Color(0xFF6E6452);

  // Overlay colors
  static const Color overlay = Color(0x8C000000);
  static const Color shimmer = Color(0xFF2A2417);

  // Icon colors
  static const Color iconPrimary = text;
  static const Color iconSecondary = muted;
  static const Color iconOnPrimary = onGold;
}
