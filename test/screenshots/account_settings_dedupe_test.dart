// Screenshots for the Account ⇆ Settings dedupe & consolidation:
// the regrouped authed Account hub (light + dark), the guest Account, and the
// slimmed Settings screen.
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/client_account/presentation/screens/client_account_screen.dart';
import 'package:vihi/features/profile/presentation/providers/app_version_provider.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/profile/presentation/screens/settings_screen.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_harness.dart';

userv1.User _client() => userv1.User(
  id: '33333333-3333-3333-3333-333333333333',
  username: 'meera',
  firstName: 'Meera',
  lastName: 'Nair',
  isProvider: false,
);

class _GuestNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async => const AuthState(status: AuthStatus.guest);
}

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('account hub dedupe — dark', (tester) async {
    await captureScreen(
      tester,
      name: 'acct_dedupe_account_dark',
      child: const ClientAccountScreen(),
      overrides: [
        currentUserProfileProvider.overrideWith((ref) => Stream.value(_client())),
      ],
    );
  });

  testWidgets('account hub dedupe — light', (tester) async {
    await captureScreen(
      tester,
      name: 'acct_dedupe_account_light',
      theme: lightThemeForCapture(),
      child: const ClientAccountScreen(),
      overrides: [
        currentUserProfileProvider.overrideWith((ref) => Stream.value(_client())),
      ],
    );
  });

  testWidgets('guest account — dark', (tester) async {
    await captureScreen(
      tester,
      name: 'acct_dedupe_guest',
      child: const ClientAccountScreen(),
      overrides: [
        authStateProvider.overrideWith(() => _GuestNotifier()),
      ],
    );
  });

  testWidgets('slim settings — dark', (tester) async {
    await captureScreen(
      tester,
      name: 'acct_dedupe_settings',
      child: const SettingsScreen(),
      overrides: [
        appVersionProvider.overrideWith((ref) async => 'v1.0.0'),
        // Stub the profile so isLiveProviderProvider resolves synchronously
        // (non-provider → no mode card) without the real auth async build.
        currentUserProfileProvider.overrideWith((ref) => Stream.value(_client())),
      ],
    );
  });
}
