import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../theme/vihi_colors.dart';

class AppFontFamilies {
  AppFontFamilies._();

  /// ViHi display serif — used for headings / titles (Latin scripts).
  static const String cormorantGaramond = 'Cormorant Garamond';

  /// ViHi UI grotesk — used for body / labels / buttons (Latin scripts).
  static const String hankenGrotesk = 'Hanken Grotesk';

  static const String poppins = 'Poppins';
  static const String nunitoSans = 'Nunito Sans';
  static const String notoSansDevanagari = 'Noto Sans Devanagari';
  static const String notoSansTamil = 'Noto Sans Tamil';
  static const String notoSansTelugu = 'Noto Sans Telugu';
  static const String notoSansBengali = 'Noto Sans Bengali';
  static const String notoSansOriya = 'Noto Sans Oriya';
  static const String notoSansGujarati = 'Noto Sans Gujarati';
  static const String notoSansKannada = 'Noto Sans Kannada';
  static const String notoSansMalayalam = 'Noto Sans Malayalam';
}

@immutable
class AppFontScheme extends ThemeExtension<AppFontScheme> {
  final String headingFontFamily;
  final String bodyFontFamily;
  final List<String> fontFamilyFallback;

  const AppFontScheme({
    required this.headingFontFamily,
    required this.bodyFontFamily,
    this.fontFamilyFallback = const [],
  });

  const AppFontScheme.english()
    : this(
        headingFontFamily: AppFontFamilies.cormorantGaramond,
        bodyFontFamily: AppFontFamilies.hankenGrotesk,
        // Nunito Sans backs glyphs the ViHi fonts lack (e.g. the ₹ sign).
        fontFamilyFallback: const [
          AppFontFamilies.hankenGrotesk,
          AppFontFamilies.nunitoSans,
        ],
      );

  static const AppFontScheme hindi = AppFontScheme(
    headingFontFamily: AppFontFamilies.notoSansDevanagari,
    bodyFontFamily: AppFontFamilies.notoSansDevanagari,
    fontFamilyFallback: [AppFontFamilies.nunitoSans],
  );

  static const AppFontScheme tamil = AppFontScheme(
    headingFontFamily: AppFontFamilies.notoSansTamil,
    bodyFontFamily: AppFontFamilies.notoSansTamil,
    fontFamilyFallback: [AppFontFamilies.nunitoSans],
  );

  static const AppFontScheme telugu = AppFontScheme(
    headingFontFamily: AppFontFamilies.notoSansTelugu,
    bodyFontFamily: AppFontFamilies.notoSansTelugu,
    fontFamilyFallback: [AppFontFamilies.nunitoSans],
  );

  static const AppFontScheme bengali = AppFontScheme(
    headingFontFamily: AppFontFamilies.notoSansBengali,
    bodyFontFamily: AppFontFamilies.notoSansBengali,
    fontFamilyFallback: [AppFontFamilies.nunitoSans],
  );

  static const AppFontScheme odia = AppFontScheme(
    headingFontFamily: AppFontFamilies.notoSansOriya,
    bodyFontFamily: AppFontFamilies.notoSansOriya,
    fontFamilyFallback: [AppFontFamilies.nunitoSans],
  );

  static const AppFontScheme gujarati = AppFontScheme(
    headingFontFamily: AppFontFamilies.notoSansGujarati,
    bodyFontFamily: AppFontFamilies.notoSansGujarati,
    fontFamilyFallback: [AppFontFamilies.nunitoSans],
  );

  static const AppFontScheme kannada = AppFontScheme(
    headingFontFamily: AppFontFamilies.notoSansKannada,
    bodyFontFamily: AppFontFamilies.notoSansKannada,
    fontFamilyFallback: [AppFontFamilies.nunitoSans],
  );

  static const AppFontScheme malayalam = AppFontScheme(
    headingFontFamily: AppFontFamilies.notoSansMalayalam,
    bodyFontFamily: AppFontFamilies.notoSansMalayalam,
    fontFamilyFallback: [AppFontFamilies.nunitoSans],
  );

  static AppFontScheme resolve(Locale locale) {
    switch (locale.languageCode) {
      case 'hi':
      case 'mr':
        return hindi;
      case 'ta':
        return tamil;
      case 'te':
        return telugu;
      case 'bn':
        return bengali;
      case 'or':
        return odia;
      case 'gu':
        return gujarati;
      case 'kn':
        return kannada;
      case 'ml':
        return malayalam;
      case 'en':
      default:
        return const AppFontScheme.english();
    }
  }

  @override
  AppFontScheme copyWith({
    String? headingFontFamily,
    String? bodyFontFamily,
    List<String>? fontFamilyFallback,
  }) {
    return AppFontScheme(
      headingFontFamily: headingFontFamily ?? this.headingFontFamily,
      bodyFontFamily: bodyFontFamily ?? this.bodyFontFamily,
      fontFamilyFallback: fontFamilyFallback ?? this.fontFamilyFallback,
    );
  }

  @override
  AppFontScheme lerp(ThemeExtension<AppFontScheme>? other, double t) {
    if (other is! AppFontScheme) return this;
    return t < 0.5 ? this : other;
  }
}

@immutable
class AppTypographyData extends ThemeExtension<AppTypographyData> {
  final AppFontScheme fontScheme;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle h4;
  final TextStyle h5;
  final TextStyle h6;
  final TextStyle topBarTitle;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;
  final TextStyle buttonLarge;
  final TextStyle buttonMedium;
  final TextStyle caption;

  const AppTypographyData({
    required this.fontScheme,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.h4,
    required this.h5,
    required this.h6,
    required this.topBarTitle,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
    required this.buttonLarge,
    required this.buttonMedium,
    required this.caption,
  });

  factory AppTypographyData.fromFontScheme(
    AppFontScheme fontScheme, {
    VihiColors colors = const VihiColors.dark(),
  }) {
    TextStyle headingStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required double height,
      required double letterSpacing,
      Color? color,
    }) {
      return TextStyle(
        fontFamily: fontScheme.headingFontFamily,
        fontFamilyFallback: fontScheme.fontFamilyFallback,
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? colors.textPrimary,
      );
    }

    TextStyle bodyStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required double height,
      double? letterSpacing,
      required Color color,
    }) {
      return TextStyle(
        fontFamily: fontScheme.bodyFontFamily,
        fontFamilyFallback: fontScheme.fontFamilyFallback,
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color,
      );
    }

    return AppTypographyData(
      fontScheme: fontScheme,
      h1: headingStyle(
        fontSize: 40,
        fontWeight: FontWeight.w600,
        height: 1.15,
        letterSpacing: 0.2,
      ),
      h2: headingStyle(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.2,
      ),
      h3: headingStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.2,
      ),
      h4: headingStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0,
      ),
      h5: headingStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.2,
      ),
      h6: headingStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.2,
      ),
      topBarTitle: TextStyle(
        fontFamily: fontScheme.bodyFontFamily,
        fontFamilyFallback: fontScheme.fontFamilyFallback,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      bodyLarge: bodyStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.6,
        letterSpacing: 0.2,
        color: colors.textSecondary,
      ),
      bodyMedium: bodyStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.6,
        letterSpacing: 0.2,
        color: colors.textSecondary,
      ),
      bodySmall: bodyStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.5,
        letterSpacing: 0.3,
        color: colors.textSecondary,
      ),
      labelLarge: bodyStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textPrimary,
      ),
      labelMedium: bodyStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textPrimary,
      ),
      labelSmall: bodyStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textSecondary,
      ),
      buttonLarge: bodyStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: 0.2,
        color: colors.textOnPrimary,
      ),
      buttonMedium: bodyStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.2,
        color: colors.textOnPrimary,
      ),
      caption: bodyStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: colors.textTertiary,
      ),
    );
  }

  @override
  AppTypographyData copyWith({
    AppFontScheme? fontScheme,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? h4,
    TextStyle? h5,
    TextStyle? h6,
    TextStyle? topBarTitle,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? buttonLarge,
    TextStyle? buttonMedium,
    TextStyle? caption,
  }) {
    return AppTypographyData(
      fontScheme: fontScheme ?? this.fontScheme,
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      h3: h3 ?? this.h3,
      h4: h4 ?? this.h4,
      h5: h5 ?? this.h5,
      h6: h6 ?? this.h6,
      topBarTitle: topBarTitle ?? this.topBarTitle,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodySmall: bodySmall ?? this.bodySmall,
      labelLarge: labelLarge ?? this.labelLarge,
      labelMedium: labelMedium ?? this.labelMedium,
      labelSmall: labelSmall ?? this.labelSmall,
      buttonLarge: buttonLarge ?? this.buttonLarge,
      buttonMedium: buttonMedium ?? this.buttonMedium,
      caption: caption ?? this.caption,
    );
  }

  @override
  AppTypographyData lerp(ThemeExtension<AppTypographyData>? other, double t) {
    if (other is! AppTypographyData) return this;
    return AppTypographyData(
      fontScheme: t < 0.5 ? fontScheme : other.fontScheme,
      h1: TextStyle.lerp(h1, other.h1, t) ?? h1,
      h2: TextStyle.lerp(h2, other.h2, t) ?? h2,
      h3: TextStyle.lerp(h3, other.h3, t) ?? h3,
      h4: TextStyle.lerp(h4, other.h4, t) ?? h4,
      h5: TextStyle.lerp(h5, other.h5, t) ?? h5,
      h6: TextStyle.lerp(h6, other.h6, t) ?? h6,
      topBarTitle:
          TextStyle.lerp(topBarTitle, other.topBarTitle, t) ?? topBarTitle,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t) ?? bodyLarge,
      bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t) ?? bodyMedium,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t) ?? bodySmall,
      labelLarge: TextStyle.lerp(labelLarge, other.labelLarge, t) ?? labelLarge,
      labelMedium:
          TextStyle.lerp(labelMedium, other.labelMedium, t) ?? labelMedium,
      labelSmall: TextStyle.lerp(labelSmall, other.labelSmall, t) ?? labelSmall,
      buttonLarge:
          TextStyle.lerp(buttonLarge, other.buttonLarge, t) ?? buttonLarge,
      buttonMedium:
          TextStyle.lerp(buttonMedium, other.buttonMedium, t) ?? buttonMedium,
      caption: TextStyle.lerp(caption, other.caption, t) ?? caption,
    );
  }
}

class AppTypography {
  AppTypography._();

  static AppFontScheme resolveFontScheme(Locale locale) {
    return AppFontScheme.resolve(locale);
  }

  static AppTypographyData forLocale(
    Locale locale, {
    VihiColors colors = const VihiColors.dark(),
  }) {
    return AppTypographyData.fromFontScheme(
      resolveFontScheme(locale),
      colors: colors,
    );
  }
}

extension AppTypographyBuildContext on BuildContext {
  AppFontScheme get appFontScheme {
    final locale =
        Localizations.maybeLocaleOf(this) ?? const Locale('en', 'IN');
    return Theme.of(this).extension<AppFontScheme>() ??
        AppTypography.resolveFontScheme(locale);
  }

  AppTypographyData get appTypography {
    final locale =
        Localizations.maybeLocaleOf(this) ?? const Locale('en', 'IN');
    return Theme.of(this).extension<AppTypographyData>() ??
        AppTypography.forLocale(locale);
  }
}

TextStyle lerpFontAwareTextStyle(TextStyle a, TextStyle b, double t) {
  return (TextStyle.lerp(a, b, t) ?? a).copyWith(
    fontSize: lerpDouble(a.fontSize, b.fontSize, t),
  );
}
