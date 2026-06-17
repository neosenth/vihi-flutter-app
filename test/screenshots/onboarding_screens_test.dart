// Pivot-audit screenshots: onboarding / role-select / hire-confirm screens.
// These render with theme + l10n only (no backend), so they are reliable wins.
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/screens/confirm_hiring_screen.dart';
import 'package:vihi/features/first_use_assistance/presentation/screens/first_use_choice_screen.dart';
import 'package:vihi/features/first_use_assistance/presentation/screens/first_use_client_intro_screen.dart';
import 'package:vihi/features/first_use_assistance/presentation/screens/first_use_pro_intro_screen.dart';

import '_harness.dart';

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('01 onboarding role select', (tester) async {
    await captureScreen(
      tester,
      name: '01_onboarding_role_select',
      child: const FirstUseChoiceScreen(),
    );
  });

  testWidgets('01b first-use client intro', (tester) async {
    await captureScreen(
      tester,
      name: '01b_first_use_client_intro',
      child: const FirstUseClientIntroScreen(),
    );
  });

  testWidgets('01c first-use pro intro', (tester) async {
    await captureScreen(
      tester,
      name: '01c_first_use_pro_intro',
      child: const FirstUseProIntroScreen(),
    );
  });

  testWidgets('07 hire confirm', (tester) async {
    await captureScreen(
      tester,
      name: '07_hire_confirm',
      child: const ConfirmHiringScreen(
        engineerName: 'Aarav Sharma',
        isGigSeeker: true,
      ),
    );
  });
}
