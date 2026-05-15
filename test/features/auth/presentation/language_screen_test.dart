import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/l10n/locale_provider.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/auth/presentation/screens/language_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';

class _TestLocaleNotifier extends LocaleNotifier {
  _TestLocaleNotifier(this.initialLocale);

  final Locale initialLocale;

  @override
  Future<LocaleState> build() async {
    return LocaleState(locale: initialLocale);
  }

  @override
  Future<void> setLocale(Locale nextLocale) async {
    state = AsyncValue.data(LocaleState(locale: nextLocale));
  }
}

Widget _buildHarness(Locale initialLocale) {
  return ProviderScope(
    overrides: [
      localeProvider.overrideWith(() => _TestLocaleNotifier(initialLocale)),
    ],
    child: MaterialApp(
      locale: initialLocale,
      theme: AppTheme.lightTheme(initialLocale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const LanguageScreen(),
    ),
  );
}

void main() {
  testWidgets('language cards show names in the selected locale', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHarness(const Locale('en', 'IN')));
    await tester.pump();

    expect(find.text('Hindi'), findsOneWidget);
    expect(find.text('Tamil'), findsOneWidget);

    await tester.tap(find.text('हिन्दी'));
    await tester.pump();

    expect(find.text('अंग्रेज़ी'), findsOneWidget);
    expect(find.text('तमिल'), findsOneWidget);
  });
}
