import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
import 'package:vihi/features/video_player/presentation/widgets/video_player_page.dart';

void main() {
  test('video surface is shown as soon as the controller is initialized', () {
    const value = VideoPlayerValue(
      duration: Duration(seconds: 5),
      isInitialized: true,
      size: Size.zero,
    );

    expect(shouldShowVideoSurface(value), isTrue);
  });

  test('effective render size falls back when intrinsic size is not ready', () {
    const value = VideoPlayerValue(
      duration: Duration(seconds: 5),
      isInitialized: true,
      size: Size.zero,
    );

    expect(effectiveVideoRenderSize(value), const Size(1, 1));
  });

  test('startup buffering spinner stays hidden before playback begins', () {
    const value = VideoPlayerValue(
      duration: Duration(seconds: 5),
      isInitialized: true,
      isBuffering: true,
      isPlaying: false,
      position: Duration.zero,
    );

    expect(shouldShowBufferingSpinner(value), isFalse);
  });

  test(
    'startup buffering spinner stays hidden while playing if position is still zero',
    () {
      const value = VideoPlayerValue(
        duration: Duration(seconds: 5),
        isInitialized: true,
        isBuffering: true,
        isPlaying: true,
        position: Duration.zero,
      );

      expect(shouldShowBufferingSpinner(value), isFalse);
    },
  );

  test('rebuffer spinner shows once playback has already started', () {
    const value = VideoPlayerValue(
      duration: Duration(seconds: 5),
      isInitialized: true,
      isBuffering: true,
      isPlaying: true,
      position: Duration(milliseconds: 250),
    );

    expect(shouldShowBufferingSpinner(value), isTrue);
  });

  test(
    'effective render size keeps the intrinsic video size when available',
    () {
      const value = VideoPlayerValue(
        duration: Duration(seconds: 5),
        isInitialized: true,
        size: Size(1080, 1920),
      );

      expect(effectiveVideoRenderSize(value), const Size(1080, 1920));
    },
  );
}
