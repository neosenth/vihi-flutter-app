import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/shared/widgets/vihi_pressable.dart';

void main() {
  testWidgets('VihiPressable exposes semantics and handles taps', (
    tester,
  ) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VihiPressable(
            semanticLabel: 'Open profile',
            onTap: () => taps++,
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: const Text('Profile'),
          ),
        ),
      ),
    );

    expect(find.byType(InkWell), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Open profile' &&
            widget.properties.button == true,
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });

  testWidgets('VihiPressable disables callbacks when no handler is provided', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VihiPressable(
            semanticLabel: 'Disabled item',
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            child: const SizedBox(width: 80, height: 40),
          ),
        ),
      ),
    );

    final inkWell = tester.widget<InkWell>(find.byType(InkWell));
    expect(inkWell.onTap, isNull);
  });

  testWidgets('VihiIconPressable applies inverse-tone ripple styling', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VihiIconPressable(
            onTap: () {},
            size: 44,
            tone: VihiPressableTone.inverse,
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );

    final inkWell = tester.widget<InkWell>(find.byType(InkWell));
    expect(
      inkWell.overlayColor?.resolve({WidgetState.pressed}),
      Colors.white.withValues(alpha: 0.14),
    );
  });

  testWidgets('VihiIconPressable can expand child to the full tap target', (
    tester,
  ) async {
    final childKey = UniqueKey();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VihiIconPressable(
            onTap: () {},
            size: 44,
            expandChild: true,
            child: Container(key: childKey),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(childKey)), const Size(44, 44));
  });

  testWidgets('VihiPressable leaves child content unclipped by default', (
    tester,
  ) async {
    final overflowKey = UniqueKey();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: VihiIconPressable(
              onTap: () {},
              size: 40,
              expandChild: true,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const SizedBox.expand(),
                  Positioned(
                    top: 2,
                    right: -6,
                    child: SizedBox(key: overflowKey, width: 16, height: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final inkRect = tester.getRect(find.byType(Ink).first);
    final overflowRect = tester.getRect(find.byKey(overflowKey));
    final inkWell = tester.widget<InkWell>(find.byType(InkWell));

    expect(inkWell.customBorder, isA<RoundedRectangleBorder>());
    expect(
      (inkWell.customBorder! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(20),
    );
    expect(overflowRect.right, greaterThan(inkRect.right));
  });

  testWidgets('VihiPressable clips child content only when requested', (
    tester,
  ) async {
    final overflowKey = UniqueKey();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: VihiIconPressable(
              onTap: () {},
              size: 40,
              expandChild: true,
              contentClipBehavior: Clip.antiAlias,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const SizedBox.expand(),
                  Positioned(
                    top: 2,
                    right: -6,
                    child: SizedBox(key: overflowKey, width: 16, height: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final clipPathAncestors = find.ancestor(
      of: find.byKey(overflowKey),
      matching: find.byType(ClipPath),
    );

    expect(clipPathAncestors, findsAtLeastNWidgets(2));
  });
}
