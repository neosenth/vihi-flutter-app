// Store-marketing screenshot captures (dark theme, en, 390x844 @3x).
// Renders six polished screens with rich realistic fixtures — no backend.
// Output: <repo>/pivot_audit/screenshots/store_01_home.png … store_06_pro_dashboard.png
// Run: flutter test test/screenshots/store_captures_test.dart
import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi/core/router/app_router.dart' show currentRoutePathProvider;
import 'package:vihi/core/router/chat_route_args.dart';
import 'package:vihi/features/booking/presentation/providers/booking_providers.dart';
import 'package:vihi/features/cart/presentation/widgets/slot_picker_sheet.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi/features/catalog/presentation/screens/pro_screen.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/domain/entities/peer_profile.dart';
import 'package:vihi/features/chat/domain/presence_state.dart';
import 'package:vihi/features/chat/presentation/providers/chat_peer_resolver.dart';
import 'package:vihi/features/chat/presentation/providers/chat_session_notifier.dart';
import 'package:vihi/features/chat/presentation/providers/presence_store.dart';
import 'package:vihi/features/chat/presentation/screens/chat_screen.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/feed/presentation/providers/feed_providers.dart';
import 'package:vihi/features/feed/presentation/screens/feed_screen.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/provider_account/presentation/providers/pro_mode_providers.dart';
import 'package:vihi/features/provider_account/presentation/screens/pro_today_screen.dart';
import 'package:vihi/features/reviews/domain/entities/review_models.dart';
import 'package:vihi/features/reviews/presentation/providers/reviews_providers.dart';
import 'package:vihi/features/shell/presentation/screens/vihi_home_screen.dart';
import 'package:vihi/features/video_player/presentation/controllers/video_player_pool.dart';
import 'package:vihi/features/video_player/presentation/providers/global_video_player_pool_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_catalog_fixtures.dart';
import '_harness.dart';

// ─────────────────────────────────────────────────────────────── fixtures ──

userv1.PublicUser _pro(
  String id,
  String username,
  String first,
  String last,
  String headline, {
  List<String> categoryIds = const ['hair'],
}) =>
    userv1.PublicUser(
      id: id,
      username: username,
      firstName: first,
      lastName: last,
      isProvider: true,
      providerProfile: userv1.ProviderProfile(
        status: userv1.ProviderStatus.PROVIDER_STATUS_LIVE,
        categoryIds: categoryIds,
        headline: headline,
        verified: true,
        acceptingBookings: true,
        bioLong:
            'A decade of at-home beauty across Bengaluru. Calm hands, a '
            'spotless kit, and always on time.',
      ),
    );

final _ananya = _pro(
  'ananya',
  'ananya.iyer',
  'Ananya',
  'Iyer',
  'Hair stylist · 10 yrs · Indiranagar',
);
final _priya = _pro(
  'priya',
  'priya.sharma',
  'Priya',
  'Sharma',
  'Bridal makeup artist · HD & airbrush',
  categoryIds: ['makeup'],
);
final _meera = _pro(
  'meera',
  'meera.nair',
  'Meera',
  'Nair',
  'Spa therapist · Koramangala',
  categoryIds: ['spa'],
);

userv1.ServicePackage _pkg(
  String id,
  String providerId,
  String title,
  int rupees,
  int minutes,
  List<String> perks, {
  String categoryId = 'hair',
  String subcategoryId = 'hair-botox',
}) =>
    userv1.ServicePackage(
      id: id,
      providerId: providerId,
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      title: title,
      priceMinor: Int64(rupees * 100),
      currency: 'INR',
      durationMinutes: minutes,
      perks: perks,
      active: true,
    );

bookingv1.HomeProCard _homePro(
  userv1.PublicUser pro,
  double dist,
  double rating,
  int reviews,
  int jobs,
  List<String> services,
) =>
    bookingv1.HomeProCard(
      provider: pro,
      distanceKm: dist,
      avgRating: rating,
      totalReviews: reviews,
      completedJobs: jobs,
      topServices: services,
    );

final _storeTopPros = [
  _homePro(_ananya, 1.2, 4.95, 320, 1240, ['Hair Botox', 'Keratin', 'Colour']),
  _homePro(_priya, 2.6, 4.92, 410, 980, ['Bridal HD', 'Party Glam', 'Saree draping']),
  _homePro(_meera, 3.1, 4.88, 260, 1130, ['Swedish spa', 'Aroma facial', 'Head massage']),
];

feedv1.FeedItem _takeItem(
  String id,
  String caption,
  userv1.PublicUser pro, {
  bool shoppable = false,
}) =>
    feedv1.FeedItem(
      contentId: id,
      body: localizationv1.LocalizedText(
        sourceText: caption,
        displayText: caption,
      ),
      creator: feedv1.CreatorSummary(
        id: pro.id,
        username: pro.username,
        displayName: '${pro.firstName} ${pro.lastName}'.trim(),
      ),
      linkedPackageId: shoppable ? 'pkg-$id' : '',
    );

final _storeTakes = [
  _takeItem('t1', 'Frizz to glass hair in 90 mins', _ananya, shoppable: true),
  _takeItem('t2', 'Soft-glam bride, HD base', _priya, shoppable: true),
  _takeItem('t3', 'The 6-step at-home spa ritual', _meera),
];

final _ananyaStorefront = bookingv1.GetProStorefrontResponse(
  provider: _ananya,
  packages: [
    _pkg('pkg-cut', 'ananya', 'Signature Haircut & Style', 899, 45,
        ['Consult + finish', 'All lengths'],
        subcategoryId: 'hair-cut'),
    _pkg('pkg-botox', 'ananya', 'Hair Botox', 2499, 90,
        ['Frizz control', 'Lasts 6 weeks']),
    _pkg('pkg-keratin', 'ananya', 'Keratin Smoothing', 4499, 120,
        ['Mirror shine', 'Repair + gloss']),
    _pkg('pkg-spa', 'ananya', 'Hair Spa Ritual', 1199, 60,
        ['Scalp massage', 'Steam therapy'],
        subcategoryId: 'hair-spa'),
  ],
  ratingSummary: bookingv1.UserRatingSummary(
    userId: 'ananya',
    avgRating: 4.95,
    totalRatings: 1240,
    totalReviews: 320,
    completedBookings: 1240,
  ),
  recentReviews: [
    bookingv1.Rating(
      score: 5,
      raterRole: 'client',
      reviewText:
          'Showed up early, kit spotless. My botox lasted weeks longer than '
          'the salon — worth every rupee!',
      rater: userv1.UserSummary(username: 'Sneha R.'),
    ),
    bookingv1.Rating(
      score: 5,
      raterRole: 'client',
      reviewText: 'So gentle and professional. Already booked her again.',
      rater: userv1.UserSummary(username: 'Divya M.'),
    ),
  ],
);

// ────────────────────────────────────────────────────────── shared stubs ──

class _FakeAuthNotifier extends AuthStateNotifier {
  _FakeAuthNotifier({
    this.userId = 'me',
    this.username = 'meera.client',
    this.firstName = 'Meera',
  });
  final String userId;
  final String username;
  final String firstName;

  @override
  Future<AuthState> build() async => AuthState(
        status: AuthStatus.authenticated,
        user: userv1.User(id: userId, username: username, firstName: firstName),
        username: username,
        displayName: firstName,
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

// ─────────────────────────────────────────────────────────── feed (takes) ──

/// Already-loaded feed with one populated Take (no video init — the player
/// renders its dark pre-first-frame surface under the full overlay chrome).
class _StoreFeedNotifier extends FeedFeedNotifier {
  _StoreFeedNotifier(super.mode);
  @override
  FeedFeedState build() => FeedFeedState(
        isLoading: false,
        hasMore: false,
        videos: [
          const FeedContent(
            id: 'take-priya-1',
            contentId: 'take-priya-1',
            contentType: 'video',
            creatorId: 'priya',
            username: 'priya.sharma',
            displayName: 'Priya Sharma',
            caption:
                'Soft-glam bridal look in 45 minutes — HD base, feather brows, '
                'dewy finish. Book this exact package below.',
            viewCount: 12800,
            likeCount: 2314,
            commentCount: 148,
            shareCount: 96,
            saveCount: 412,
            isLiked: false,
            isBookmarked: false,
            isResolved: true,
            linkedPackageId: 'pkg-bridal-hd',
          ),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────── chat ──

ChatMessage _msg(String text, {required bool isMe, required int minsAgo}) =>
    ChatMessage(
      id: 'm_${text.hashCode}',
      text: text,
      isMe: isMe,
      time: DateTime.now().subtract(Duration(minutes: minsAgo)),
      readByMe: true,
    );

/// Stub chat session with an already-loaded thread — booking-confirmation vibe
/// between a client (me) and Ananya (pro). No streams / retry timers start.
class _StubChatSessionNotifier extends ChatSessionNotifier {
  _StubChatSessionNotifier(super.familyKey);

  @override
  Future<void> ensureFreshSessionOnOpen() async {}

  @override
  Future<void> loadOlderMessages() async {}

  @override
  ChatSessionState build() => ChatSessionState(
        conversationIdFromArgs: 'conv-ananya',
        resolvedConversationId: 'conv-ananya',
        loadedFromApi: true,
        hasMoreOlder: false,
        messages: [
          // No emoji in fixtures: the test harness has no color-emoji font,
          // so emoji would render as tofu boxes in the capture.
          _msg(
            'Hi Ananya! Loved the balayage take on your profile. Could you '
            'do something similar for shoulder-length hair?',
            isMe: true,
            minsAgo: 68,
          ),
          _msg(
            'Absolutely — that look works beautifully on shoulder length. '
            'I\'d pair it with a soft layer trim.',
            isMe: false,
            minsAgo: 64,
          ),
          _msg(
            'Hi Meera! Your Hair Botox is confirmed for Saturday, 11:00 AM.',
            isMe: false,
            minsAgo: 52,
          ),
          _msg(
            'Perfect! Anything I should do before you arrive?',
            isMe: true,
            minsAgo: 49,
          ),
          _msg(
            'Just freshly washed, dry hair — no serum or oil. I bring the '
            'full kit, towels included.',
            isMe: false,
            minsAgo: 47,
          ),
          _msg(
            'See you at 11 then! I\'ll be set up and ready in ten minutes.',
            isMe: true,
            minsAgo: 45,
          ),
          _msg('Noted! I\'ll leave by 10:15 and ping you when I\'m close.',
              isMe: false, minsAgo: 44),
          _msg('See you Saturday!', isMe: true, minsAgo: 42),
        ],
      );
}

// ───────────────────────────────────────────────────────── pro dashboard ──

userv1.User _ananyaAsMe({bool accepting = true}) => userv1.User(
      id: 'me',
      username: 'ananya.iyer',
      firstName: 'Ananya',
      lastName: 'Iyer',
      isProvider: true,
      providerProfile: userv1.ProviderProfile(
        status: userv1.ProviderStatus.PROVIDER_STATUS_LIVE,
        categoryIds: ['hair'],
        headline: 'Hair stylist · 10 yrs · Indiranagar',
        bioLong:
            'A decade of at-home hair care. Calm hands, spotless kit, on time.',
        completedBookingsCount: Int64(1240),
        acceptingBookings: accepting,
        verified: true,
        serviceArea: userv1.ServiceArea(
          city: 'Bengaluru',
          centerLat: 12.9716,
          centerLng: 77.5946,
          radiusKm: 12,
        ),
      ),
    );

const _proSummary = ReviewSummary(
  userId: 'me',
  averageRating: 4.9,
  totalRatings: 1240,
  totalReviews: 320,
  completedBookingsAsPro: 1240,
  completedBookingsAsClient: 0,
  cancellationCount: 0,
  fiveStarCount: 1130,
  fourStarCount: 86,
  threeStarCount: 20,
  twoStarCount: 4,
  oneStarCount: 0,
);

bookingv1.Booking _job(
  String id,
  String client,
  String service,
  int priceMinor,
  DateTime when,
  String area,
) =>
    bookingv1.Booking(
      id: id,
      status: bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED,
      serviceTitle: service,
      client: userv1.UserSummary(id: 'c-$id', displayName: client),
      scheduledStart: Int64(when.millisecondsSinceEpoch),
      durationMinutes: 90,
      addressLabel: 'Home',
      addressLine: area,
      addressLat: 12.97,
      addressLng: 77.59,
      currency: 'INR',
      servicePriceMinor: Int64(priceMinor),
      totalMinor: Int64(priceMinor + 9900),
    );

bookingv1.GetMyEarningsResponse _earnings() {
  final today = DateTime.now();
  String day(int back) {
    final d = today.subtract(Duration(days: back));
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  return bookingv1.GetMyEarningsResponse(
    currency: 'INR',
    todayMinor: Int64(679800),
    weekMinor: Int64(2412000),
    monthMinor: Int64(8920000),
    jobsToday: 3,
    jobsWeek: 14,
    jobsMonth: 52,
    avgPerJobMinor: Int64(297000),
    weekSeries: [
      for (var i = 6; i >= 0; i--)
        bookingv1.EarningsDay(
          date: day(i),
          totalMinor: Int64([42, 68, 50, 92, 60, 100, 68][6 - i] * 10000),
          jobs: [1, 2, 1, 3, 2, 4, 3][6 - i],
        ),
    ],
    transactions: [
      bookingv1.EarningsTransaction(
        bookingId: 't1',
        serviceTitle: 'Keratin Smoothing',
        clientDisplayName: 'Meera J.',
        amountMinor: Int64(449900),
        completedAt: Int64(
          today.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
        ),
      ),
      bookingv1.EarningsTransaction(
        bookingId: 't2',
        serviceTitle: 'Hair Botox',
        clientDisplayName: 'Nidhi P.',
        amountMinor: Int64(249900),
        completedAt: Int64(
          today.subtract(const Duration(days: 2)).millisecondsSinceEpoch,
        ),
      ),
    ],
  );
}

// ──────────────────────────────────────────────────────────────── captures ──

void main() {
  setUpAll(() async {
    await prepareTestEnv();
    _stubConnectivity();
    // Make VisibilityDetector fire synchronously so no debounce timers stay
    // pending at teardown (chat + feed use it).
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  testWidgets('store 01 — home', (tester) async {
    // Local banner copy: the shared fixture's hero title duplicates the
    // "Watch pros at work" marketing headline used on slide 4.
    final storeBanners = bookingv1.ListHomeBannersResponse(
      banners: [
        for (final b in sampleHomeBanners.banners)
          b.placement == 'HERO'
              ? (bookingv1.HomeBanner()
                ..mergeFromMessage(b)
                ..title = 'Book the look\nyou love.')
              : b,
      ],
    );
    await captureScreen(
      tester,
      name: 'store_01_home',
      theme: darkThemeForCapture(),
      overrides: [
        notificationsUnreadCountProvider.overrideWith((ref) => 2),
        serviceCategoriesProvider.overrideWith((ref) => sampleCategories),
        topProsProvider.overrideWith((ref) => _storeTopPros),
        homeTakesProvider.overrideWith((ref) => _storeTakes),
        homeBannersProvider.overrideWith((ref) => storeBanners),
      ],
      child: const VihiHomeScreen(),
    );
  });

  testWidgets('store 02 — pro storefront', (tester) async {
    await captureScreen(
      tester,
      name: 'store_02_storefront',
      theme: darkThemeForCapture(),
      overrides: [
        proStorefrontProvider('ananya')
            .overrideWith((ref) => _ananyaStorefront),
      ],
      // Scroll the sheet up so the package price rows sit clear of the
      // floating "Add a service" pill (else the prices are half-occluded).
      beforeCapture: (tester) async {
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -170),
        );
      },
      child: const ProScreen(providerId: 'ananya'),
    );
  });

  testWidgets('store 03 — slot picker', (tester) async {
    // Two open days starting tomorrow, half-hour slots 10:00–17:30. The sheet
    // default-selects the first slot, so a selected pill renders for free.
    List<bookingv1.TimeSlot> slotsFor(DateTime base) => List.generate(
          16,
          (i) {
            final t = base.add(Duration(minutes: 30 * i));
            return bookingv1.TimeSlot(start: Int64(t.millisecondsSinceEpoch));
          },
        );
    final fmt = DateFormat('yyyy-MM-dd');
    final today = DateTime.now();
    final d1 = today.add(const Duration(days: 1));
    final d2 = today.add(const Duration(days: 2));
    final avail = [
      bookingv1.DayAvailability(
        date: fmt.format(d1),
        open: true,
        slots: slotsFor(DateTime(d1.year, d1.month, d1.day, 10)),
      ),
      bookingv1.DayAvailability(
        date: fmt.format(d2),
        open: true,
        slots: slotsFor(DateTime(d2.year, d2.month, d2.day, 10)),
      ),
    ];
    final args = (
      providerId: 'priya',
      packageId: 'pkg-bridal-hd',
      dateFrom: fmt.format(today),
      dateTo: fmt.format(today.add(const Duration(days: 6))),
    );
    await captureModal(
      tester,
      name: 'store_03_slotpicker',
      overrides: [
        proAvailabilityProvider(args).overrideWith((ref) async => avail),
      ],
      openModal: (context, ref) {
        showSlotPickerSheet(
          context,
          providerId: 'priya',
          packageId: 'pkg-bridal-hd',
          packageTitle: 'Bridal Makeup Trial · HD',
        );
      },
    );
  });

  testWidgets('store 04 — takes player', (tester) async {
    await captureScreen(
      tester,
      name: 'store_04_takes',
      theme: darkThemeForCapture(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        globalVideoPlayerPoolProvider.overrideWith((ref) => VideoPlayerPool()),
        currentRoutePathProvider.overrideWithValue('/feed'),
        feedFeedNotifierProvider(FeedMode.forYou)
            .overrideWith(() => _StoreFeedNotifier(FeedMode.forYou)),
      ],
      child: const FeedScreen(),
    );
  });

  testWidgets('store 05 — chat', (tester) async {
    const args = ChatRouteArgs(
      conversationId: 'conv-ananya',
      otherUserId: 'ananya',
      hintDisplayName: 'Ananya Iyer',
    );
    final sessionKey = chatSessionFamilyKey(args);
    await captureScreen(
      tester,
      name: 'store_05_chat',
      theme: darkThemeForCapture(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        chatSessionNotifierProvider(sessionKey)
            .overrideWith(() => _StubChatSessionNotifier(sessionKey)),
        chatPeerResolverProvider(
          ChatPeerResolverKey.fromArgs(args),
        ).overrideWith(
          (ref) async => const PeerProfile(
            userId: 'ananya',
            displayName: 'Ananya Iyer',
          ),
        ),
        presenceForUserProvider('ananya')
            .overrideWithValue(const PresenceOnline()),
      ],
      child: const ChatScreen(args: args),
    );
  });

  testWidgets('store 06 — pro Today dashboard', (tester) async {
    // Fixed daytime hours (tomorrow) so job chips never show odd small-hours
    // times regardless of when the capture runs.
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final requests = [
      _job(
        'r1',
        'Sneha R.',
        'Hair Botox · Smoothing',
        249900,
        tomorrow.add(const Duration(hours: 11)),
        '4B, 12th Main, Indiranagar',
      ),
    ];
    final scheduled = [
      _job(
        's1',
        'Aanya M.',
        'Keratin · Premium',
        449900,
        tomorrow.add(const Duration(hours: 13, minutes: 30)),
        '22, 5th Cross, Koramangala',
      ),
      _job(
        's2',
        'Nidhi P.',
        'Signature Haircut & Style',
        89900,
        tomorrow.add(const Duration(hours: 16)),
        '9, 80 Ft Road, HSR Layout',
      ),
    ];
    final List<Override> overrides = [
      authStateProvider.overrideWith(
        () => _FakeAuthNotifier(username: 'ananya.iyer', firstName: 'Ananya'),
      ),
      currentUserProfileProvider.overrideWith(
        (ref) => Stream.value(_ananyaAsMe()),
      ),
      myEarningsProvider.overrideWith((ref) async => _earnings()),
      reviewSummaryProvider.overrideWith((ref, id) async => _proSummary),
      myJobsProvider.overrideWith(
        (ref, filter) =>
            filter == bookingv1.JobListFilter.JOB_LIST_FILTER_REQUESTS
                ? requests
                : scheduled,
      ),
    ];
    await captureScreen(
      tester,
      name: 'store_06_pro_dashboard',
      theme: darkThemeForCapture(),
      overrides: overrides,
      child: const ProTodayScreen(),
    );
  });
}
