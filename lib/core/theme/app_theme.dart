import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

/// App theme configuration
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

  static ThemeData lightTheme(Locale locale) {
    final surfaceOverlay = overlayColorFor(AppColors.primary);
    final fontScheme = AppTypography.resolveFontScheme(locale);
    final typography = AppTypography.forLocale(locale);
    const buttonMinimumSize = Size(
      _buttonMinimumWidth,
      AppSpacing.buttonHeight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontScheme.bodyFontFamily,
      extensions: <ThemeExtension<dynamic>>[fontScheme, typography],
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkRipple.splashFactory,
      splashColor: AppColors.primary.withValues(alpha: _pressedOverlayOpacity),
      highlightColor: AppColors.primary.withValues(
        alpha: _focusedOverlayOpacity,
      ),
      hoverColor: AppColors.primary.withValues(alpha: _hoveredOverlayOpacity),
      focusColor: AppColors.primary.withValues(alpha: _focusedOverlayOpacity),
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
      dialogTheme: DialogThemeData(backgroundColor: AppColors.background),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.primaryLight,
        surface: AppColors.surface,
        outline: AppColors.border,
        outlineVariant: AppColors.divider,
        error: AppColors.error,
        onPrimary: AppColors.textOnPrimary,
        onSecondary: AppColors.textOnPrimary,
        onSurface: AppColors.textPrimary,
        onError: AppColors.textOnPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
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
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              disabledBackgroundColor: AppColors.buttonDisabled,
              disabledForegroundColor: AppColors.buttonTextDisabled,
              minimumSize: buttonMinimumSize,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
              textStyle: typography.buttonLarge,
              elevation: 0,
            ).copyWith(
              overlayColor: surfaceOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: buttonMinimumSize,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
            ).copyWith(
              overlayColor: surfaceOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              minimumSize: buttonMinimumSize,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
              textStyle: typography.buttonLarge.copyWith(
                color: AppColors.primary,
              ),
            ).copyWith(
              overlayColor: surfaceOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: typography.buttonMedium.copyWith(
                color: AppColors.primary,
              ),
            ).copyWith(
              overlayColor: surfaceOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.iconPrimary)
            .copyWith(
              overlayColor: surfaceOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      listTileTheme: const ListTileThemeData(
        enableFeedback: true,
        selectedColor: AppColors.primary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.inputPaddingHorizontal,
          vertical: AppSpacing.inputPaddingVertical,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(
            color: AppColors.borderFocused,
            width: 2,
          ),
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
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.iconSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: TextStyle(
          fontFamily: fontScheme.bodyFontFamily,
          fontFamilyFallback: fontScheme.fontFamilyFallback,
          color: AppColors.textOnPrimary,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData darkTheme(Locale locale) {
    final primaryOverlay = overlayColorFor(AppColors.primary);
    final fontScheme = AppTypography.resolveFontScheme(locale);
    final typography = AppTypography.forLocale(locale);
    const buttonMinimumSize = Size(
      _buttonMinimumWidth,
      AppSpacing.buttonHeight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontScheme.bodyFontFamily,
      extensions: <ThemeExtension<dynamic>>[fontScheme, typography],
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.primaryLight,
        surface: Color(0xFF1E1E1E),
        outline: Colors.white24,
        outlineVariant: Colors.white12,
        error: AppColors.error,
        onPrimary: AppColors.textOnPrimary,
        onSecondary: AppColors.textOnPrimary,
        onSurface: Colors.white,
        onError: AppColors.textOnPrimary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              disabledBackgroundColor: AppColors.primary.withValues(
                alpha: 0.45,
              ),
              disabledForegroundColor: Colors.white70,
              minimumSize: buttonMinimumSize,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
              textStyle: typography.buttonLarge,
              elevation: 0,
            ).copyWith(
              overlayColor: primaryOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              disabledBackgroundColor: AppColors.primary.withValues(
                alpha: 0.45,
              ),
              disabledForegroundColor: Colors.white70,
              minimumSize: buttonMinimumSize,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
              textStyle: typography.buttonLarge,
            ).copyWith(
              overlayColor: primaryOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: typography.buttonMedium.copyWith(
                color: AppColors.primary,
              ),
            ).copyWith(
              overlayColor: primaryOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              minimumSize: buttonMinimumSize,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
              textStyle: typography.buttonLarge.copyWith(
                color: AppColors.primary,
              ),
            ).copyWith(
              overlayColor: primaryOverlay,
              splashFactory: InkRipple.splashFactory,
              enableFeedback: true,
            ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }
}
