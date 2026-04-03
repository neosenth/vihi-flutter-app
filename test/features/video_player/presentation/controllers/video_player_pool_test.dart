import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/controllers/video_player_pool.dart';

import '../../../../helpers/fake_video_player_platform.dart';

Future<File> _createTempVideoFile(String name) async {
  final dir = await Directory.systemTemp.createTemp('video-pool-$name');
  final file = File('${dir.path}/$name.mp4');
  await file.writeAsBytes(Uint8List.fromList(<int>[0, 1, 2, 3]));
  return file;
}

Future<void> _waitUntil(bool Function() condition) async {
  for (var i = 0; i < 100; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('timed out waiting for video player pool state');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final shutdownCoordinator = AppShutdownCoordinator.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  test(
    'pool only exposes a controller for the active owner and matching video',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform();
      VideoPlayerPlatform.instance = fakePlatform;
      addTearDown(() => VideoPlayerPlatform.instance = originalPlatform);

      final pool = VideoPlayerPool();
      addTearDown(pool.dispose);

      final feedFile = await _createTempVideoFile('feed');
      final profileFile = await _createTempVideoFile('profile');
      final feedVideo = FeedContent(
        id: 'feed-video',
        localFilePath: feedFile.path,
        isResolved: true,
      );
      final profileVideo = FeedContent(
        id: 'profile-video',
        localFilePath: profileFile.path,
        isResolved: true,
      );

      expect(pool.acquireOwner('feed'), isTrue);
      pool.assign(<FeedContent>[feedVideo], 0, ownerId: 'feed');

      await _waitUntil(() {
        final value = pool.getControllerValueForPageIndex(
          0,
          expectedVideo: feedVideo,
          ownerId: 'feed',
        );
        return value?.isInitialized ?? false;
      });

      expect(fakePlatform.lastMixWithOthers, isTrue);

      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: feedVideo,
          ownerId: 'feed',
        ),
        isNotNull,
      );
      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: profileVideo,
          ownerId: 'profile',
        ),
        isNull,
      );

      expect(pool.acquireOwner('profile'), isTrue);
      pool.assign(<FeedContent>[profileVideo], 0, ownerId: 'profile');

      await _waitUntil(() {
        final value = pool.getControllerValueForPageIndex(
          0,
          expectedVideo: profileVideo,
          ownerId: 'profile',
        );
        return value?.isInitialized ?? false;
      });

      expect(pool.activeOwnerId, 'profile');
      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: profileVideo,
          ownerId: 'profile',
        ),
        isNotNull,
      );
      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: feedVideo,
          ownerId: 'profile',
        ),
        isNull,
      );
      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: profileVideo,
          ownerId: 'feed',
        ),
        isNull,
      );

      await pool.reset();
      expect(pool.activeOwnerId, isNull);
      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: profileVideo,
          ownerId: 'profile',
        ),
        isNull,
      );
      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: feedVideo,
          ownerId: 'feed',
        ),
        isNull,
      );

      expect(pool.acquireOwner('feed'), isTrue);
      pool.assign(<FeedContent>[feedVideo], 0, ownerId: 'feed');
      await _waitUntil(() {
        final value = pool.getControllerValueForPageIndex(
          0,
          expectedVideo: feedVideo,
          ownerId: 'feed',
        );
        return value?.isInitialized ?? false;
      });
      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: feedVideo,
          ownerId: 'feed',
        ),
        isNotNull,
      );
    },
  );

  test(
    'pool shutdown prevents late playback and ignores new mutations',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform(
        initializationDelay: const Duration(milliseconds: 60),
      );
      VideoPlayerPlatform.instance = fakePlatform;
      addTearDown(() => VideoPlayerPlatform.instance = originalPlatform);

      final pool = VideoPlayerPool();
      addTearDown(pool.dispose);

      final feedFile = await _createTempVideoFile('shutdown');
      final feedVideo = FeedContent(
        id: 'shutdown-video',
        localFilePath: feedFile.path,
        isResolved: true,
      );

      expect(pool.acquireOwner('feed'), isTrue);
      pool.assign(<FeedContent>[feedVideo], 0, ownerId: 'feed');

      await Future<void>.delayed(const Duration(milliseconds: 10));
      await shutdownCoordinator.beginExit(
        beforeExit: () async {},
        exitApp: () async {},
      );

      await _waitUntil(
        () => fakePlatform.calls.where((call) => call == 'dispose').length == 1,
      );
      expect(fakePlatform.calls, isNot(contains('play')));

      await pool.shutdown();

      final createCallsBefore = fakePlatform.calls
          .where((call) => call == 'createWithOptions')
          .length;
      final playCallsBefore = fakePlatform.calls
          .where((call) => call == 'play')
          .length;

      pool.assign(<FeedContent>[feedVideo], 0, ownerId: 'feed');
      pool.playCurrent(ownerId: 'feed');

      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(
        fakePlatform.calls.where((call) => call == 'createWithOptions').length,
        createCallsBefore,
      );
      expect(
        fakePlatform.calls.where((call) => call == 'play').length,
        playCallsBefore,
      );
      expect(
        pool.getControllerForPageIndex(
          0,
          expectedVideo: feedVideo,
          ownerId: 'feed',
        ),
        isNull,
      );
    },
  );

  test(
    'pool shutdown pauses initialized controllers before disposing them',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform();
      VideoPlayerPlatform.instance = fakePlatform;
      addTearDown(() => VideoPlayerPlatform.instance = originalPlatform);

      final pool = VideoPlayerPool();
      addTearDown(pool.dispose);

      final feedFile = await _createTempVideoFile('pause-before-dispose');
      final feedVideo = FeedContent(
        id: 'pause-before-dispose-video',
        localFilePath: feedFile.path,
        isResolved: true,
      );

      expect(pool.acquireOwner('feed'), isTrue);
      pool.assign(<FeedContent>[feedVideo], 0, ownerId: 'feed');

      await _waitUntil(() {
        final value = pool.getControllerValueForPageIndex(
          0,
          expectedVideo: feedVideo,
          ownerId: 'feed',
        );
        return value?.isInitialized ?? false;
      });

      await pool.shutdown();

      await _waitUntil(
        () => fakePlatform.calls.where((call) => call == 'dispose').length == 1,
      );

      final pauseIndex = fakePlatform.calls.indexOf('pause');
      final disposeIndex = fakePlatform.calls.indexOf('dispose');

      expect(pauseIndex, isNonNegative);
      expect(disposeIndex, greaterThan(pauseIndex));
    },
  );
}
