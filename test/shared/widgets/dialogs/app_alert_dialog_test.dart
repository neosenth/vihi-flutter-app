import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/constants/app_colors.dart';
import 'package:vihi/shared/widgets/dialogs/app_alert_dialog.dart';

void main() {
  testWidgets('AppAlertDialog keeps both actions visible on narrow layouts', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () {
                    AppAlertDialog.show(
                      context,
                      title: 'Notifications',
                      message: 'Stay updated with important activity.',
                      confirmLabel: 'Allow Notifications',
                      cancelLabel: 'Not Right Now',
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Allow Notifications'), findsOneWidget);
    expect(find.text('Not Right Now'), findsOneWidget);

    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect(dialog.backgroundColor, AppColors.background);

    final confirmButton = find.widgetWithText(
      FilledButton,
      'Allow Notifications',
    );
    final cancelButton = find.widgetWithText(TextButton, 'Not Right Now');
    expect(tester.getSize(confirmButton).height, greaterThan(0));
    expect(tester.getSize(cancelButton).height, greaterThan(0));
    expect(
      tester.getTopLeft(cancelButton).dy,
      greaterThan(tester.getBottomLeft(confirmButton).dy),
    );
    expect(tester.getSize(confirmButton).height, 48);
  });
}
