import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/features/create_post/presentation/screens/video_preview_screen.dart';

import '../../../../helpers/fake_video_player_platform.dart';

Future<File> _createTempVideoFile(String name) async {
  final dir = await Directory.systemTemp.createTemp('video-preview-$name');
  final file = File('${dir.path}/$name.mp4');
  await file.writeAsBytes(Uint8List.fromList(<int>[0, 1, 2, 3]));
  return file;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final shutdownCoordinator = AppShutdownCoordinator.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  test(
    'create-post preview autoplays the local file with native video_player',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform();
      VideoPlayerPlatform.instance = fakePlatform;
      addTearDown(() => VideoPlayerPlatform.instance = originalPlatform);

      final file = await _createTempVideoFile('exported');
      final controller = await openCreatePostPreviewController(file);

      expect(fakePlatform.calls, contains('createWithOptions'));
      expect(fakePlatform.calls, contains('play'));
      expect(fakePlatform.calls, contains('setLooping'));
      expect(fakePlatform.calls, contains('setMixWithOthers'));
      expect(fakePlatform.lastMixWithOthers, isTrue);

      await controller.dispose();
    },
  );

  test(
    'create-post preview aborts initialization cleanly during shutdown',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform(
        initializationDelay: const Duration(milliseconds: 60),
      );
      VideoPlayerPlatform.instance = fakePlatform;
      addTearDown(() => VideoPlayerPlatform.instance = originalPlatform);

      final file = await _createTempVideoFile('shutdown-preview');
      final openFuture = openCreatePostPreviewController(file);

      await Future<void>.delayed(const Duration(milliseconds: 10));
      await shutdownCoordinator.beginExit(
        beforeExit: () async {},
        exitApp: () async {},
      );

      await expectLater(
        openFuture,
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'Video preview cancelled during app shutdown',
          ),
        ),
      );
      expect(fakePlatform.calls, contains('createWithOptions'));
      expect(fakePlatform.calls, contains('dispose'));
      expect(fakePlatform.calls, isNot(contains('play')));
    },
  );
}
