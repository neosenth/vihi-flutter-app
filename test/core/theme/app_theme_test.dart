import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/constants/app_colors.dart';
import 'package:vihi/core/constants/app_typography.dart';
import 'package:vihi/core/theme/app_theme.dart';

void main() {
  group('AppTheme ripple styling', () {
    test('buttons and icon buttons use Lumé ripple overlay styling', () {
      final theme = AppTheme.lightTheme(const Locale('en', 'IN'));
      // Gold-filled buttons ripple dark (on-gold) so the press reads on gold;
      // transparent buttons (outlined/text/icon) ripple gold on the dark bg.
      final pressedOverlay = AppColors.gold.withValues(alpha: 0.14);
      final hoverOverlay = AppColors.gold.withValues(alpha: 0.08);
      final focusOverlay = AppColors.gold.withValues(alpha: 0.10);
      final filledPressedOverlay = AppColors.onGold.withValues(alpha: 0.14);

      expect(theme.splashFactory, InkRipple.splashFactory);
      expect(theme.splashColor, pressedOverlay);
      expect(theme.hoverColor, hoverOverlay);
      expect(theme.focusColor, focusOverlay);

      expect(
        theme.elevatedButtonTheme.style?.overlayColor?.resolve({
          WidgetState.pressed,
        }),
        filledPressedOverlay,
      );
      expect(
        theme.filledButtonTheme.style?.overlayColor?.resolve({
          WidgetState.pressed,
        }),
        filledPressedOverlay,
      );
      expect(
        theme.outlinedButtonTheme.style?.overlayColor?.resolve({
          WidgetState.pressed,
        }),
        pressedOverlay,
      );
      expect(
        theme.textButtonTheme.style?.overlayColor?.resolve({
          WidgetState.pressed,
        }),
        pressedOverlay,
      );
      expect(
        theme.iconButtonTheme.style?.overlayColor?.resolve({
          WidgetState.pressed,
        }),
        pressedOverlay,
      );
    });

    test('overlay helper resolves hover, focus, and pressed states', () {
      expect(
        AppTheme.resolveOverlayColor({
          WidgetState.hovered,
        }, baseColor: Colors.white),
        Colors.white.withValues(alpha: 0.08),
      );
      expect(
        AppTheme.resolveOverlayColor({
          WidgetState.focused,
        }, baseColor: Colors.white),
        Colors.white.withValues(alpha: 0.10),
      );
      expect(
        AppTheme.resolveOverlayColor({
          WidgetState.pressed,
        }, baseColor: Colors.white),
        Colors.white.withValues(alpha: 0.14),
      );
    });

    test('resolves English and localized font schemes', () {
      final englishTheme = AppTheme.lightTheme(
        const Locale.fromSubtags(languageCode: 'en', countryCode: 'US'),
      );
      final hindiTheme = AppTheme.lightTheme(const Locale('hi', 'IN'));

      final englishFonts = englishTheme.extension<AppFontScheme>();
      final hindiFonts = hindiTheme.extension<AppFontScheme>();

      expect(englishFonts, isNotNull);
      expect(hindiFonts, isNotNull);
      expect(englishFonts!.headingFontFamily, AppFontFamilies.cormorantGaramond);
      expect(englishFonts.bodyFontFamily, AppFontFamilies.hankenGrotesk);
      expect(hindiFonts!.headingFontFamily, AppFontFamilies.notoSansDevanagari);
      expect(hindiFonts.bodyFontFamily, AppFontFamilies.notoSansDevanagari);
    });

    test('button themes keep finite minimum widths', () {
      final theme = AppTheme.lightTheme(const Locale('en', 'IN'));

      final elevatedMin = theme.elevatedButtonTheme.style?.minimumSize?.resolve(
        <WidgetState>{},
      );
      final filledMin = theme.filledButtonTheme.style?.minimumSize?.resolve(
        <WidgetState>{},
      );
      final outlinedMin = theme.outlinedButtonTheme.style?.minimumSize?.resolve(
        <WidgetState>{},
      );

      expect(elevatedMin, isNotNull);
      expect(filledMin, isNotNull);
      expect(outlinedMin, isNotNull);
      expect(elevatedMin!.width.isFinite, isTrue);
      expect(filledMin!.width.isFinite, isTrue);
      expect(outlinedMin!.width.isFinite, isTrue);
      expect(elevatedMin.height, greaterThan(0));
      expect(filledMin.height, greaterThan(0));
      expect(outlinedMin.height, greaterThan(0));
    });
  });
}
