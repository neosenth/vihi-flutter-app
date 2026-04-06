import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/widgets/camera_mode_selector.dart';

void main() {
  Widget wrapWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: child),
      ),
    );
  }

  testWidgets('renders photo on the left and video on the right', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWidget(
        CameraModeSelector(
          photoLabel: 'PHOTO',
          videoLabel: 'VIDEO',
          isPhotoMode: true,
          enabled: true,
          onPhotoTap: () {},
          onVideoTap: () {},
        ),
      ),
    );

    final photoCenter = tester.getCenter(
      find.byKey(const Key('camera-mode-photo')),
    );
    final videoCenter = tester.getCenter(
      find.byKey(const Key('camera-mode-video')),
    );

    expect(photoCenter.dx, lessThan(videoCenter.dx));
  });

  testWidgets('forwards taps when enabled and ignores them when disabled', (
    tester,
  ) async {
    var photoTaps = 0;
    var videoTaps = 0;

    await tester.pumpWidget(
      wrapWidget(
        CameraModeSelector(
          photoLabel: 'PHOTO',
          videoLabel: 'VIDEO',
          isPhotoMode: true,
          enabled: true,
          onPhotoTap: () => photoTaps++,
          onVideoTap: () => videoTaps++,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('camera-mode-photo')));
    await tester.tap(find.byKey(const Key('camera-mode-video')));
    expect(photoTaps, 1);
    expect(videoTaps, 1);

    await tester.pumpWidget(
      wrapWidget(
        CameraModeSelector(
          photoLabel: 'PHOTO',
          videoLabel: 'VIDEO',
          isPhotoMode: true,
          enabled: false,
          onPhotoTap: () => photoTaps++,
          onVideoTap: () => videoTaps++,
        ),
      ),
    );

    await tester.tap(
      find.byKey(const Key('camera-mode-photo')),
      warnIfMissed: false,
    );
    await tester.tap(
      find.byKey(const Key('camera-mode-video')),
      warnIfMissed: false,
    );
    expect(photoTaps, 1);
    expect(videoTaps, 1);
  });
}
