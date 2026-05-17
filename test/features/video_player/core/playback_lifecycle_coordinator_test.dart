import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';
import 'package:vihi/features/video_player/core/playback_lifecycle_coordinator.dart';
import 'package:vihi/features/video_player/presentation/controllers/video_player_pool.dart';

class _RecordingVideoPlayerPool extends VideoPlayerPool {
  int pauseAllCalls = 0;
  int playCurrentCalls = 0;
  final List<String?> pauseOwners = <String?>[];
  final List<String?> playOwners = <String?>[];

  @override
  void pauseAll({String? ownerId}) {
    pauseAllCalls++;
    pauseOwners.add(ownerId);
  }

  @override
  void playCurrent({String? ownerId}) {
    playCurrentCalls++;
    playOwners.add(ownerId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final shutdownCoordinator = AppShutdownCoordinator.instance;

  setUp(shutdownCoordinator.resetForTest);
  tearDown(shutdownCoordinator.resetForTest);

  test('background lifecycle states pause even when comments are open', () {
    const coordinator = PlaybackLifecycleCoordinator();
    final pool = _RecordingVideoPlayerPool();
    addTearDown(pool.dispose);

    for (final state in <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.detached,
    ]) {
      coordinator.onAppLifecycleChanged(
        state: state,
        pool: pool,
        ownerId: 'feed',
        resumeOnForeground: true,
        isOwnerVisible: true,
        isCommentSheetOpen: true,
      );
    }

    expect(pool.pauseAllCalls, 4);
    expect(pool.pauseOwners, <String?>['feed', 'feed', 'feed', 'feed']);
    expect(pool.playCurrentCalls, 0);
  });

  test('resumed lifecycle keeps existing foreground resume policy', () {
    const coordinator = PlaybackLifecycleCoordinator();
    final pool = _RecordingVideoPlayerPool();
    addTearDown(pool.dispose);

    coordinator.onAppLifecycleChanged(
      state: AppLifecycleState.resumed,
      pool: pool,
      ownerId: 'feed',
      resumeOnForeground: true,
      isOwnerVisible: true,
      isCommentSheetOpen: false,
    );

    coordinator.onAppLifecycleChanged(
      state: AppLifecycleState.resumed,
      pool: pool,
      ownerId: 'feed',
      resumeOnForeground: true,
      isOwnerVisible: true,
      isCommentSheetOpen: true,
    );

    coordinator.onAppLifecycleChanged(
      state: AppLifecycleState.resumed,
      pool: pool,
      ownerId: 'feed',
      resumeOnForeground: false,
      isOwnerVisible: true,
      isCommentSheetOpen: false,
    );

    expect(pool.playCurrentCalls, 1);
    expect(pool.playOwners, <String?>['feed']);
    expect(pool.pauseAllCalls, 0);
  });
}
