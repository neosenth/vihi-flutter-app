import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/first_use_assistance/presentation/widgets/first_use_coach_overlay.dart';

void main() {
  testWidgets('coach overlay renders target, copy, progress, and actions', (
    tester,
  ) async {
    final targetKey = GlobalKey(debugLabel: 'target');
    var finished = false;
    var skipped = false;

    await tester.pumpWidget(
      _buildHarness(
        targetKey: targetKey,
        overlay: FirstUseCoachOverlay(
          steps: [
            FirstUseCoachStep(
              targetKey: targetKey,
              title: 'Read captions',
              body: 'Use captions when you need language help.',
            ),
          ],
          stepLabelBuilder: (current, total) => 'Step $current of $total',
          nextLabel: 'Next',
          gotItLabel: 'Got it',
          skipLabel: 'Skip',
          onFinished: () => finished = true,
          onSkipped: () => skipped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 1'), findsOneWidget);
    expect(find.text('Read captions'), findsOneWidget);
    expect(
      find.text('Use captions when you need language help.'),
      findsOneWidget,
    );
    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.byKey(targetKey), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pump();
    expect(finished, isTrue);
    expect(skipped, isFalse);
  });

  testWidgets('coach overlay advances steps and supports skip', (tester) async {
    final firstTargetKey = GlobalKey(debugLabel: 'firstTarget');
    final secondTargetKey = GlobalKey(debugLabel: 'secondTarget');
    var skipped = false;

    await tester.pumpWidget(
      _buildHarness(
        targetKey: firstTargetKey,
        secondTargetKey: secondTargetKey,
        overlay: FirstUseCoachOverlay(
          steps: [
            FirstUseCoachStep(
              targetKey: firstTargetKey,
              title: 'First step',
              body: 'First body',
            ),
            FirstUseCoachStep(
              targetKey: secondTargetKey,
              title: 'Second step',
              body: 'Second body',
            ),
          ],
          stepLabelBuilder: (current, total) => 'Step $current of $total',
          nextLabel: 'Next',
          gotItLabel: 'Got it',
          skipLabel: 'Skip',
          onFinished: () {},
          onSkipped: () => skipped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('First step'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Second step'), findsOneWidget);
    expect(find.text('Step 2 of 2'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(skipped, isTrue);
  });

  testWidgets('coach overlay clamps the card in a narrow viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(300, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final targetKey = GlobalKey(debugLabel: 'narrowTarget');

    await tester.pumpWidget(
      _buildHarness(
        targetKey: targetKey,
        overlay: FirstUseCoachOverlay(
          steps: [
            FirstUseCoachStep(
              targetKey: targetKey,
              title: 'Understand this screen before you continue',
              body:
                  'This longer localized message should wrap cleanly inside the coach card without pushing controls off screen.',
            ),
          ],
          stepLabelBuilder: (current, total) => 'Step $current of $total',
          nextLabel: 'Next',
          gotItLabel: 'Got it',
          skipLabel: 'Skip',
          onFinished: () {},
          onSkipped: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Understand this screen before you continue'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    final cardTextRect = tester.getRect(
      find.text('Understand this screen before you continue'),
    );
    final screenRect = Offset.zero & tester.view.physicalSize;
    expect(cardTextRect.left, greaterThanOrEqualTo(0));
    expect(cardTextRect.right, lessThanOrEqualTo(screenRect.right));
  });
}

Widget _buildHarness({
  required GlobalKey targetKey,
  GlobalKey? secondTargetKey,
  required Widget overlay,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: 236,
            top: 420,
            child: SizedBox(
              key: targetKey,
              width: 48,
              height: 48,
              child: const ColoredBox(color: Colors.blue),
            ),
          ),
          if (secondTargetKey != null)
            Positioned(
              left: 24,
              top: 96,
              child: SizedBox(
                key: secondTargetKey,
                width: 48,
                height: 48,
                child: const ColoredBox(color: Colors.orange),
              ),
            ),
          overlay,
        ],
      ),
    ),
  );
}
