import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// ViHi semantic colour palette, resolved per [Brightness].
///
/// This is the **single source of truth** for every theme-aware colour in the
/// app. It is registered as a [ThemeExtension] on both the light and dark
/// [ThemeData], so widgets read the correct value for the active theme via
/// `context.colors` (see [VihiColorsX]) instead of the brightness-locked
/// [AppColors] constants.
///
/// Field names mirror [AppColors] one-to-one, so a call site migrates simply by
/// swapping the `AppColors.` prefix for `context.colors.`.
///
/// The dark instance reuses the canonical [AppColors] constants; the light
/// instance is the warm-ivory + antique-gold daylight variant of the same
/// dark-luxury brand.
@immutable
class VihiColors extends ThemeExtension<VihiColors> {
  /// Which brightness this palette renders for.
  final Brightness brightness;

  // ── Surfaces ──────────────────────────────────────────────────────────────
  /// Page background — the base surface.
  final Color bg;

  /// Raised card / sheet surface.
  final Color surface;

  /// Subtle inset fill for chips, ghost buttons, pills.
  final Color surface2;

  /// Frosted-glass fill for the floating tab bar.
  final Color glass;

  // ── Lines ─────────────────────────────────────────────────────────────────
  /// Hairline border, low contrast.
  final Color line;

  /// Stronger hairline / outline.
  final Color lineStrong;

  // ── Text ──────────────────────────────────────────────────────────────────
  /// Primary text.
  final Color text;

  /// Muted / secondary text.
  final Color muted;

  /// Faint tertiary text (hints, captions).
  final Color textTertiary;

  // ── Gold accent ─────────────────────────────────────────────────────────────
  /// Gold accent — the primary brand colour.
  final Color gold;

  /// Gold glow for primary-button shadow.
  final Color goldGlow;

  /// Gold tint over surface, for selected / active fills.
  final Color goldTint;

  /// Text / icon on a gold fill.
  final Color onGold;

  /// Lighter gold variant.
  final Color primaryLight;

  /// Darker gold variant.
  final Color primaryDark;

  // ── Status ──────────────────────────────────────────────────────────────────
  final Color success;
  final Color error;
  final Color warning;
  final Color info;

  // ── Buttons ─────────────────────────────────────────────────────────────────
  final Color buttonDisabled;
  final Color buttonTextDisabled;

  // ── Misc ────────────────────────────────────────────────────────────────────
  /// Dark scrim behind modals / over media (intentionally dark in both themes).
  final Color overlay;

  /// Base fill for shimmer / skeleton placeholders.
  final Color shimmer;

  const VihiColors({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.glass,
    required this.line,
    required this.lineStrong,
    required this.text,
    required this.muted,
    required this.textTertiary,
    required this.gold,
    required this.goldGlow,
    required this.goldTint,
    required this.onGold,
    required this.primaryLight,
    required this.primaryDark,
    required this.success,
    required this.error,
    required this.warning,
    required this.info,
    required this.buttonDisabled,
    required this.buttonTextDisabled,
    required this.overlay,
    required this.shimmer,
  });

  /// Canonical dark palette — reuses the [AppColors] dark constants verbatim so
  /// there is a single source for the dark-luxury values.
  const VihiColors.dark()
    : brightness = Brightness.dark,
      bg = AppColors.bg,
      surface = AppColors.surface,
      surface2 = AppColors.surface2,
      glass = AppColors.glass,
      line = AppColors.line,
      lineStrong = AppColors.lineStrong,
      text = AppColors.text,
      muted = AppColors.muted,
      textTertiary = AppColors.textTertiary,
      gold = AppColors.gold,
      goldGlow = AppColors.goldGlow,
      goldTint = AppColors.goldTint,
      onGold = AppColors.onGold,
      primaryLight = AppColors.primaryLight,
      primaryDark = AppColors.primaryDark,
      success = AppColors.success,
      error = AppColors.error,
      warning = AppColors.warning,
      info = AppColors.info,
      buttonDisabled = AppColors.buttonDisabled,
      buttonTextDisabled = AppColors.buttonTextDisabled,
      overlay = AppColors.overlay,
      shimmer = AppColors.shimmer;

  /// Warm-ivory daylight palette — the light variant of the dark-luxury brand.
  ///
  /// Gold deepens to an antique bronze so it keeps adequate contrast against the
  /// ivory surfaces, and `onGold` flips to white for legible button labels.
  const VihiColors.light()
    : brightness = Brightness.light,
      bg = const Color(0xFFF5EFE4), // warm ivory page
      surface = const Color(0xFFFFFCF6), // warm white card / sheet
      surface2 = const Color(0x148A6D3B), // bronze ~8% inset fill
      glass = const Color(0xCCFFFCF6), // frosted warm white (tab bar)
      line = const Color(0x1F6B5836), // warm hairline ~12%
      lineStrong = const Color(0x476B5836), // warm outline ~28%
      text = const Color(0xFF2A2114), // deep espresso brown
      muted = const Color(0xFF6E6552), // warm grey-brown
      textTertiary = const Color(0xFF9B9279), // light warm grey
      gold = const Color(0xFFA57C3A), // antique gold accent
      goldGlow = const Color(0x33A57C3A),
      goldTint = const Color(0xFFF3E8D2), // pale gold wash (active fills)
      onGold = const Color(0xFFFFFFFF), // white on antique-gold fill
      primaryLight = const Color(0xFFC49A5A),
      primaryDark = const Color(0xFF7E5E26),
      success = const Color(0xFF2E9E6B),
      error = const Color(0xFFD1453B),
      warning = const Color(0xFFB9791C),
      info = const Color(0xFF2F7FA6),
      buttonDisabled = const Color(0xFFE9E2D4), // light warm grey
      buttonTextDisabled = const Color(0xFFB0A892),
      overlay = const Color(0x8C000000), // scrim stays dark over media/modals
      shimmer = const Color(0xFFECE4D5); // light warm shimmer base

  // ── Semantic aliases (derive from the fields above — auto-lerp via fields) ──
  /// Primary brand colour (alias of [gold]).
  Color get primary => gold;
  Color get background => bg;
  Color get backgroundSecondary => surface;
  Color get textPrimary => text;
  Color get textSecondary => muted;
  Color get textOnPrimary => onGold;
  Color get border => lineStrong;
  Color get borderFocused => gold;
  Color get divider => line;
  Color get iconPrimary => text;
  Color get iconSecondary => muted;
  Color get iconOnPrimary => onGold;

  /// True when this is the dark palette — handy for the rare branch that needs
  /// a different asset / blend per theme.
  bool get isDark => brightness == Brightness.dark;

  @override
  VihiColors copyWith({
    Brightness? brightness,
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? glass,
    Color? line,
    Color? lineStrong,
    Color? text,
    Color? muted,
    Color? textTertiary,
    Color? gold,
    Color? goldGlow,
    Color? goldTint,
    Color? onGold,
    Color? primaryLight,
    Color? primaryDark,
    Color? success,
    Color? error,
    Color? warning,
    Color? info,
    Color? buttonDisabled,
    Color? buttonTextDisabled,
    Color? overlay,
    Color? shimmer,
  }) {
    return VihiColors(
      brightness: brightness ?? this.brightness,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      glass: glass ?? this.glass,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      textTertiary: textTertiary ?? this.textTertiary,
      gold: gold ?? this.gold,
      goldGlow: goldGlow ?? this.goldGlow,
      goldTint: goldTint ?? this.goldTint,
      onGold: onGold ?? this.onGold,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDark: primaryDark ?? this.primaryDark,
      success: success ?? this.success,
      error: error ?? this.error,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      buttonDisabled: buttonDisabled ?? this.buttonDisabled,
      buttonTextDisabled: buttonTextDisabled ?? this.buttonTextDisabled,
      overlay: overlay ?? this.overlay,
      shimmer: shimmer ?? this.shimmer,
    );
  }

  @override
  VihiColors lerp(ThemeExtension<VihiColors>? other, double t) {
    if (other is! VihiColors) return this;
    return VihiColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldGlow: Color.lerp(goldGlow, other.goldGlow, t)!,
      goldTint: Color.lerp(goldTint, other.goldTint, t)!,
      onGold: Color.lerp(onGold, other.onGold, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      buttonDisabled: Color.lerp(buttonDisabled, other.buttonDisabled, t)!,
      buttonTextDisabled:
          Color.lerp(buttonTextDisabled, other.buttonTextDisabled, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      shimmer: Color.lerp(shimmer, other.shimmer, t)!,
    );
  }
}

/// Ergonomic access to the active [VihiColors] palette.
///
/// `context.colors.surface` resolves to the light or dark value depending on the
/// active [ThemeData]. Falls back to the dark palette when no extension is
/// registered (e.g. a bare `Theme` in a test), matching the historical default.
extension VihiColorsX on BuildContext {
  VihiColors get colors =>
      Theme.of(this).extension<VihiColors>() ?? const VihiColors.dark();
}
