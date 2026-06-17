// Pivot-audit screenshot (best-effort): the main vertical feed. The feed is
// the hardest screen (full-screen video players). This renders it with an
// empty (already-loaded) feed so it shows the feed scaffold + empty state
// without initialising real video playback. A network-free video pool and the
// connectivity stub keep the test off platform channels.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userpb;

import 'package:vihi/core/router/app_router.dart' show currentRoutePathProvider;
import 'package:vihi/features/feed/presentation/providers/feed_providers.dart';
import 'package:vihi/features/feed/presentation/screens/feed_screen.dart';
import 'package:vihi/features/video_player/presentation/controllers/video_player_pool.dart';
import 'package:vihi/features/video_player/presentation/providers/global_video_player_pool_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';

import '_harness.dart';

class _FakeAuthNotifier extends AuthStateNotifier {
  _FakeAuthNotifier(this._userId);
  final String _userId;
  @override
  Future<AuthState> build() async => AuthState(
    status: AuthStatus.authenticated,
    user: userpb.User(id: _userId, username: 'me_user', firstName: 'Me'),
    username: 'me_user',
    displayName: 'Me',
    onboardingCompleted: true,
  );
}

void _stubConnectivity() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const methodChannel = MethodChannel('dev.fluttercommunity.plus/connectivity');
  messenger.setMockMethodCallHandler(methodChannel, (call) async {
    if (call.method == 'check') return <String>['wifi'];
    return null;
  });
  messenger.setMockStreamHandler(
    const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
    MockStreamHandler.inline(
      onListen: (args, sink) => sink.success(<String>['wifi']),
    ),
  );
}

/// Empty, already-loaded feed (no loading → no retry timer, no video init).
class _EmptyFeedNotifier extends FeedFeedNotifier {
  _EmptyFeedNotifier(super.mode);
  @override
  FeedFeedState build() =>
      const FeedFeedState(videos: [], isLoading: false, hasMore: false);
}

void main() {
  setUpAll(() async {
    await prepareTestEnv();
    _stubConnectivity();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  // 03 — main feed (empty/loaded state). Best-effort: the populated feed needs
  // real video players which can't initialise in the test environment.
  testWidgets('03 feed', (tester) async {
    await captureScreen(
      tester,
      name: '03_feed',
      overrides: [
        authStateProvider.overrideWith(() => _FakeAuthNotifier('me')),
        globalVideoPlayerPoolProvider.overrideWith((ref) => VideoPlayerPool()),
        // Short-circuit the GoRouter dependency (feed watches the route path).
        currentRoutePathProvider.overrideWithValue('/feed'),
        feedFeedNotifierProvider(
          FeedMode.forYou,
        ).overrideWith(() => _EmptyFeedNotifier(FeedMode.forYou)),
      ],
      child: const FeedScreen(),
    );
  });
}
