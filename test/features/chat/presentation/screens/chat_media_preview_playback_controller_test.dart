import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/features/chat/presentation/screens/chat_media_preview_screen.dart';

import '../../../../helpers/fake_video_player_platform.dart';

Future<File> _createTempVideoFile(String name) async {
  final dir = await Directory.systemTemp.createTemp('chat-preview-$name');
  final file = File('${dir.path}/$name.mp4');
  await file.writeAsBytes(Uint8List.fromList(<int>[0, 1, 2, 3]));
  return file;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final shutdownCoordinator = AppShutdownCoordinator.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  test('chat preview keeps a single active native controller', () async {
    final originalPlatform = VideoPlayerPlatform.instance;
    final fakePlatform = FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = fakePlatform;
    addTearDown(() => VideoPlayerPlatform.instance = originalPlatform);

    final playbackController = ChatMediaPreviewPlaybackController();
    final firstVideo = await _createTempVideoFile('first');
    final secondVideo = await _createTempVideoFile('second');

    await playbackController.openLocalVideo(firstVideo, 0);

    expect(fakePlatform.calls, contains('createWithOptions'));
    expect(fakePlatform.calls, contains('play'));
    expect(fakePlatform.calls, contains('setLooping'));
    expect(fakePlatform.lastMixWithOthers, isTrue);
    expect(playbackController.activeControllerPageIndex, 0);
    final firstActiveController = playbackController.activeController;

    await playbackController.openLocalVideo(secondVideo, 1);

    expect(
      fakePlatform.calls.where((call) => call == 'createWithOptions').length,
      2,
    );
    expect(fakePlatform.calls, contains('dispose'));
    expect(playbackController.activeControllerPageIndex, 1);
    expect(
      playbackController.activeController,
      isNot(same(firstActiveController)),
    );

    await playbackController.disposeActiveController();
  });

  test(
    'chat preview cancels in-flight initialization during shutdown',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform(
        initializationDelay: const Duration(milliseconds: 60),
      );
      VideoPlayerPlatform.instance = fakePlatform;
      addTearDown(() => VideoPlayerPlatform.instance = originalPlatform);

      final playbackController = ChatMediaPreviewPlaybackController();
      final file = await _createTempVideoFile('shutdown');

      final openFuture = playbackController.openLocalVideo(file, 0);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await shutdownCoordinator.beginExit(
        beforeExit: () async {},
        exitApp: () async {},
      );
      await openFuture;

      expect(playbackController.activeController, isNull);
      expect(playbackController.activeControllerPageIndex, isNull);
      expect(fakePlatform.calls, contains('createWithOptions'));
      expect(fakePlatform.calls, contains('dispose'));
      expect(fakePlatform.calls, isNot(contains('play')));
    },
  );
}
