// Pivot-audit screenshots: pro/view profile (populated) and the post-a-gig
// details form. Data-bound screens rendered by overriding their async providers
// with mock domain/protobuf objects. The video player pool is overridden with a
// network-free pool so profile grids don't initialise connectivity plugins.
import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as locv1;
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userpb;

import 'package:vihi/features/create_post/domain/entities/create_post_flow.dart';
import 'package:vihi/features/create_post/presentation/screens/new_post_screen.dart';
import 'package:vihi/features/profile/domain/entities/viewer_profile_data.dart';
import 'package:vihi/features/profile/presentation/providers/profile_reviews_provider.dart';
import 'package:vihi/features/profile/presentation/providers/user_videos_list_provider.dart';
import 'package:vihi/features/profile/presentation/providers/viewer_profile_provider.dart';
import 'package:vihi/features/profile/presentation/screens/profile_screen.dart';
import 'package:vihi/features/presence/presentation/providers/global_presence_providers.dart';
import 'package:vihi/features/chat/domain/presence_state.dart';
import 'package:vihi/features/chat/presentation/providers/presence_store.dart';
import 'package:vihi/features/reviews/domain/entities/review_models.dart';
import 'package:vihi/features/video_player/presentation/controllers/video_player_pool.dart';
import 'package:vihi/features/video_player/presentation/providers/global_video_player_pool_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';

import '_harness.dart';

/// Fake auth so screens reading authStateProvider see a logged-in viewer.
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

/// Empty, already-loaded video list so profile grids render the empty state
/// instead of a perpetual skeleton or a network fetch.
class _EmptyVideosNotifier extends UserVideosListNotifier {
  _EmptyVideosNotifier() : super('pro1');
  @override
  UserVideosListState build() =>
      const UserVideosListState(isLoading: false, videos: [], totalItems: 14);
}

/// Stub the connectivity_plus platform channels so NetworkRecoveryService
/// (watched transitively by the video pool / api client) doesn't throw a
/// MissingPluginException in the test environment. Reports a stable "wifi".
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

void main() {
  setUpAll(() async {
    await prepareTestEnv();
    _stubConnectivity();
  });

  // 05 — pro / view-profile screen, populated with a mock pro profile.
  testWidgets('05 pro profile', (tester) async {
    await captureScreen(
      tester,
      name: '05_pro_profile',
      overrides: [
        authStateProvider.overrideWith(() => _FakeAuthNotifier('viewer')),
        // Network-free video pool (avoids connectivity_plus plugin in tests).
        globalVideoPlayerPoolProvider.overrideWith((ref) => VideoPlayerPool()),
        // Sever presence so it doesn't open a realtime connection / connectivity.
        globalPresenceConnectionProvider.overrideWithValue(null),
        presenceForUserProvider('pro1').overrideWithValue(const PresenceUnknown()),
        viewerProfileProvider('pro1').overrideWith(
          (ref) => Stream.value(
            const ViewerProfileData(
              userId: 'pro1',
              username: 'ravi_plumbing',
              displayName: 'Ravi Plumbing Co.',
              bio:
                  'Licensed plumber serving Bengaluru. Leak repairs, fittings, '
                  'water heaters. 10+ years experience. Same-day service.',
              postsCount: '14',
              followersCount: '1280',
              rating: '4.6',
              gigsCount: '31',
              totalRatings: '28',
            ),
          ),
        ),
        userVideosListProvider('pro1').overrideWith(_EmptyVideosNotifier.new),
        profileReviewStripProvider('pro1').overrideWith(
          (ref) async => [
            Review(
              id: 'r1',
              gigId: 'g1',
              reviewerUserId: 'u9',
              ratedUserId: 'pro1',
              reviewerName: 'Priya Nair',
              score: 5,
              createdAt: DateTime(2026, 5, 20),
              updatedAt: DateTime(2026, 5, 20),
              reviewText: 'Fixed the leak fast and tidy. Would hire again!',
            ),
          ],
        ),
      ],
      child: const ProfileScreen(userId: 'pro1'),
    );
  });

  // 02 — post-a-gig details form. Rendered via editExisting mode so the form
  // hydrates from a gig Content (title/description/location/amount/urgency)
  // without needing a real picked media asset or video export pipeline.
  testWidgets('02 post gig step1', (tester) async {
    final content = contentv1.Content(
      contentId: 'c_gig1',
      creatorId: 'me',
      contentType: contentv1.ContentType.CONTENT_TYPE_GIG_POST,
      title: locv1.LocalizedText(
        sourceText: 'Fix leaking kitchen sink & tap',
        displayText: 'Fix leaking kitchen sink & tap',
      ),
      body: locv1.LocalizedText(
        sourceText:
            'Kitchen sink leaking under the cabinet for a week. Need a plumber '
            'to replace the pipe seal and check the tap washer.',
        displayText:
            'Kitchen sink leaking under the cabinet for a week. Need a plumber '
            'to replace the pipe seal and check the tap washer.',
      ),
      location: contentv1.ContentLocation(
        placeName: 'Koramangala, Bengaluru',
        latitude: 12.9352,
        longitude: 77.6245,
      ),
      gig: contentv1.GigExtensionSummary(
        // gigId intentionally empty so the screen does not fetch a full gig.
        title: locv1.LocalizedText(
          sourceText: 'Fix leaking kitchen sink & tap',
          displayText: 'Fix leaking kitchen sink & tap',
        ),
        currency: 'INR',
        estimatedPrice: fixnum.Int64(50000),
        urgency: gigv1.GigUrgency.GIG_URGENCY_URGENT,
        locationName: 'Koramangala, Bengaluru',
      ),
    );
    await captureScreen(
      tester,
      name: '02_post_gig_step1',
      overrides: [
        authStateProvider.overrideWith(() => _FakeAuthNotifier('me')),
      ],
      child: NewPostScreen(
        args: PostDescriptionRouteArgs.editExisting(content: content),
      ),
    );
  });
}
