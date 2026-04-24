import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/widgets/chat_safety_bottom_sheets.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

void main() {
  Future<void> pumpLocalizedWidget(
    WidgetTester tester,
    Widget Function(BuildContext context) builder,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en', 'IN'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Builder(builder: builder)),
      ),
    );
  }

  testWidgets('action sheet renders report and block actions', (tester) async {
    await pumpLocalizedWidget(
      tester,
      (context) =>
          const ChatSafetyActionSheet(allowReport: true, allowBlock: true),
    );

    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Block'), findsOneWidget);
  });

  testWidgets('report sheet toggles CTA label when also block is selected', (
    tester,
  ) async {
    await pumpLocalizedWidget(
      tester,
      (context) => ChatReportBottomSheet(
        hostContext: context,
        username: 'Anuj',
        onSubmit: (reason, details, alsoBlock) async {
          return const ChatReportSubmitOutcome.failure('Try again');
        },
      ),
    );

    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Report and block'), findsNothing);

    await tester.ensureVisible(find.text('Also block Anuj'));
    await tester.tap(find.text('Also block Anuj'));
    await tester.pumpAndSettle();

    expect(find.text('Report and block'), findsOneWidget);
  });

  testWidgets('report sheet shows thank you state after successful submit', (
    tester,
  ) async {
    await pumpLocalizedWidget(
      tester,
      (context) => ChatReportBottomSheet(
        hostContext: context,
        username: 'Anuj',
        onSubmit: (reason, details, alsoBlock) async {
          return const ChatReportSubmitOutcome.success();
        },
      ),
    );

    await tester.tap(find.text('Fake or impersonating someone'));
    await tester.pump();

    await tester.ensureVisible(find.text('Report'));
    await tester.tap(find.text('Report'));
    await tester.pump();

    expect(find.text('Report Submitted!'), findsOneWidget);
  });

  testWidgets('block sheet renders the also report option', (tester) async {
    await pumpLocalizedWidget(
      tester,
      (context) => const ChatBlockBottomSheet(username: 'Anuj'),
    );

    expect(find.text('Also report'), findsOneWidget);
    expect(
      find.text('Send a report so our team can review this account.'),
      findsOneWidget,
    );
  });

  testWidgets('report sheet passes selected proto reason to callback', (
    tester,
  ) async {
    iv1.UserReportReason? reportedReason;

    await pumpLocalizedWidget(
      tester,
      (context) => ChatReportBottomSheet(
        hostContext: context,
        username: 'Anuj',
        onSubmit: (reason, details, alsoBlock) async {
          reportedReason = reason;
          return const ChatReportSubmitOutcome.failure('Stop');
        },
      ),
    );

    await tester.tap(find.text('Suspicious activity'));
    await tester.pump();
    await tester.ensureVisible(find.text('Report'));
    await tester.tap(find.text('Report'));
    await tester.pump();

    expect(reportedReason, iv1.UserReportReason.USER_REPORT_REASON_SUSPICIOUS);
  });
}
