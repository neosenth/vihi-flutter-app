import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:vihi/features/onboarding/presentation/screens/onboarding_flow_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  testWidgets('DOB step defaults to an accepted 18+ birthday', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildHarness());
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoPicker), findsNWidgets(3));
    expect(find.text('You must be at least 18 to use ViHi.'), findsNothing);

    var continueButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Continue'),
    );
    expect(continueButton.onPressed, isNull);

    await tester.enterText(find.byType(TextFormField).first, 'Demo User');
    await tester.pump();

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

    await tester.drag(
      find.byType(CupertinoPicker).last,
      const Offset(0, 44 * 20),
    );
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
