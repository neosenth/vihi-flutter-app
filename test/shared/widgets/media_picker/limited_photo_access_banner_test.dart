import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/widgets/media_picker/limited_photo_access_banner.dart';

void main() {
  testWidgets('limited photo access banner exposes add-more action', (
    tester,
  ) async {
    var addMoreTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: LimitedPhotoAccessBanner(onAddMore: () => addMoreTapped = true),
        ),
      ),
    );

    expect(find.text('Selected media only'), findsOneWidget);
    expect(find.text('Add more'), findsOneWidget);
    expect(find.text('Allow all photos'), findsNothing);

    await tester.tap(find.text('Add more'));
    await tester.pump();
    expect(addMoreTapped, isTrue);
  });
}
