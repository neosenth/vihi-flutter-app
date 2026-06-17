// Role-model pivot screenshots (§5A): the become-a-provider onboarding (B3) and
// the provider-mode dashboard home (B7). The dashboard reads the signed-in
// user, so we override currentUserProfileProvider with a live provider.
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/provider_account/presentation/screens/become_provider_screen.dart';
import 'package:vihi/features/provider_account/presentation/screens/provider_dashboard_screen.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_harness.dart';

userv1.User _liveProvider() => userv1.User(
  id: '11111111-1111-1111-1111-111111111111',
  username: 'asha.glam',
  firstName: 'Asha',
  lastName: 'Rao',
  isProvider: true,
  providerProfile: userv1.ProviderProfile(
    status: userv1.ProviderStatus.PROVIDER_STATUS_LIVE,
    categoryIds: ['makeup', 'decor'],
    headline: 'Bridal makeup artist · 8 years',
    completedBookingsCount: Int64(27),
  ),
);

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('B3 become provider onboarding', (tester) async {
    await captureScreen(
      tester,
      name: '20_become_provider',
      child: const BecomeProviderScreen(),
    );
  });

  testWidgets('B7 provider dashboard home', (tester) async {
    await captureScreen(
      tester,
      name: '21_provider_dashboard',
      child: const ProviderDashboardScreen(),
      overrides: [
        currentUserProfileProvider.overrideWith(
          (ref) => Stream.value(_liveProvider()),
        ),
      ],
    );
  });
}
