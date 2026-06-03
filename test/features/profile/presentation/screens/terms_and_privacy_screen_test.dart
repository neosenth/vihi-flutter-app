import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/profile/presentation/screens/terms_and_privacy_screen.dart';

void main() {
  testWidgets('privacy policy includes DB-IP attribution', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TermsAndPrivacyScreen()));

    await tester.tap(find.widgetWithText(Tab, 'Privacy Policy'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('7. IP Geolocation Attribution'),
      500,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.text('7. IP Geolocation Attribution'), findsOneWidget);
    expect(
      find.textContaining('IP geolocation by DB-IP (https://db-ip.com).'),
      findsOneWidget,
    );
  });
}
