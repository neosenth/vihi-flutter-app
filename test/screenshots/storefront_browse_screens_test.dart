// B4 screenshots (§5A.4): the public Provider Storefront and the Category
// Browse landing. The storefront reads the target user + their review summary,
// so both are overridden with demo data.
import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/browse/presentation/screens/category_browse_screen.dart';
import 'package:vihi/features/profile/presentation/providers/profile_reviews_provider.dart';
import 'package:vihi/features/provider_account/presentation/providers/provider_storefront_provider.dart';
import 'package:vihi/features/provider_account/presentation/screens/provider_storefront_screen.dart';
import 'package:vihi/features/reviews/domain/entities/review_models.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_harness.dart';

const _proId = '22222222-2222-2222-2222-222222222222';

userv1.PublicUser _storefrontUser() => userv1.PublicUser(
  id: _proId,
  username: 'asha.glam',
  firstName: 'Asha',
  isProvider: true,
  providerProfile: userv1.ProviderProfile(
    status: userv1.ProviderStatus.PROVIDER_STATUS_LIVE,
    categoryIds: ['makeup', 'decor'],
    headline: 'Bridal makeup artist · 8 years',
    bioLong:
        'Specialising in HD bridal and party looks across Bengaluru. '
        'Cruelty-free products, on-time, and a calm chair-side manner.',
    completedBookingsCount: Int64(27),
  ),
);

ReviewSummary _summary() => const ReviewSummary(
  userId: _proId,
  averageRating: 4.8,
  totalRatings: 32,
  totalReviews: 32,
  completedBookingsAsPro: 27,
  completedBookingsAsClient: 0,
  cancellationCount: 0,
  fiveStarCount: 28,
  fourStarCount: 3,
  threeStarCount: 1,
  twoStarCount: 0,
  oneStarCount: 0,
);

/// Stub connectivity_plus so the portfolio grid's network-recovery watch
/// doesn't throw MissingPluginException in tests. Reports a stable "wifi".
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

  testWidgets('B4 provider storefront (public)', (tester) async {
    await captureScreen(
      tester,
      name: '22_provider_storefront',
      child: const ProviderStorefrontScreen(userId: _proId),
      overrides: [
        providerStorefrontProvider(
          _proId,
        ).overrideWith((ref) async => _storefrontUser()),
        profileReviewSummaryProvider(
          _proId,
        ).overrideWith((ref) async => _summary()),
      ],
    );
  });

  testWidgets('B4 category browse landing', (tester) async {
    await captureScreen(
      tester,
      name: '23_category_browse',
      child: const CategoryBrowseScreen(),
    );
  });
}
