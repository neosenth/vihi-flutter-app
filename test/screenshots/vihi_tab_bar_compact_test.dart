// The floating nav pill in its two states: the full labelled bar (most tabs)
// and the slim icon-only bar used on the immersive Takes feed. Rendered over a
// dark backdrop to mimic full-bleed video.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/shared/widgets/vihi_primitives.dart';

import '_harness.dart';

const _tabs = [
  VihiTabItem(
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    label: 'Home',
  ),
  VihiTabItem(
    icon: Icons.play_circle_outline,
    activeIcon: Icons.play_circle_fill_rounded,
    label: 'Takes',
  ),
  VihiTabItem(
    icon: Icons.calendar_today_outlined,
    activeIcon: Icons.calendar_today_rounded,
    label: 'Bookings',
  ),
  VihiTabItem(
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
    label: 'Account',
  ),
];

Widget _demo({required bool compact, required int currentIndex}) => Scaffold(
  backgroundColor: const Color(0xFF1B1A18),
  body: Stack(
    children: [
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: VihiTabBar(
          items: _tabs,
          currentIndex: currentIndex,
          compact: compact,
          onTap: (_) {},
        ),
      ),
    ],
  ),
);

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('nav pill — full labelled (Home)', (tester) async {
    await captureScreen(
      tester,
      name: 'nav_pill_full',
      child: _demo(compact: false, currentIndex: 0),
    );
  });

  testWidgets('nav pill — slim icon-only (Takes)', (tester) async {
    await captureScreen(
      tester,
      name: 'nav_pill_compact',
      child: _demo(compact: true, currentIndex: 1),
    );
  });
}
