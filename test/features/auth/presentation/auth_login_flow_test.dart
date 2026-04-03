import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/l10n/locale_provider.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/auth/presentation/providers/auth_phone_country_provider.dart';
import 'package:vihi/features/auth/presentation/screens/language_screen.dart';
import 'package:vihi/features/auth/presentation/screens/otp_screen.dart';
import 'package:vihi/features/auth/presentation/screens/phone_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi/shared/widgets/vihi_phone_field.dart';

class _StaticLocaleNotifier extends LocaleNotifier {
  _StaticLocaleNotifier(this.locale);

  final Locale locale;

  @override
  Future<LocaleState> build() async {
    return LocaleState(locale: locale);
  }

  @override
  Future<void> setLocale(Locale nextLocale) async {
    state = AsyncValue.data(LocaleState(locale: nextLocale));
  }
}

class _StaticAuthStateNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    return const AuthState(status: AuthStatus.unauthenticated);
  }
}

Widget _buildHarness(Widget child, {List overrides = const []}) {
  return ProviderScope(
    overrides: [
      localeProvider.overrideWith(
        () => _StaticLocaleNotifier(const Locale('en')),
      ),
      authStateProvider.overrideWith(() => _StaticAuthStateNotifier()),
      ...overrides,
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme(const Locale('en')),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

void main() {
  test(
    'resolveAuthInitialCountryCode uses device region and falls back to India',
    () {
      expect(
        resolveAuthInitialCountryCode(const [
          Locale.fromSubtags(languageCode: 'en', countryCode: 'US'),
        ]),
        'US',
      );

      expect(
        resolveAuthInitialCountryCode(const [
          Locale('en'),
          Locale.fromSubtags(languageCode: 'en', countryCode: 'ZZ'),
        ]),
        'IN',
      );
    },
  );

  testWidgets(
    'VihiPhoneField validates range-length countries and builds E.164',
    (tester) async {
      VihiPhoneFieldValue? latestValue;

      await tester.pumpWidget(
        _buildHarness(
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: VihiPhoneField(
                initialCountryCode: 'CN',
                onChanged: (value) => latestValue = value,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Enter 11-12 digits'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '1234567890');
      await tester.pump();
      expect(latestValue, isNotNull);
      expect(latestValue!.isValid, isFalse);

      await tester.enterText(find.byType(TextFormField), '12345678901');
      await tester.pump();
      expect(latestValue!.isValid, isTrue);
      expect(latestValue!.e164, '+8612345678901');
    },
  );

  testWidgets(
    'PhoneScreen enables Continue only for a valid Indian mobile number',
    (tester) async {
      await tester.pumpWidget(
        _buildHarness(
          const PhoneScreen(),
          overrides: [
            authInitialCountryCodeProvider.overrideWith((ref) => 'IN'),
          ],
        ),
      );
      await tester.pump();

      final continueButton = find.widgetWithText(ElevatedButton, 'Continue');
      expect(find.text('Enter 10 digits'), findsNothing);
      expect(tester.widget<ElevatedButton>(continueButton).onPressed, isNull);

      await tester.enterText(find.byType(TextFormField).first, '123456');
      await tester.pump();
      expect(tester.widget<ElevatedButton>(continueButton).onPressed, isNull);

      await tester.enterText(find.byType(TextFormField).first, '9876543210');
      await tester.pump();
      expect(
        tester.widget<ElevatedButton>(continueButton).onPressed,
        isNotNull,
      );
    },
  );

  testWidgets(
    'PhoneScreen hides the illustration when the keyboard opens and keeps Continue above social login',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.view.resetViewInsets();
      });

      await tester.pumpWidget(
        _buildHarness(
          const PhoneScreen(),
          overrides: [
            authInitialCountryCodeProvider.overrideWith((ref) => 'IN'),
          ],
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final continueButton = find.widgetWithText(ElevatedButton, 'Continue');
      final googleButton = find.text('Sign with Google');
      expect(
        tester.getTopLeft(continueButton).dy,
        lessThan(tester.getTopLeft(googleButton).dy),
      );

      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pump();

      final phoneIllustration = find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/auth/phone_illustration.png',
      );

      expect(phoneIllustration, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Language and OTP screens stay responsive on compact screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildHarness(const LanguageScreen()));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _buildHarness(const OtpScreen(phoneNumber: '+919876543210')),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
