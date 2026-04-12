import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_player/presentation/widgets/playback_bottom_sheet_actions.dart';
import 'package:vihi/shared/widgets/vihi_pressable.dart';

Widget _harness(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  testWidgets(
    'PlaybackBottomSheetActionTile uses ripple pressable and handles taps',
    (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        _harness(
          PlaybackBottomSheetActionTile(
            icon: Icons.edit_outlined,
            label: 'Edit Post',
            color: Colors.white,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.byType(VihiPressable), findsOneWidget);

      await tester.tap(find.text('Edit Post'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    },
  );

  testWidgets(
    'PlaybackBottomSheetAppButton uses ripple pressable and handles taps',
    (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        _harness(
          PlaybackBottomSheetAppButton(
            icon: Icons.link,
            label: 'Copy link',
            color: Colors.black,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.byType(VihiPressable), findsOneWidget);

      await tester.tap(find.text('Copy link'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    },
  );

  testWidgets('PlaybackOwnerActionsSection hides unavailable owner actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        PlaybackOwnerActionsSection(
          editLabel: 'Edit Post',
          deleteLabel: 'Delete',
          onDelete: () {},
        ),
      ),
    );

    expect(find.text('Edit Post'), findsNothing);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.byType(VihiPressable), findsOneWidget);
  });
}
