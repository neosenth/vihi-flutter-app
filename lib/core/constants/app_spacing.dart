/// App spacing constants
class AppSpacing {
  AppSpacing._();

  // Base spacing unit
  static const double unit = 8.0;

  // Common spacing values
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;
  static const double xxxxl = 64.0;

  // Page padding
  static const double pagePaddingHorizontal = 24.0;
  static const double pagePaddingVertical = 16.0;

  // Top app bar metrics
  static const double topBarHeight = 56.0;
  static const double topBarSideWidth = 56.0;
  static const double topBarActionEndPadding = 4.0;
  static const double topBarTitleSpacing = 0.0;

  // Card padding
  static const double cardPadding = 16.0;

  // Input padding
  static const double inputPaddingHorizontal = 16.0;
  static const double inputPaddingVertical = 14.0;

  // Button dimensions
  static const double buttonHeight = 48.0;
  static const double buttonHeightSmall = 40.0;
  static const double buttonRadius = 24.0;

  // Border radius
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 999.0;

  // Icon sizes
  static const double iconSm = 16.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;
  static const double iconXl = 48.0;

  // Avatar sizes
  static const double avatarSm = 32.0;
  static const double avatarMd = 48.0;
  static const double avatarLg = 64.0;
  static const double avatarXl = 96.0;

  // ── ViHi metrics ───────────────────────────────────────────────────────────
  /// Bottom-sheet top corner radius (`Sheet`).
  static const double radiusSheet = 28.0;

  /// Floating glass tab-bar corner radius (`TabBar`).
  static const double radiusTabBar = 26.0;

  /// Default ViHi card / media-thumbnail radius (`ReelThumb`, cards).
  static const double radiusCard = 18.0;

  /// Pill-button heights (`Btn` sm / md / lg).
  static const double vihiBtnHeightSm = 38.0;
  static const double vihiBtnHeightMd = 50.0;
  static const double vihiBtnHeightLg = 56.0;

  /// Chip height (`Chip`).
  static const double chipHeight = 38.0;

  /// Floating glass tab-bar height (inner pill, without bottom inset).
  static const double tabBarHeight = 62.0;

  /// Icon-only tab-bar height used on immersive surfaces (the Takes feed), where
  /// the bar floats over full-bleed video. Labels are hidden in this mode and
  /// the icons are enlarged ([tabBarCompactIconSize]); the pill is sized to give
  /// those bigger icons room to breathe.
  static const double tabBarHeightCompact = 52.0;

  /// Enlarged icon size for the icon-only (compact) tab bar.
  static const double tabBarCompactIconSize = 27.0;

  /// Default tab-bar icon size (with a label beneath).
  static const double tabBarIconSize = 23.0;
}
