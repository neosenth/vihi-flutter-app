import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../../../helpers/fake_video_player_platform.dart';

Future<File> _createTempVideoFile() async {
  final dir = await Directory.systemTemp.createTemp('video-player-smoke');
  final file = File('${dir.path}/smoke.mp4');
  await file.writeAsBytes(Uint8List.fromList(<int>[0, 1, 2, 3]));
  return file;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'video_player controller initializes and plays with the fake platform',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform();
      VideoPlayerPlatform.instance = fakePlatform;
      addTearDown(() => VideoPlayerPlatform.instance = originalPlatform);

      final file = await _createTempVideoFile();
      final controller = VideoPlayerController.file(
        file,
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: false,
          allowBackgroundPlayback: false,
        ),
      );

      await controller.initialize().timeout(const Duration(seconds: 2));
      await controller.play().timeout(const Duration(seconds: 2));
      await controller.dispose().timeout(const Duration(seconds: 2));

      expect(fakePlatform.calls, contains('createWithOptions'));
      expect(fakePlatform.calls, contains('play'));
      expect(fakePlatform.calls, contains('dispose'));
    },
  );
}
