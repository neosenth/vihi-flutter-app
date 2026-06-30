// Renders the Spotlight opening scene to PNG so the design port can be eyeballed
// without a backend. Captured a little after the 3s intro completes, so the
// sparkle + ViHi wordmark + tagline are visible and the spotlight has drifted.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/auth/presentation/widgets/spotlight_opening_scene.dart';

import '_harness.dart';

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('spotlight_opening scene (revealed, as the splash ships it)', (
    tester,
  ) async {
    await captureScreen(
      tester,
      name: 'spotlight_opening',
      // Production config: starts fully revealed; let the light drift a little.
      settle: const Duration(milliseconds: 1500),
      child: const Scaffold(
        backgroundColor: Color(0xFF0A0805),
        body: SpotlightOpeningScene(animateIntro: false),
      ),
    );
  });

  testWidgets('spotlight_opening scene (animated intro)', (tester) async {
    await captureScreen(
      tester,
      name: 'spotlight_opening_intro',
      // Default intro: let the one-shot reveal finish (3s) before capture.
      settle: const Duration(milliseconds: 3600),
      child: const Scaffold(
        backgroundColor: Color(0xFF0A0805),
        body: SpotlightOpeningScene(),
      ),
    );
  });
}
