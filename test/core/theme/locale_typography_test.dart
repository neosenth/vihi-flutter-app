import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/constants/app_typography.dart';
import 'package:vihi/core/theme/app_theme.dart';

void main() {
  testWidgets('locale-aware theme swaps heading and body fonts at runtime', (
    tester,
  ) async {
    await tester.pumpWidget(const _LocaleAwareTypographyHarness());

    Text title = tester.widget(find.byKey(const Key('title')));
    Text body = tester.widget(find.byKey(const Key('body')));

    expect(title.style?.fontFamily, AppFontFamilies.cormorantGaramond);
    expect(body.style?.fontFamily, AppFontFamilies.hankenGrotesk);

    await tester.tap(find.byKey(const Key('switch-locale')));
    await tester.pumpAndSettle();

    title = tester.widget(find.byKey(const Key('title')));
    body = tester.widget(find.byKey(const Key('body')));

    expect(title.style?.fontFamily, AppFontFamilies.notoSansDevanagari);
    expect(body.style?.fontFamily, AppFontFamilies.notoSansDevanagari);
  });
}

class _LocaleAwareTypographyHarness extends StatefulWidget {
  const _LocaleAwareTypographyHarness();

  @override
  State<_LocaleAwareTypographyHarness> createState() =>
      _LocaleAwareTypographyHarnessState();
}

class _LocaleAwareTypographyHarnessState
    extends State<_LocaleAwareTypographyHarness> {
  Locale _locale = const Locale('en', 'IN');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale,
      supportedLocales: const [Locale('en', 'IN'), Locale('hi', 'IN')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme(_locale),
      home: Builder(
        builder: (context) => Scaffold(
          body: Column(
            children: [
              Text(
                'Heading',
                key: const Key('title'),
                style: context.appTypography.h4,
              ),
              Text(
                'Body',
                key: const Key('body'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              TextButton(
                key: const Key('switch-locale'),
                onPressed: () {
                  setState(() {
                    _locale = const Locale('hi', 'IN');
                  });
                },
                child: const Text('Switch'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
