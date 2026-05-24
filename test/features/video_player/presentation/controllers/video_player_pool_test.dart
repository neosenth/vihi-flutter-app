import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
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

void _addPoolTearDown(
  VideoPlayerPool pool,
  VideoPlayerPlatform originalPlatform,
) {
  addTearDown(() async {
    await pool.shutdown();
    pool.dispose();
    VideoPlayerPlatform.instance = originalPlatform;
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final shutdownCoordinator = AppShutdownCoordinator.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  testWidgets('releaseOwner during widget disposal defers notifications', (
    tester,
  ) async {
    final pool = VideoPlayerPool();
    addTearDown(pool.dispose);

    expect(pool.acquireOwner('route'), isTrue);

    await tester.pumpWidget(
      AnimatedBuilder(
        animation: pool,
        builder: (context, child) =>
            _ReleaseOwnerOnDispose(pool: pool, ownerId: 'route'),
      ),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  test(
    'pool only exposes a controller for the active owner and matching video',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform();
      VideoPlayerPlatform.instance = fakePlatform;

      final pool = VideoPlayerPool();
      _addPoolTearDown(pool, originalPlatform);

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
    'replacing an active entry lets widgets detach before native player disposal',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform();
      VideoPlayerPlatform.instance = fakePlatform;

      final pool = VideoPlayerPool();
      _addPoolTearDown(pool, originalPlatform);

      final firstFile = await _createTempVideoFile('replace-first');
      final secondFile = await _createTempVideoFile('replace-second');
      final firstVideo = FeedContent(
        id: 'replace-first-video',
        localFilePath: firstFile.path,
        isResolved: true,
      );
      final secondVideo = FeedContent(
        id: 'replace-second-video',
        localFilePath: secondFile.path,
        isResolved: true,
      );

      expect(pool.acquireOwner('feed'), isTrue);
      pool.assign(<FeedContent>[firstVideo], 0, ownerId: 'feed');

      await _waitUntil(() {
        final value = pool.getControllerValueForPageIndex(
          0,
          expectedVideo: firstVideo,
          ownerId: 'feed',
        );
        return value?.isInitialized ?? false;
      });

      final oldController = pool.getControllerForPageIndex(
        0,
        expectedVideo: firstVideo,
        ownerId: 'feed',
      );
      expect(oldController, isNotNull);
      final staleController = oldController!;

      expect(
        () => fakePlatform.buildViewWithOptions(
          VideoViewOptions(playerId: staleController.playerId),
        ),
        returnsNormally,
      );

      var notifications = 0;
      void countNotification() => notifications++;

      pool.addListener(countNotification);

      final disposeCallsBefore = fakePlatform.calls
          .where((call) => call == 'dispose')
          .length;

      pool.assign(<FeedContent>[secondVideo], 0, ownerId: 'feed');

      expect(
        () => fakePlatform.buildViewWithOptions(
          VideoViewOptions(playerId: staleController.playerId),
        ),
        returnsNormally,
      );

      expect(notifications, greaterThan(0));
      expect(
        fakePlatform.calls.where((call) => call == 'dispose').length,
        disposeCallsBefore,
      );

      await _waitUntil(
        () =>
            fakePlatform.calls.where((call) => call == 'dispose').length ==
            disposeCallsBefore + 1,
      );
      pool.removeListener(countNotification);
    },
  );

  test('reset lets widgets detach before native player disposal', () async {
    final originalPlatform = VideoPlayerPlatform.instance;
    final fakePlatform = FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = fakePlatform;

    final pool = VideoPlayerPool();
    _addPoolTearDown(pool, originalPlatform);

    final feedFile = await _createTempVideoFile('reset-detach');
    final feedVideo = FeedContent(
      id: 'reset-detach-video',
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
    await _waitUntil(() => fakePlatform.calls.contains('play'));

    final staleController = pool.getControllerForPageIndex(
      0,
      expectedVideo: feedVideo,
      ownerId: 'feed',
    )!;
    final disposeCallsBefore = fakePlatform.calls
        .where((call) => call == 'dispose')
        .length;

    final resetFuture = pool.reset();

    expect(
      () => fakePlatform.buildViewWithOptions(
        VideoViewOptions(playerId: staleController.playerId),
      ),
      returnsNormally,
    );
    expect(
      fakePlatform.calls.where((call) => call == 'dispose').length,
      disposeCallsBefore,
    );

    await resetFuture;
    expect(
      fakePlatform.calls.where((call) => call == 'dispose').length,
      disposeCallsBefore + 1,
    );
  });

  test(
    'pool shutdown prevents late playback and ignores new mutations',
    () async {
      final originalPlatform = VideoPlayerPlatform.instance;
      final fakePlatform = FakeVideoPlayerPlatform(
        initializationDelay: const Duration(milliseconds: 60),
      );
      VideoPlayerPlatform.instance = fakePlatform;

      final pool = VideoPlayerPool();
      _addPoolTearDown(pool, originalPlatform);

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

      final pool = VideoPlayerPool();
      _addPoolTearDown(pool, originalPlatform);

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

class _ReleaseOwnerOnDispose extends StatefulWidget {
  const _ReleaseOwnerOnDispose({required this.pool, required this.ownerId});

  final VideoPlayerPool pool;
  final String ownerId;

  @override
  State<_ReleaseOwnerOnDispose> createState() => _ReleaseOwnerOnDisposeState();
}

class _ReleaseOwnerOnDisposeState extends State<_ReleaseOwnerOnDispose> {
  @override
  void dispose() {
    widget.pool.releaseOwner(widget.ownerId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
