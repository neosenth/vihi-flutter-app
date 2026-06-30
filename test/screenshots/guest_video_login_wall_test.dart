// The guest video preview-limit login wall — the bottom sheet a guest hits when
// they reach the last allowed Take or tap an interaction in the swipeable
// player. Captured at the root overlay via captureModal (it's a show… helper).
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/presentation/screens/guest_takes_player_screen.dart';

import '_harness.dart';

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('guest video login wall (preview limit / interaction)', (
    tester,
  ) async {
    await captureModal(
      tester,
      name: 'guest_video_login_wall',
      openModal: (context, ref) =>
          showGuestVideoLoginSheet(context, onLogin: () {}),
    );
  });
}
