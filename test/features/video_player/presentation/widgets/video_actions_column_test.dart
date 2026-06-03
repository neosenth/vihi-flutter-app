import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/widgets/video_actions_column.dart';

Widget _harness(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  testWidgets('action icons use a path shadow without duplicate icons', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const ColoredBox(
          color: Colors.black,
          child: VideoActionsColumn(
            video: FeedContent(id: 'video-1', likeCount: 1),
          ),
        ),
      ),
    );

    final heartIcon = tester.widget<Icon>(find.byIcon(Iconsax.heart_copy));
    expect(heartIcon.shadows, isNull);
    expect(find.byIcon(Iconsax.heart_copy), findsOneWidget);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.byIcon(Iconsax.heart_copy),
          matching: find.byType(Stack),
        ),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );

    final likeCount = tester.widget<Text>(find.text('1'));
    expect(
      likeCount.style?.shadows?.map((shadow) => shadow.offset),
      everyElement(equals(Offset.zero)),
    );
  });
}
