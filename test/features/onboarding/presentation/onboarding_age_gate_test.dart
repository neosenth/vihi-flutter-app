import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:vihi/features/onboarding/presentation/screens/onboarding_flow_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  testWidgets('continue stays disabled until a birthday is picked', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildHarness());
    await tester.pumpAndSettle();

    // The wheel picker is in a modal, so nothing is shown inline and the field
    // only shows a placeholder.
    expect(find.byType(CupertinoPicker), findsNothing);
    expect(find.text('Select Date'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Demo User');
    await tester.pump();

    // Name entered but no birthday picked yet -> still disabled.
    var continueButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Continue'),
    );
    expect(continueButton.onPressed, isNull);

    // Tap the field to open the modal and confirm the default (18+) date.
    await tester.tap(find.text('Select Date'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoPicker), findsNWidgets(3));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Done'));
    await tester.pumpAndSettle();

    continueButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Continue'),
    );
    expect(continueButton.onPressed, isNotNull);
  });

  testWidgets('DOB step blocks under-18 birthdays', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildHarness());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Demo User');
    await tester.pump();

    await tester.tap(find.text('Select Date'));
    await tester.pumpAndSettle();

    // Scroll the year wheel toward the current year (under 18), then confirm.
    await tester.drag(
      find.byType(CupertinoPicker).last,
      const Offset(0, 44 * 20),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Done'));
    await tester.pumpAndSettle();

    expect(find.text('You must be at least 18 to use ViHi.'), findsOneWidget);
    final continueButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Continue'),
    );
    expect(continueButton.onPressed, isNull);
  });
}

Widget _buildHarness() {
  return ProviderScope(
    overrides: [
      onboardingProvider.overrideWith(() => _DobStepOnboardingNotifier()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme(const Locale('en', 'IN')),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const OnboardingFlowScreen(),
    ),
  );
}

class _DobStepOnboardingNotifier extends OnboardingNotifier {
  @override
  OnboardingState build() {
    return const OnboardingState(
      currentStep: OnboardingStep.dateOfBirth,
      firstName: 'Demo',
      lastName: 'User',
    );
  }

  @override
  Future<bool> checkUsername(String username) async => false;
}
