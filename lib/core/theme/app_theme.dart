import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

/// App theme configuration — the **Lumé** visual system (dark-luxury, gold).
///
/// Lumé is a single dark theme: there is no light variant. [lume] is the
/// canonical builder; [lightTheme] and [darkTheme] are retained as thin
/// wrappers that return the same theme, so existing call sites keep compiling.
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

  /// Lumé is a single dark theme; both legacy entrypoints return it.
  static ThemeData lightTheme(Locale locale) => lume(locale);
  static ThemeData darkTheme(Locale locale) => lume(locale);

  /// The canonical Lumé (dark, gold) theme.
  static ThemeData lume(Locale locale) {
    final goldOverlay = overlayColorFor(AppColors.gold);
    final fontScheme = AppTypography.resolveFontScheme(locale);
    final typography = AppTypography.forLocale(locale);
    const buttonMinimumSize = Size(_buttonMinimumWidth, AppSpacing.buttonHeight);
    final pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontScheme.bodyFontFamily,
      extensions: <ThemeExtension<dynamic>>[fontScheme, typography],
      primaryColor: AppColors.gold,
      scaffoldBackgroundColor: AppColors.bg,
      canvasColor: AppColors.bg,
      splashFactory: InkRipple.splashFactory,
      splashColor: AppColors.gold.withValues(alpha: _pressedOverlayOpacity),
      highlightColor: AppColors.gold.withValues(alpha: _focusedOverlayOpacity),
      hoverColor: AppColors.gold.withValues(alpha: _hoveredOverlayOpacity),
      focusColor: AppColors.gold.withValues(alpha: _focusedOverlayOpacity),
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
      iconTheme: const IconThemeData(color: AppColors.iconPrimary),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.lumeSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.lumeSurface,
        modalBackgroundColor: AppColors.lumeSurface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusSheet),
          ),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.gold,
        selectionColor: AppColors.gold.withValues(alpha: 0.30),
        selectionHandleColor: AppColors.gold,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        onPrimary: AppColors.onGold,
        primaryContainer: AppColors.goldTint,
        onPrimaryContainer: AppColors.gold,
        secondary: AppColors.primaryLight,
        onSecondary: AppColors.onGold,
        secondaryContainer: AppColors.goldTint,
        onSecondaryContainer: AppColors.text,
        tertiary: AppColors.gold,
        onTertiary: AppColors.onGold,
        surface: AppColors.lumeSurface,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.muted,
        surfaceDim: AppColors.bg,
        surfaceBright: Color(0xFF2A2417),
        surfaceContainerLowest: AppColors.bg,
        surfaceContainerLow: Color(0xFF1A150D),
        surfaceContainer: AppColors.lumeSurface,
        surfaceContainerHigh: Color(0xFF241D12),
        surfaceContainerHighest: Color(0xFF2A2417),
        outline: AppColors.lineStrong,
        outlineVariant: AppColors.line,
        error: AppColors.error,
        onError: Colors.white,
        errorContainer: Color(0xFF53231F),
        onErrorContainer: Color(0xFFF6D6D3),
        inverseSurface: AppColors.text,
        onInverseSurface: AppColors.bg,
        shadow: Colors.black,
        scrim: Colors.black,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.text,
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
        iconTheme: const IconThemeData(color: AppColors.iconPrimary),
        titleTextStyle: typography.topBarTitle,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.onGold,
              disabledBackgroundColor: AppColors.buttonDisabled,
              disabledForegroundColor: AppColors.buttonTextDisabled,
              minimumSize: buttonMinimumSize,
              shape: pillShape,
              textStyle: typography.buttonLarge,
              elevation: 0,
            ).copyWith(
              overlayColor: overlayColorFor(AppColors.onGold),
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.onGold,
              disabledBackgroundColor: AppColors.buttonDisabled,
              disabledForegroundColor: AppColors.buttonTextDisabled,
              minimumSize: buttonMinimumSize,
              shape: pillShape,
              textStyle: typography.buttonLarge,
            ).copyWith(
              overlayColor: overlayColorFor(AppColors.onGold),
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: AppColors.text,
              side: const BorderSide(color: AppColors.lineStrong, width: 1.5),
              minimumSize: buttonMinimumSize,
              shape: pillShape,
              textStyle: typography.buttonLarge.copyWith(color: AppColors.text),
            ).copyWith(
              overlayColor: goldOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: AppColors.gold,
              textStyle: typography.buttonMedium.copyWith(color: AppColors.gold),
            ).copyWith(
              overlayColor: goldOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.iconPrimary)
            .copyWith(
              overlayColor: goldOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      listTileTheme: const ListTileThemeData(
        enableFeedback: true,
        iconColor: AppColors.iconSecondary,
        textColor: AppColors.text,
        selectedColor: AppColors.gold,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.inputPaddingHorizontal,
          vertical: AppSpacing.inputPaddingVertical,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.lineStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.borderFocused, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        labelStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: AppColors.borderFocused,
          fontSize: 12,
        ),
        hintStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: AppColors.textTertiary,
          fontSize: 14,
        ),
        errorStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: AppColors.error,
          fontSize: 12,
        ),
        suffixIconColor: AppColors.iconSecondary,
        prefixIconColor: AppColors.iconSecondary,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lumeSurface,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.gold,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF2A2417),
        contentTextStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: AppColors.text,
          fontSize: 14,
        ),
        actionTextColor: AppColors.gold,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
