import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/create_post/presentation/widgets/create_post_dialog.dart';
import 'package:vihi/l10n/app_localizations.dart';

Widget _harness(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('create post dialog keeps the choice layout compact', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_harness(const CreatePostDialog()));
    await tester.pumpAndSettle();

    expect(find.text('Share a video'), findsOneWidget);
    expect(find.text('Post a task'), findsOneWidget);
    expect(find.text('Help me choose'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    expect(tester.takeException(), isNull);

    final dialogRect = tester.getRect(find.byType(Dialog));
    expect(dialogRect.width, lessThanOrEqualTo(320));
  });

  testWidgets('help me choose dialog explains both choices with examples', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_harness(const CreatePostDialog()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Help me choose'));
    await tester.tap(find.text('Help me choose'));
    await tester.pumpAndSettle();

    expect(find.text('Which one should I choose?'), findsOneWidget);
    expect(find.text('Examples'), findsNWidgets(2));
    expect(find.textContaining('quick repair tip'), findsOneWidget);
    expect(find.textContaining('AC not cooling'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
