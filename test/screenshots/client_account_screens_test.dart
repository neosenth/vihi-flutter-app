// B5 screenshots (§5A.4): the private Client Account hub (replaces the combined
// social profile on the 4th tab) and the Saved Providers list.
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/client_account/data/repositories/client_account_repository.dart';
import 'package:vihi/features/client_account/presentation/screens/client_account_screen.dart';
import 'package:vihi/features/client_account/presentation/screens/saved_providers_screen.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_harness.dart';

userv1.User _client() => userv1.User(
  id: '33333333-3333-3333-3333-333333333333',
  username: 'meera',
  firstName: 'Meera',
  lastName: 'Nair',
  isProvider: false,
);

userv1.PublicUser _savedPro(String id, String first, String headline) =>
    userv1.PublicUser(
      id: id,
      username: first.toLowerCase(),
      firstName: first,
      isProvider: true,
      providerProfile: userv1.ProviderProfile(
        status: userv1.ProviderStatus.PROVIDER_STATUS_LIVE,
        headline: headline,
      ),
    );

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('B5 client account hub', (tester) async {
    await captureScreen(
      tester,
      name: '24_client_account',
      child: const ClientAccountScreen(),
      overrides: [
        currentUserProfileProvider.overrideWith(
          (ref) => Stream.value(_client()),
        ),
      ],
    );
  });

  testWidgets('B5 saved providers', (tester) async {
    await captureScreen(
      tester,
      name: '25_saved_providers',
      child: const SavedProvidersScreen(),
      overrides: [
        savedProvidersProvider.overrideWith(
          (ref) async => [
            _savedPro(
              '44444444-4444-4444-4444-444444444444',
              'Asha',
              'Bridal makeup artist · 8 years',
            ),
            _savedPro(
              '55555555-5555-5555-5555-555555555555',
              'Kiran',
              'Balloon & floral décor for parties',
            ),
          ],
        ),
      ],
    );
  });
}
