// Pivot-audit screenshots: pre-auth + onboarding screens. These render from
// their providers' default/idle states (no backend needed).
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/auth/presentation/screens/language_screen.dart';
import 'package:vihi/features/auth/presentation/screens/otp_screen.dart';
import 'package:vihi/features/auth/presentation/screens/phone_screen.dart';
import 'package:vihi/features/onboarding/presentation/screens/onboarding_flow_screen.dart';

import '_harness.dart';

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('00 language select', (tester) async {
    await captureScreen(
      tester,
      name: '00_language_select',
      child: const LanguageScreen(),
    );
  });

  testWidgets('00b phone login', (tester) async {
    await captureScreen(
      tester,
      name: '00b_phone_login',
      child: const PhoneScreen(),
    );
  });

  testWidgets('00c otp verify', (tester) async {
    await captureScreen(
      tester,
      name: '00c_otp_verify',
      child: const OtpScreen(phoneNumber: '+91 98765 43210'),
    );
  });

  testWidgets('00d onboarding name', (tester) async {
    await captureScreen(
      tester,
      name: '00d_onboarding_name',
      child: const OnboardingFlowScreen(),
    );
  });
}
