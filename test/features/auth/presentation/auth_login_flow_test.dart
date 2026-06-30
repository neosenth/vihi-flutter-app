import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/l10n/locale_provider.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/auth/data/services/phone_number_hint_service.dart';
import 'package:vihi/features/auth/presentation/providers/auth_provider.dart';
import 'package:vihi/features/auth/presentation/providers/auth_phone_country_provider.dart';
import 'package:vihi/features/auth/presentation/screens/otp_screen.dart';
import 'package:vihi/features/auth/presentation/screens/phone_screen.dart';
import 'package:vihi/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:vihi/features/onboarding/presentation/screens/onboarding_flow_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi/shared/widgets/vihi/vihi_pill_button.dart';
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

class _TestOnboardingNotifier extends OnboardingNotifier {
  _TestOnboardingNotifier({
    required this.onSubmit,
    required this.usernameAvailable,
  });

  final Future<bool> Function({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String username,
    dynamic imageFile,
  })
  onSubmit;
  final bool usernameAvailable;

  int submitCalls = 0;

  @override
  OnboardingState build() => const OnboardingState();

  @override
  Future<bool> checkUsername(String username) async => usernameAvailable;

  @override
  Future<bool> submitOnboarding({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String username,
    imageFile,
  }) async {
    submitCalls += 1;
    return onSubmit(
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      username: username,
      imageFile: imageFile,
    );
  }

  @override
  Future<bool> submitAccountSetup({
    required String displayName,
    required String dateOfBirth,
  }) async {
    final normalized = displayName.trim().replaceAll(RegExp(r'\s+'), ' ');
    final parts = normalized.split(' ');
    final firstName = parts.first;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    final username = normalized.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '',
    );
    submitCalls += 1;
    return onSubmit(
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      username: username,
    );
  }
}

class _FakePhoneNumberHintService implements PhoneNumberHintService {
  _FakePhoneNumberHintService(this.result);

  final PhoneNumberHintResult result;
  int requestCount = 0;

  @override
  Future<PhoneNumberHintResult> requestPhoneNumberHint() async {
    requestCount += 1;
    return result;
  }
}

class _CountingPhoneAuthNotifier extends PhoneAuthNotifier {
  int sendOtpCalls = 0;
  int verifyOtpCalls = 0;
  final verifiedCodes = <String>[];

  @override
  Future<bool> sendOtp(String phoneNumber) async {
    sendOtpCalls += 1;
    return true;
  }

  @override
  Future<bool> verifyOtp(String code) async {
    verifyOtpCalls += 1;
    verifiedCodes.add(code);
    return true;
  }
}

Widget _buildHarness(
  Widget child, {
  List overrides = const [],
  TargetPlatform phoneHintPlatform = TargetPlatform.iOS,
  PhoneNumberHintService? phoneHintService,
}) {
  return ProviderScope(
    overrides: [
      localeProvider.overrideWith(
        () => _StaticLocaleNotifier(const Locale('en', 'IN')),
      ),
      authStateProvider.overrideWith(() => _StaticAuthStateNotifier()),
      phoneNumberHintPlatformProvider.overrideWith((ref) => phoneHintPlatform),
      phoneNumberHintServiceProvider.overrideWith(
        (ref) =>
            phoneHintService ??
            _FakePhoneNumberHintService(
              const PhoneNumberHintResult(
                status: PhoneNumberHintStatus.unsupported,
              ),
            ),
      ),
      ...overrides,
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme(const Locale('en', 'IN')),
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
          Locale('en', 'IN'),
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

  test('parsePhoneNumberForVihiField parses valid E.164 Indian numbers', () {
    final parsed = parsePhoneNumberForVihiField('+919876543210');

    expect(parsed, isNotNull);
    expect(parsed!.country.code, 'IN');
    expect(parsed.nationalNumber, '9876543210');
    expect(parsed.e164, '+919876543210');
  });

  test('parsePhoneNumberForVihiField rejects invalid phone hints', () {
    expect(parsePhoneNumberForVihiField('9876543210'), isNull);
    expect(parsePhoneNumberForVihiField('+919876'), isNull);
    expect(parsePhoneNumberForVihiField('+9999876543210'), isNull);
  });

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

      final continueButton = find.widgetWithText(VihiPillButton, 'Continue');
      expect(find.text('Enter 10 digits'), findsNothing);
      expect(tester.widget<VihiPillButton>(continueButton).onPressed, isNull);

      await tester.enterText(find.byType(TextFormField).first, '123456');
      await tester.pump();
      expect(tester.widget<VihiPillButton>(continueButton).onPressed, isNull);

      await tester.enterText(find.byType(TextFormField).first, '9876543210');
      await tester.pump();
      expect(
        tester.widget<VihiPillButton>(continueButton).onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('PhoneScreen fills selected Android SIM phone hint', (
    tester,
  ) async {
    final hintService = _FakePhoneNumberHintService(
      const PhoneNumberHintResult(
        status: PhoneNumberHintStatus.selected,
        phoneNumber: '+919876543210',
      ),
    );

    await tester.pumpWidget(
      _buildHarness(
        const PhoneScreen(),
        phoneHintPlatform: TargetPlatform.android,
        phoneHintService: hintService,
        overrides: [authInitialCountryCodeProvider.overrideWith((ref) => 'IN')],
      ),
    );
    await tester.pump();
    await tester.pump();

    final phoneField = tester.widget<TextFormField>(
      find.byType(TextFormField).first,
    );
    expect(hintService.requestCount, 1);
    expect(phoneField.controller?.text, '9876543210');
    final continueButton = find.widgetWithText(VihiPillButton, 'Continue');
    expect(continueButton, findsOneWidget);
    expect(tester.widget<VihiPillButton>(continueButton).onPressed, isNotNull);
  });

  testWidgets('PhoneScreen keeps manual entry after cancelled phone hint', (
    tester,
  ) async {
    final hintService = _FakePhoneNumberHintService(
      const PhoneNumberHintResult(status: PhoneNumberHintStatus.cancelled),
    );

    await tester.pumpWidget(
      _buildHarness(
        const PhoneScreen(),
        phoneHintPlatform: TargetPlatform.android,
        phoneHintService: hintService,
        overrides: [authInitialCountryCodeProvider.overrideWith((ref) => 'IN')],
      ),
    );
    await tester.pump();
    await tester.pump();

    final phoneField = tester.widget<TextFormField>(
      find.byType(TextFormField).first,
    );
    expect(hintService.requestCount, 1);
    expect(phoneField.controller?.text, isEmpty);
    expect(find.text('Use SIM number'), findsNothing);
  });

  testWidgets('PhoneScreen does not show SIM action or prompt on iOS', (
    tester,
  ) async {
    final hintService = _FakePhoneNumberHintService(
      const PhoneNumberHintResult(
        status: PhoneNumberHintStatus.selected,
        phoneNumber: '+919876543210',
      ),
    );

    await tester.pumpWidget(
      _buildHarness(
        const PhoneScreen(),
        phoneHintPlatform: TargetPlatform.iOS,
        phoneHintService: hintService,
        overrides: [authInitialCountryCodeProvider.overrideWith((ref) => 'IN')],
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(hintService.requestCount, 0);
    expect(find.text('Use SIM number'), findsNothing);
  });

  testWidgets('PhoneScreen does not show SIM action on Android', (
    tester,
  ) async {
    final hintService = _FakePhoneNumberHintService(
      const PhoneNumberHintResult(status: PhoneNumberHintStatus.unavailable),
    );

    await tester.pumpWidget(
      _buildHarness(
        const PhoneScreen(),
        phoneHintPlatform: TargetPlatform.android,
        phoneHintService: hintService,
        overrides: [authInitialCountryCodeProvider.overrideWith((ref) => 'IN')],
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(hintService.requestCount, 1);
    expect(find.text('Use SIM number'), findsNothing);
    expect(find.text('Checking SIM number...'), findsNothing);
  });

  testWidgets('PhoneScreen selected phone hint does not auto-send OTP', (
    tester,
  ) async {
    final hintService = _FakePhoneNumberHintService(
      const PhoneNumberHintResult(
        status: PhoneNumberHintStatus.selected,
        phoneNumber: '+919876543210',
      ),
    );
    final phoneAuthNotifier = _CountingPhoneAuthNotifier();

    await tester.pumpWidget(
      _buildHarness(
        const PhoneScreen(),
        phoneHintPlatform: TargetPlatform.android,
        phoneHintService: hintService,
        overrides: [
          authInitialCountryCodeProvider.overrideWith((ref) => 'IN'),
          phoneAuthProvider.overrideWith(() => phoneAuthNotifier),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(hintService.requestCount, 1);
    expect(phoneAuthNotifier.sendOtpCalls, 0);
  });

  testWidgets('PhoneScreen collapses the hero when the keyboard opens', (
    tester,
  ) async {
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
        overrides: [authInitialCountryCodeProvider.overrideWith((ref) => 'IN')],
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    final continueButton = find.widgetWithText(VihiPillButton, 'Continue');
    expect(continueButton, findsOneWidget);

    final heroImage = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/opening/wall_04.webp',
    );
    // Hero is visible before the keyboard opens...
    expect(heroImage, findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pump();

    // ...and collapses (hidden) once the keyboard is up so the form has room.
    expect(heroImage, findsNothing);
    expect(continueButton, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Phone and OTP screens stay responsive on compact screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildHarness(const PhoneScreen()));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _buildHarness(const OtpScreen(phoneNumber: '+919876543210')),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('OtpScreen auto-submits SMS autofill once per OTP value', (
    tester,
  ) async {
    final phoneAuthNotifier = _CountingPhoneAuthNotifier();

    await tester.pumpWidget(
      _buildHarness(
        const OtpScreen(phoneNumber: '+919876543210'),
        overrides: [phoneAuthProvider.overrideWith(() => phoneAuthNotifier)],
      ),
    );
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(OtpScreen)),
    );

    container.read(smsOtpAutofillProvider.notifier).setOtp('121212');
    await tester.pump();
    await tester.pump();

    container.read(smsOtpAutofillProvider.notifier).setOtp('121212');
    await tester.pump();
    await tester.pump();

    expect(phoneAuthNotifier.verifyOtpCalls, 1);
    expect(phoneAuthNotifier.verifiedCodes, ['121212']);
  });

  testWidgets(
    'OnboardingFlowScreen submit succeeds without requiring imperative router navigation',
    (tester) async {
      final onboardingNotifier = _TestOnboardingNotifier(
        usernameAvailable: true,
        onSubmit:
            ({
              required firstName,
              required lastName,
              required dateOfBirth,
              required username,
              imageFile,
            }) async {
              expect(firstName, 'Code');
              expect(lastName, 'Sark');
              expect(username, 'codesark');
              return true;
            },
      );

      await tester.pumpWidget(
        _buildHarness(
          const OnboardingFlowScreen(),
          overrides: [
            onboardingProvider.overrideWith(() => onboardingNotifier),
          ],
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, 'Code Sark');
      await tester.pump();

      // Birthday must be picked via the modal before Continue is enabled.
      await tester.ensureVisible(find.text('Select Date'));
      await tester.tap(find.text('Select Date'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VihiPillButton, 'Done'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VihiPillButton, 'Continue'));
      await tester.pumpAndSettle();

      expect(onboardingNotifier.submitCalls, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
