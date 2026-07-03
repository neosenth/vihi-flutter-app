// Become-a-pro guided flow screenshots: the journey hub (status page) in its
// fresh + mid + under-review states, the 3 detail wizard steps, and the review
// screen. Data-bound screens are rendered by overriding the draft + verification
// providers so they render deterministically with no async network work.
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/provider_account/presentation/screens/become_pro_details_flow.dart';
import 'package:vihi/features/provider_account/presentation/screens/provider_journey_screen.dart';
import 'package:vihi/features/provider_account/presentation/screens/provider_review_screen.dart';
import 'package:vihi/features/verification/presentation/providers/identity_verification_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;
import 'package:vihi_api/verification/v1/verification.pb.dart' as verv1;

import '_harness.dart';

class _FakeAuthNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async => AuthState(
        status: AuthStatus.authenticated,
        user: userv1.User(id: 'me', username: 'me_user', firstName: 'Me'),
        username: 'me_user',
        displayName: 'Me',
        onboardingCompleted: true,
      );
}

class _VerificationStub extends IdentityVerificationNotifier {
  _VerificationStub({
    this.selfie = false,
    this.govId = false,
    this.selfieStatusOverride,
  });
  final bool selfie;
  final bool govId;
  final verv1.VerificationStatus? selfieStatusOverride;

  @override
  IdentityVerificationState build() => IdentityVerificationState(
        summary: verv1.UserVerificationSummary(
          userId: 'me',
          selfieStatus: selfieStatusOverride ??
              (selfie
                  ? verv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED
                  : verv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED),
          governmentIdStatus: govId
              ? verv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED
              : verv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED,
        ),
      );

  @override
  Future<void> refresh() async {}
}

userv1.User _user({userv1.ProviderProfile? profile}) => userv1.User(
      id: 'me',
      username: 'me_user',
      firstName: 'Me',
      providerProfile: profile,
    );

userv1.ProviderProfile _draft({
  List<String> categories = const [],
  String headline = '',
  bool area = false,
  userv1.ProviderStatus status =
      userv1.ProviderStatus.PROVIDER_STATUS_ONBOARDING,
}) =>
    userv1.ProviderProfile(
      status: status,
      categoryIds: categories,
      headline: headline,
      serviceArea: area
          ? userv1.ServiceArea(
              city: 'Bengaluru',
              centerLat: 12.9716,
              centerLng: 77.5946,
              radiusKm: 12,
            )
          : null,
    );

void main() {
  setUpAll(prepareTestEnv);

  Future<void> hub(
    WidgetTester tester, {
    required String name,
    userv1.ProviderProfile? profile,
    bool selfie = false,
    bool govId = false,
  }) {
    return captureScreen(
      tester,
      name: name,
      child: const ProviderJourneyScreen(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        identityVerificationProvider
            .overrideWith(() => _VerificationStub(selfie: selfie, govId: govId)),
        currentUserProfileProvider
            .overrideWith((ref) => Stream.value(_user(profile: profile))),
      ],
    );
  }

  Future<void> wizard(
    WidgetTester tester, {
    required String name,
    required int page,
    userv1.ProviderProfile? profile,
  }) {
    return captureScreen(
      tester,
      name: name,
      child: BecomeProDetailsFlow(initialPage: page),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        currentUserProfileProvider
            .overrideWith((ref) => Stream.value(_user(profile: profile))),
      ],
    );
  }

  testWidgets('hub — get started', (t) async {
    await hub(t, name: '40_hub_get_started');
  });

  testWidgets('hub — under review', (t) async {
    await hub(
      t,
      name: '41_hub_under_review',
      profile: _draft(
        categories: ['makeup'],
        headline: 'Bridal makeup artist',
        area: true,
        status: userv1.ProviderStatus.PROVIDER_STATUS_PENDING_REVIEW,
      ),
      selfie: true,
      govId: true,
    );
  });

  testWidgets('hub — verifying selfie (async)', (t) async {
    await captureScreen(
      t,
      name: '46_hub_verifying',
      child: const ProviderJourneyScreen(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        identityVerificationProvider.overrideWith(
          () => _VerificationStub(
            selfieStatusOverride:
                verv1.VerificationStatus.VERIFICATION_STATUS_PROCESSING,
          ),
        ),
        currentUserProfileProvider.overrideWith(
          (ref) => Stream.value(
            _user(
              profile: _draft(
                categories: ['hair'],
                headline: 'Senior hair stylist',
                area: true,
              ),
            ),
          ),
        ),
      ],
    );
  });

  testWidgets('details — services', (t) async {
    await wizard(t, name: '42_details_services', page: 0);
  });

  testWidgets('details — headline', (t) async {
    await wizard(
      t,
      name: '43_details_headline',
      page: 1,
      profile: _draft(categories: ['makeup']),
    );
  });

  testWidgets('details — work area', (t) async {
    await wizard(
      t,
      name: '44_details_area',
      page: 2,
      profile: _draft(categories: ['makeup'], headline: 'Bridal makeup artist'),
    );
  });

  testWidgets('review', (t) async {
    await captureScreen(
      t,
      name: '45_review',
      child: const ProviderReviewScreen(),
      overrides: [
        authStateProvider.overrideWith(_FakeAuthNotifier.new),
        identityVerificationProvider
            .overrideWith(() => _VerificationStub(selfie: true, govId: true)),
        currentUserProfileProvider.overrideWith(
          (ref) => Stream.value(
            _user(
              profile: _draft(
                categories: ['makeup', 'decor'],
                headline: 'Bridal makeup artist · 8 years',
                area: true,
              ),
            ),
          ),
        ),
      ],
    );
  });
}
