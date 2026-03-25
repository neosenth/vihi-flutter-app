import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

/// App theme configuration
class AppTheme {
  AppTheme._();

  static const double _pressedOverlayOpacity = 0.14;
  static const double _hoveredOverlayOpacity = 0.08;
  static const double _focusedOverlayOpacity = 0.10;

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

  static ThemeData get lightTheme {
    final surfaceOverlay = overlayColorFor(AppColors.primary);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTypography.bodyFontFamily,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkRipple.splashFactory,
      splashColor: AppColors.primary.withValues(alpha: _pressedOverlayOpacity),
      highlightColor: AppColors.primary.withValues(
        alpha: _focusedOverlayOpacity,
      ),
      hoverColor: AppColors.primary.withValues(alpha: _hoveredOverlayOpacity),
      focusColor: AppColors.primary.withValues(alpha: _focusedOverlayOpacity),
      textTheme: const TextTheme(
        displayLarge: AppTypography.h1,
        displayMedium: AppTypography.h2,
        displaySmall: AppTypography.h3,
        headlineLarge: AppTypography.h3,
        headlineMedium: AppTypography.h4,
        headlineSmall: AppTypography.h4,
        titleLarge: AppTypography.h4,
        titleMedium: AppTypography.h4,
        titleSmall: AppTypography.labelLarge,
        bodyLarge: AppTypography.bodyLarge,
        bodyMedium: AppTypography.bodyMedium,
        bodySmall: AppTypography.bodySmall,
        labelLarge: AppTypography.labelLarge,
        labelMedium: AppTypography.labelMedium,
        labelSmall: AppTypography.labelSmall,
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
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.iconPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              disabledBackgroundColor: AppColors.buttonDisabled,
              disabledForegroundColor: AppColors.buttonTextDisabled,
              minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
              textStyle: AppTypography.buttonLarge,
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
              minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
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
              minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
              textStyle: AppTypography.buttonLarge.copyWith(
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
              textStyle: AppTypography.buttonMedium.copyWith(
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
        labelStyle: const TextStyle(
          fontFamily: AppTypography.bodyFontFamily,
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
        floatingLabelStyle: const TextStyle(
          fontFamily: AppTypography.bodyFontFamily,
          color: AppColors.borderFocused,
          fontSize: 12,
        ),
        hintStyle: const TextStyle(
          fontFamily: AppTypography.bodyFontFamily,
          color: AppColors.textTertiary,
          fontSize: 14,
        ),
        errorStyle: const TextStyle(
          fontFamily: AppTypography.bodyFontFamily,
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
        contentTextStyle: const TextStyle(
          fontFamily: AppTypography.bodyFontFamily,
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
}
