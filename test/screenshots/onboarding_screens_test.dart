// Pivot-audit screenshots: onboarding / hire-confirm screens.
// These render with theme + l10n only (no backend), so they are reliable wins.
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/screens/confirm_hiring_screen.dart';

import '_harness.dart';

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('07 hire confirm', (tester) async {
    await captureScreen(
      tester,
      name: '07_hire_confirm',
      child: const ConfirmHiringScreen(
        proName: 'Aarav Sharma',
        isProvider: true,
      ),
    );
  });
}
