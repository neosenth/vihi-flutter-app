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

  testWidgets('keeps the selected mode centered above the indicator', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWidget(
        CameraModeSelector(
          photoLabel: 'PHOTO',
          videoLabel: 'VIDEO',
          isPhotoMode: false,
          enabled: true,
          onPhotoTap: () {},
          onVideoTap: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final selectorCenter = tester.getCenter(find.byType(CameraModeSelector));
    final videoCenter = tester.getCenter(
      find.byKey(const Key('camera-mode-video')),
    );
    final photoCenter = tester.getCenter(
      find.byKey(const Key('camera-mode-photo')),
    );

    expect((videoCenter.dx - selectorCenter.dx).abs(), lessThan(1));
    expect(photoCenter.dx, lessThan(videoCenter.dx));
  });

  testWidgets('keeps labels on a single line', (tester) async {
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

    expect(tester.getSize(find.text('PHOTO')).height, lessThan(24));
    expect(tester.getSize(find.text('VIDEO')).height, lessThan(24));
  });

  testWidgets('switches to video when swiped left from photo mode', (
    tester,
  ) async {
    var videoTaps = 0;

    await tester.pumpWidget(
      wrapWidget(
        CameraModeSelector(
          photoLabel: 'PHOTO',
          videoLabel: 'VIDEO',
          isPhotoMode: true,
          enabled: true,
          onPhotoTap: () {},
          onVideoTap: () => videoTaps++,
        ),
      ),
    );

    await tester.drag(find.byType(CameraModeSelector), const Offset(-70, 0));
    await tester.pumpAndSettle();

    expect(videoTaps, 1);
  });

  testWidgets('switches to photo when swiped right from video mode', (
    tester,
  ) async {
    var photoTaps = 0;

    await tester.pumpWidget(
      wrapWidget(
        CameraModeSelector(
          photoLabel: 'PHOTO',
          videoLabel: 'VIDEO',
          isPhotoMode: false,
          enabled: true,
          onPhotoTap: () => photoTaps++,
          onVideoTap: () {},
        ),
      ),
    );

    await tester.drag(find.byType(CameraModeSelector), const Offset(70, 0));
    await tester.pumpAndSettle();

    expect(photoTaps, 1);
  });

  testWidgets('snaps back without switching after a short swipe', (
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

    await tester.drag(find.byType(CameraModeSelector), const Offset(-24, 0));
    await tester.pumpAndSettle();

    expect(photoTaps, 0);
    expect(videoTaps, 0);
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
