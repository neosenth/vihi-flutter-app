// Role-model pivot screenshots (§5A): the become-a-provider onboarding (B3) and
// the provider-mode dashboard home (B7). The dashboard reads the signed-in
// user, so we override currentUserProfileProvider with a live provider.
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/provider_account/presentation/screens/provider_journey_screen.dart';
import 'package:vihi/features/verification/presentation/providers/identity_verification_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;
import 'package:vihi_api/verification/v1/verification.pb.dart' as verv1;

import '_harness.dart';

// The become-pro screen now reads auth + identity verification (the submit
// gate). Stub both so the screenshot renders deterministically with no async
// network work that would dispose mid-flight at teardown.
class _FakeAuthNotifier extends AuthStateNotifier {
  _FakeAuthNotifier(this._userId);
  final String _userId;

  @override
  Future<AuthState> build() async => AuthState(
    status: AuthStatus.authenticated,
    user: userv1.User(id: _userId, username: 'me_user', firstName: 'Me'),
    username: 'me_user',
    displayName: 'Me',
    onboardingCompleted: true,
  );
}

// Both identity checks verified → the become-pro gate is satisfied and Submit
// is enabled (the interesting screenshot state).
class _VerifiedNotifier extends IdentityVerificationNotifier {
  @override
  IdentityVerificationState build() => IdentityVerificationState(
    summary: verv1.UserVerificationSummary(
      userId: 'me',
      selfieStatus: verv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED,
      governmentIdStatus: verv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED,
    ),
  );

  @override
  Future<void> refresh() async {}
}

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('B3 become pro journey hub', (tester) async {
    await captureScreen(
      tester,
      name: '20_become_pro_hub',
      child: const ProviderJourneyScreen(),
      overrides: [
        authStateProvider.overrideWith(() => _FakeAuthNotifier('me')),
        identityVerificationProvider.overrideWith(_VerifiedNotifier.new),
        // Mid-journey draft: services + profile saved, identity verified →
        // only "Review & submit" remains (the interesting hub state).
        currentUserProfileProvider.overrideWith(
          (ref) => Stream.value(
            userv1.User(
              id: 'me',
              username: 'me_user',
              firstName: 'Me',
              providerProfile: userv1.ProviderProfile(
                status: userv1.ProviderStatus.PROVIDER_STATUS_ONBOARDING,
                categoryIds: ['makeup', 'decor'],
                headline: 'Bridal makeup artist · 8 years',
                serviceArea: userv1.ServiceArea(
                  city: 'Bengaluru',
                  centerLat: 12.9716,
                  centerLng: 77.5946,
                  radiusKm: 12,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  });

}
