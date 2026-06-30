import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';
import 'vihi_colors.dart';

/// App theme configuration — the **ViHi** visual system (dark-luxury, gold).
///
/// ViHi ships a dark and a light variant of the same brand. Both are produced by
/// the single private [_build] builder, parameterised by a [VihiColors] palette
/// and a [Brightness], so every component style has exactly one definition.
///
/// [light] and [dark] are the canonical entrypoints. [vihi], [lightTheme] and
/// [darkTheme] are retained as compatibility wrappers that return the dark
/// theme (the historical default), so existing call sites and tests keep
/// behaving exactly as before.
class AppTheme {
  AppTheme._();

  static const double _pressedOverlayOpacity = 0.14;
  static const double _hoveredOverlayOpacity = 0.08;
  static const double _focusedOverlayOpacity = 0.10;
  static const double _buttonMinimumWidth = 64;

  static WidgetStateProperty<Color?> overlayColorFor(Color baseColor) {
    return WidgetStateProperty.resolveWith<Color?>(
      (Set<WidgetState> states) =>
          resolveOverlayColor(states, baseColor: baseColor),
    );
  }

  static Color? resolveOverlayColor(
    Set<WidgetState> states, {
    required Color baseColor,
    double pressedOpacity = _pressedOverlayOpacity,
    double hoveredOpacity = _hoveredOverlayOpacity,
    double focusedOpacity = _focusedOverlayOpacity,
  }) {
    if (states.contains(WidgetState.pressed)) {
      return baseColor.withValues(alpha: pressedOpacity);
    }
    if (states.contains(WidgetState.focused)) {
      return baseColor.withValues(alpha: focusedOpacity);
    }
    if (states.contains(WidgetState.hovered)) {
      return baseColor.withValues(alpha: hoveredOpacity);
    }
    return null;
  }

  /// The canonical dark (gold-on-charcoal) theme.
  static ThemeData dark(Locale locale) =>
      _build(locale: locale, colors: const VihiColors.dark());

  /// The canonical light (gold-on-ivory) theme.
  static ThemeData light(Locale locale) =>
      _build(locale: locale, colors: const VihiColors.light());

  /// Canonical builder, retained for callers/tests that referenced it directly.
  /// Returns the dark theme (the historical default look).
  static ThemeData vihi(Locale locale) => dark(locale);

  /// Compatibility aliases — both historically returned the single dark theme,
  /// and continue to, so existing tests and screenshot baselines are unchanged.
  /// New code should use [light] / [dark] explicitly.
  @Deprecated('Use AppTheme.dark or AppTheme.light')
  static ThemeData lightTheme(Locale locale) => dark(locale);
  @Deprecated('Use AppTheme.dark or AppTheme.light')
  static ThemeData darkTheme(Locale locale) => dark(locale);

  /// Builds a [ColorScheme] for [colors] / [colors.brightness].
  static ColorScheme _colorScheme(VihiColors colors) {
    if (colors.isDark) {
      return ColorScheme.dark(
        primary: colors.gold,
        onPrimary: colors.onGold,
        primaryContainer: colors.goldTint,
        onPrimaryContainer: colors.gold,
        secondary: colors.primaryLight,
        onSecondary: colors.onGold,
        secondaryContainer: colors.goldTint,
        onSecondaryContainer: colors.text,
        tertiary: colors.gold,
        onTertiary: colors.onGold,
        surface: colors.surface,
        onSurface: colors.text,
        onSurfaceVariant: colors.muted,
        surfaceDim: colors.bg,
        surfaceBright: const Color(0xFF2A2417),
        surfaceContainerLowest: colors.bg,
        surfaceContainerLow: const Color(0xFF1A150D),
        surfaceContainer: colors.surface,
        surfaceContainerHigh: const Color(0xFF241D12),
        surfaceContainerHighest: const Color(0xFF2A2417),
        outline: colors.lineStrong,
        outlineVariant: colors.line,
        error: colors.error,
        onError: Colors.white,
        errorContainer: const Color(0xFF53231F),
        onErrorContainer: const Color(0xFFF6D6D3),
        inverseSurface: colors.text,
        onInverseSurface: colors.bg,
        shadow: Colors.black,
        scrim: Colors.black,
      );
    }
    return ColorScheme.light(
      primary: colors.gold,
      onPrimary: colors.onGold,
      primaryContainer: colors.goldTint,
      onPrimaryContainer: colors.primaryDark,
      secondary: colors.primaryDark,
      onSecondary: Colors.white,
      secondaryContainer: colors.goldTint,
      onSecondaryContainer: colors.text,
      tertiary: colors.gold,
      onTertiary: colors.onGold,
      surface: colors.surface,
      onSurface: colors.text,
      onSurfaceVariant: colors.muted,
      surfaceDim: const Color(0xFFE7DFCF),
      surfaceBright: Colors.white,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFBF6EC),
      surfaceContainer: colors.surface,
      surfaceContainerHigh: const Color(0xFFF1E9DA),
      surfaceContainerHighest: const Color(0xFFEBE2D1),
      outline: colors.lineStrong,
      outlineVariant: colors.line,
      error: colors.error,
      onError: Colors.white,
      errorContainer: const Color(0xFFF7DCD9),
      onErrorContainer: const Color(0xFF5C1A16),
      inverseSurface: colors.text,
      onInverseSurface: colors.bg,
      shadow: Colors.black,
      scrim: Colors.black,
    );
  }

  /// Single source of truth for both themes.
  static ThemeData _build({
    required Locale locale,
    required VihiColors colors,
  }) {
    final goldOverlay = overlayColorFor(colors.gold);
    final fontScheme = AppTypography.resolveFontScheme(locale);
    final typography = AppTypography.forLocale(locale, colors: colors);
    const buttonMinimumSize = Size(_buttonMinimumWidth, AppSpacing.buttonHeight);
    final pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      fontFamily: fontScheme.bodyFontFamily,
      extensions: <ThemeExtension<dynamic>>[fontScheme, typography, colors],
      primaryColor: colors.gold,
      scaffoldBackgroundColor: colors.bg,
      canvasColor: colors.bg,
      splashFactory: InkRipple.splashFactory,
      splashColor: colors.gold.withValues(alpha: _pressedOverlayOpacity),
      highlightColor: colors.gold.withValues(alpha: _focusedOverlayOpacity),
      hoverColor: colors.gold.withValues(alpha: _hoveredOverlayOpacity),
      focusColor: colors.gold.withValues(alpha: _focusedOverlayOpacity),
      textTheme: TextTheme(
        displayLarge: typography.h1,
        displayMedium: typography.h2,
        displaySmall: typography.h3,
        headlineLarge: typography.h3,
        headlineMedium: typography.h4,
        headlineSmall: typography.h4,
        titleLarge: typography.h4,
        titleMedium: typography.h4,
        titleSmall: typography.labelLarge,
        bodyLarge: typography.bodyLarge,
        bodyMedium: typography.bodyMedium,
        bodySmall: typography.bodySmall,
        labelLarge: typography.labelLarge,
        labelMedium: typography.labelMedium,
        labelSmall: typography.labelSmall,
      ),
      iconTheme: IconThemeData(color: colors.iconPrimary),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        modalBackgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusSheet),
          ),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.gold,
        selectionColor: colors.gold.withValues(alpha: 0.30),
        selectionHandleColor: colors.gold,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      colorScheme: _colorScheme(colors),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leadingWidth: AppSpacing.topBarSideWidth,
        toolbarHeight: AppSpacing.topBarHeight,
        titleSpacing: AppSpacing.topBarTitleSpacing,
        actionsPadding: const EdgeInsetsDirectional.only(
          end: AppSpacing.topBarActionEndPadding,
        ),
        iconTheme: IconThemeData(color: colors.iconPrimary),
        titleTextStyle: typography.topBarTitle,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: colors.gold,
              foregroundColor: colors.onGold,
              disabledBackgroundColor: colors.buttonDisabled,
              disabledForegroundColor: colors.buttonTextDisabled,
              minimumSize: buttonMinimumSize,
              shape: pillShape,
              textStyle: typography.buttonLarge,
              elevation: 0,
            ).copyWith(
              overlayColor: overlayColorFor(colors.onGold),
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: colors.gold,
              foregroundColor: colors.onGold,
              disabledBackgroundColor: colors.buttonDisabled,
              disabledForegroundColor: colors.buttonTextDisabled,
              minimumSize: buttonMinimumSize,
              shape: pillShape,
              textStyle: typography.buttonLarge,
            ).copyWith(
              overlayColor: overlayColorFor(colors.onGold),
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: colors.text,
              side: BorderSide(color: colors.lineStrong, width: 1.5),
              minimumSize: buttonMinimumSize,
              shape: pillShape,
              textStyle: typography.buttonLarge.copyWith(color: colors.text),
            ).copyWith(
              overlayColor: goldOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: colors.gold,
              textStyle: typography.buttonMedium.copyWith(color: colors.gold),
            ).copyWith(
              overlayColor: goldOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: colors.iconPrimary)
            .copyWith(
              overlayColor: goldOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      listTileTheme: ListTileThemeData(
        enableFeedback: true,
        iconColor: colors.iconSecondary,
        textColor: colors.text,
        selectedColor: colors.gold,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.inputPaddingHorizontal,
          vertical: AppSpacing.inputPaddingVertical,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.lineStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.borderFocused, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        labelStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: colors.textSecondary,
          fontSize: 14,
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: colors.borderFocused,
          fontSize: 12,
        ),
        hintStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: colors.textTertiary,
          fontSize: 14,
        ),
        errorStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: colors.error,
          fontSize: 12,
        ),
        suffixIconColor: colors.iconSecondary,
        prefixIconColor: colors.iconSecondary,
      ),
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: 1,
        space: 0,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        selectedItemColor: colors.gold,
        unselectedItemColor: colors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.gold,
      ),
      // The snackbar is a deliberately high-emphasis dark mini-surface in both
      // themes (Material convention), so its colours stay fixed.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF2A2417),
        contentTextStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: const Color(0xFFF6EFE2),
          fontSize: 14,
        ),
        actionTextColor: const Color(0xFFD9B68C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
