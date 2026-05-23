import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/constants/app_colors.dart';
import 'package:vihi/shared/widgets/permission/permission_primer_dialog.dart';
import 'package:vihi/shared/widgets/vihi_button.dart';

void main() {
  testWidgets(
    'PermissionPrimerDialog keeps the primary CTA visible at large text scale',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              textScaler: TextScaler.linear(2),
            ),
            child: const Scaffold(
              body: Center(
                child: PermissionPrimerDialog(
                  config: PermissionPrimerDialogConfig(
                    title: 'Voice Access',
                    message:
                        'ViHi uses your microphone when you record voiceovers or videos with sound.',
                    confirmLabel: 'Continue',
                    footer:
                        'PRIVACY FIRST: AUDIO IS ONLY CAPTURED WHEN YOU CHOOSE TO RECORD.',
                    icon: Icons.mic,
                    variant: PermissionPrimerVariant.spotlight,
                    accentColor: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Allow Access'), findsNothing);
      expect(find.text('Not Now'), findsNothing);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(VihiButton), findsOneWidget);

      final dialog = tester.widget<Dialog>(find.byType(Dialog));
      expect(dialog.backgroundColor, AppColors.surface);

      final dialogRect = tester.getRect(find.byType(Dialog));
      final primaryButtonRect = tester.getRect(
        find.widgetWithText(ElevatedButton, 'Continue'),
      );
      expect(primaryButtonRect.bottom, lessThanOrEqualTo(dialogRect.bottom));
    },
  );
}
