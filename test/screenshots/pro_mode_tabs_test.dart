// Pro-mode 5-tab experience screenshots: Today (available + paused), Earnings,
// Studio, Profile, working hours, the add-a-service picker, a job detail with
// the Call action, and the client-side "currently unavailable" storefront.
// Everything renders from provider overrides — backend-free.
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/booking/presentation/providers/booking_providers.dart';
import 'package:vihi/features/booking/presentation/screens/job_detail_screen.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi/features/catalog/presentation/screens/pro_screen.dart';
import 'package:vihi/features/create_post/presentation/providers/video_post_provider.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/profile/presentation/providers/user_videos_list_provider.dart';
import 'package:vihi/features/provider_account/presentation/providers/pro_mode_providers.dart';
import 'package:vihi/features/provider_account/presentation/screens/add_service_flow_screen.dart';
import 'package:vihi/features/provider_account/presentation/screens/pro_earnings_screen.dart';
import 'package:vihi/features/provider_account/presentation/screens/pro_profile_screen.dart';
import 'package:vihi/features/provider_account/presentation/screens/pro_studio_screen.dart';
import 'package:vihi/features/provider_account/presentation/screens/pro_takes_screen.dart';
import 'package:vihi/features/provider_account/presentation/screens/pro_today_screen.dart';
import 'package:vihi/features/provider_account/presentation/screens/pro_working_hours_screen.dart';
import 'package:vihi/features/reviews/domain/entities/review_models.dart';
import 'package:vihi/features/reviews/presentation/providers/reviews_providers.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_catalog_fixtures.dart';
import '_harness.dart';

class _FakeAuthNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async => AuthState(
        status: AuthStatus.authenticated,
        user: userv1.User(id: 'me', username: 'asha.glam', firstName: 'Asha'),
        username: 'asha.glam',
        displayName: 'Asha',
        onboardingCompleted: true,
      );
}

userv1.User _livePro({bool accepting = true}) => userv1.User(
      id: 'me',
      username: 'asha.glam',
      firstName: 'Asha',
      lastName: 'Rao',
      isProvider: true,
      providerProfile: userv1.ProviderProfile(
        status: userv1.ProviderStatus.PROVIDER_STATUS_LIVE,
        categoryIds: ['hair', 'makeup'],
        headline: 'Bridal makeup artist · 8 years',
        bioLong:
            'A decade of at-home salon care. Calm hands, spotless kit, on time always.',
        completedBookingsCount: Int64(62),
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

final _summary = const ReviewSummary(
  userId: 'me',
  averageRating: 4.9,
  totalRatings: 128,
  totalReviews: 74,
  completedBookingsAsPro: 62,
  completedBookingsAsClient: 0,
  cancellationCount: 0,
  fiveStarCount: 110,
  fourStarCount: 14,
  threeStarCount: 3,
  twoStarCount: 1,
  oneStarCount: 0,
);

bookingv1.Booking _job(
  String id,
  String client,
  String service,
  bookingv1.BookingStatus status,
  int priceMinor,
  DateTime when, {
  String phone = '',
}) =>
    bookingv1.Booking(
      id: id,
      status: status,
      serviceTitle: service,
      client: userv1.UserSummary(id: 'c-$id', displayName: client),
      clientPhone: phone,
      scheduledStart: Int64(when.millisecondsSinceEpoch),
      durationMinutes: 90,
      addressLabel: 'Home',
      addressLine: '14B Sea Breeze, Bandra W',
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
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  return bookingv1.GetMyEarningsResponse(
    currency: 'INR',
    todayMinor: Int64(679800),
    weekMinor: Int64(987000),
    monthMinor: Int64(4120000),
    jobsToday: 2,
    jobsWeek: 18,
    jobsMonth: 62,
    avgPerJobMinor: Int64(264000),
    weekSeries: [
      for (var i = 6; i >= 0; i--)
        bookingv1.EarningsDay(
          date: day(i),
          totalMinor: Int64([42, 68, 50, 92, 60, 100, 34][6 - i] * 10000),
          jobs: [1, 2, 1, 3, 2, 4, 1][6 - i],
        ),
    ],
    transactions: [
      bookingv1.EarningsTransaction(
        bookingId: 't1',
        serviceTitle: 'Keratin',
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
        amountMinor: Int64(329900),
        completedAt: Int64(
          today.subtract(const Duration(days: 2)).millisecondsSinceEpoch,
        ),
      ),
      bookingv1.EarningsTransaction(
        bookingId: 't3',
        serviceTitle: 'Blow-dry',
        clientDisplayName: 'Sara L.',
        amountMinor: Int64(44900),
        completedAt: Int64(
          today.subtract(const Duration(days: 3)).millisecondsSinceEpoch,
        ),
      ),
    ],
  );
}

userv1.ServicePackage _myPkg(String id, String title, int rupees,
        {bool active = true}) =>
    userv1.ServicePackage(
      id: id,
      providerId: 'me',
      categoryId: 'hair',
      subcategoryId: 'hair-botox',
      title: title,
      priceMinor: Int64(rupees * 100),
      currency: 'INR',
      durationMinutes: 90,
      active: active,
      catalogItemId: 'ci-$id',
    );

/// Already-loaded videos so the Studio grid renders without a network fetch.
class _StubVideosNotifier extends UserVideosListNotifier {
  _StubVideosNotifier() : super('me');
  @override
  UserVideosListState build() => UserVideosListState(
        isLoading: false,
        totalItems: 3,
        videos: [
          for (var i = 0; i < 3; i++)
            feedv1.FeedItem(
              contentId: 'v$i',
              creatorId: 'me',
              viewCount: Int64(1200 + i * 800),
            ),
        ],
      );
}

/// A bigger portfolio (over the Studio 6-cell cap) for the See-all screen.
class _ManyVideosNotifier extends UserVideosListNotifier {
  _ManyVideosNotifier() : super('me');
  @override
  UserVideosListState build() => UserVideosListState(
        isLoading: false,
        totalItems: 14,
        hasMore: true,
        videos: [
          for (var i = 0; i < 9; i++)
            feedv1.FeedItem(
              contentId: 'v$i',
              creatorId: 'me',
              viewCount: Int64(900 + i * 650),
            ),
        ],
      );
}

/// Background Take upload mid-flight (Studio status card, determinate bar).
class _UploadingPostNotifier extends VideoPostNotifier {
  @override
  VideoPostState build() => const VideoPostState(
        isUploading: true,
        uploadProgress: 0.62,
        uploadStage: 'Uploading video',
      );
}

/// Server-side processing phase (Studio status card, indeterminate bar).
class _ProcessingPostNotifier extends VideoPostNotifier {
  @override
  VideoPostState build() => const VideoPostState(
        isProcessing: true,
        processingMessage: 'Files uploaded! Processing your video...',
      );
}

void main() {
  setUpAll(prepareTestEnv);

  final now = DateTime.now();
  final requests = [
    _job(
      'r1',
      'Sneha R.',
      'Hair Botox · Advanced',
      bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED,
      329900,
      now.add(const Duration(hours: 5)),
    ),
  ];
  final scheduled = [
    _job(
      's1',
      'Aanya M.',
      'Keratin · Premium',
      bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED,
      449900,
      now.add(const Duration(hours: 7)),
    ),
  ];

  List<Override> todayOverrides({bool accepting = true}) => [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        currentUserProfileProvider.overrideWith(
          (ref) => Stream.value(_livePro(accepting: accepting)),
        ),
        myEarningsProvider.overrideWith((ref) async => _earnings()),
        reviewSummaryProvider.overrideWith((ref, id) async => _summary),
        myJobsProvider.overrideWith(
          (ref, filter) =>
              filter == bookingv1.JobListFilter.JOB_LIST_FILTER_REQUESTS
                  ? requests
                  : scheduled,
        ),
      ];

  testWidgets('pro today — available', (t) async {
    await captureScreen(
      t,
      name: '50_pro_today',
      child: const ProTodayScreen(),
      overrides: todayOverrides(),
    );
  });

  testWidgets('pro today — paused', (t) async {
    await captureScreen(
      t,
      name: '51_pro_today_paused',
      child: const ProTodayScreen(),
      overrides: todayOverrides(accepting: false),
    );
  });

  testWidgets('pro earnings', (t) async {
    await captureScreen(
      t,
      name: '52_pro_earnings',
      child: const ProEarningsScreen(),
      overrides: [
        myEarningsProvider.overrideWith((ref) async => _earnings()),
      ],
    );
  });

  testWidgets('pro studio', (t) async {
    await captureScreen(
      t,
      name: '53_pro_studio',
      child: const ProStudioScreen(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        userVideosListProvider('me').overrideWith(_StubVideosNotifier.new),
        myServicePackagesProvider.overrideWith(
          (ref) async => [
            _myPkg('p1', 'Hair Botox', 2499),
            _myPkg('p2', 'Keratin Treatment', 4499),
            _myPkg('p3', 'Hair Spa', 899, active: false),
          ],
        ),
      ],
    );
  });

  testWidgets('pro add-a-service picker', (t) async {
    await captureScreen(
      t,
      name: '54_pro_add_service',
      child: const AddServiceFlowScreen(),
      overrides: [
        myServicePackagesProvider.overrideWith((ref) async => []),
        addServiceCatalogProvider.overrideWith(
          (ref) async => {
            'Hair': [
              AddServiceEntry(
                category: sampleCategories.first,
                subcategory: sampleHairServices.subcategories[2],
                item: bookingv1.CatalogItem(
                  id: 'ci-botox',
                  subcategoryId: 'hair-botox',
                  kind: 'service',
                  name: 'Hair Botox',
                  defaultDurationMinutes: 90,
                  suggestedPriceMinor: Int64(249900),
                  minPriceMinor: Int64(99900),
                  maxPriceMinor: Int64(499900),
                  perks: ['Frizz control', 'Up to 6 weeks'],
                  active: true,
                ),
              ),
              AddServiceEntry(
                category: sampleCategories.first,
                subcategory: sampleHairServices.subcategories[3],
                item: bookingv1.CatalogItem(
                  id: 'ci-spa',
                  subcategoryId: 'hair-spa',
                  kind: 'service',
                  name: 'Hair Spa',
                  defaultDurationMinutes: 60,
                  suggestedPriceMinor: Int64(89900),
                  perks: ['Scalp massage'],
                  active: true,
                ),
              ),
            ],
          },
        ),
      ],
    );
  });

  testWidgets('pro profile', (t) async {
    await captureScreen(
      t,
      name: '55_pro_profile',
      child: const ProProfileScreen(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        currentUserProfileProvider.overrideWith(
          (ref) => Stream.value(_livePro()),
        ),
        reviewSummaryProvider.overrideWith((ref, id) async => _summary),
      ],
    );
  });

  testWidgets('pro working hours', (t) async {
    await captureScreen(
      t,
      name: '56_pro_working_hours',
      child: const ProWorkingHoursScreen(),
      overrides: [
        myWorkingHoursProvider.overrideWith(
          (ref) async => bookingv1.WorkingHours(
            days: [
              for (var w = 0; w < 7; w++)
                bookingv1.WorkingHoursDay(
                  weekday: w,
                  open: w != 0, // Sundays off
                  openMinute: 540,
                  closeMinute: w == 6 ? 1260 : 1140,
                ),
            ],
          ),
        ),
      ],
    );
  });

  testWidgets('job detail — active with call + cancel', (t) async {
    await captureScreen(
      t,
      name: '57_job_detail_call',
      child: const JobDetailScreen(bookingId: 'r1'),
      overrides: [
        bookingProvider.overrideWith(
          (ref, id) => _job(
            'r1',
            'Sneha R.',
            'Hair Botox · Advanced',
            bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED,
            329900,
            now.add(const Duration(hours: 5)),
            phone: '+911234567890',
          ),
        ),
      ],
    );
  });

  testWidgets('storefront — pro paused (client view)', (t) async {
    final paused = bookingv1.GetProStorefrontResponse()
      ..mergeFromMessage(sampleStorefront);
    paused.provider.providerProfile.acceptingBookings = false;
    await captureScreen(
      t,
      name: '58_storefront_paused',
      child: const ProScreen(providerId: 'rina'),
      overrides: [
        proStorefrontProvider.overrideWith((ref, id) async => paused),
      ],
    );
  });

  testWidgets('pro studio — take uploading', (t) async {
    await captureScreen(
      t,
      name: '59_pro_studio_uploading',
      child: const ProStudioScreen(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        userVideosListProvider('me').overrideWith(_StubVideosNotifier.new),
        videoPostProvider.overrideWith(_UploadingPostNotifier.new),
        myServicePackagesProvider.overrideWith(
          (ref) async => [_myPkg('p1', 'Hair Botox', 2499)],
        ),
      ],
    );
  });

  testWidgets('pro studio — take processing', (t) async {
    await captureScreen(
      t,
      name: '60_pro_studio_processing',
      child: const ProStudioScreen(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        userVideosListProvider('me').overrideWith(_StubVideosNotifier.new),
        videoPostProvider.overrideWith(_ProcessingPostNotifier.new),
        myServicePackagesProvider.overrideWith(
          (ref) async => [_myPkg('p1', 'Hair Botox', 2499)],
        ),
      ],
    );
  });

  testWidgets('pro takes — see all management screen', (t) async {
    await captureScreen(
      t,
      name: '61_pro_takes_see_all',
      child: const ProTakesScreen(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        userVideosListProvider('me').overrideWith(_ManyVideosNotifier.new),
      ],
    );
  });
}
