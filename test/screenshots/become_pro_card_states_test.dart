// Provider-onboarding screenshots: the status-aware "Become a pro" Account card
// across its full lifecycle (none → onboarding → pending → rejected → blocked →
// suspended → live) plus the one-time pro welcome screen. The card derives its
// state from currentUserProfileProvider's provider facet, so each capture just
// overrides that provider with a user at the relevant status.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/theme/vihi_colors.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/provider_account/presentation/screens/provider_welcome_screen.dart';
import 'package:vihi/features/provider_account/presentation/widgets/become_pro_card.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_harness.dart';

userv1.User _user({
  userv1.ProviderStatus? status,
  String reason = '',
}) {
  final user = userv1.User(id: 'me', username: 'me_user', firstName: 'Me');
  if (status != null) {
    user
      ..isProvider = status == userv1.ProviderStatus.PROVIDER_STATUS_LIVE
      ..providerProfile = userv1.ProviderProfile(
        status: status,
        headline: 'Bridal makeup artist · 8 years',
        categoryIds: ['makeup'],
        statusReason: reason,
      );
  }
  return user;
}

/// Hosts the card on a themed screen so it captures with a real background.
/// A ListView mirrors the card's real home (the Account screen) — an unbounded
/// main-axis so the card shrink-wraps to its content instead of stretching.
Widget _host() => Builder(
  builder: (context) => Scaffold(
    backgroundColor: context.colors.bg,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: const [BecomeProCard()],
      ),
    ),
  ),
);

void main() {
  setUpAll(prepareTestEnv);

  Future<void> cardState(
    WidgetTester tester, {
    required String name,
    userv1.ProviderStatus? status,
    String reason = '',
  }) {
    return captureScreen(
      tester,
      name: name,
      child: _host(),
      overrides: [
        currentUserProfileProvider.overrideWith(
          (ref) => Stream.value(_user(status: status, reason: reason)),
        ),
      ],
    );
  }

  testWidgets('become-pro card · none', (tester) async {
    await cardState(tester, name: '30_become_pro_none');
  });

  testWidgets('become-pro card · onboarding', (tester) async {
    await cardState(
      tester,
      name: '31_become_pro_onboarding',
      status: userv1.ProviderStatus.PROVIDER_STATUS_ONBOARDING,
    );
  });

  testWidgets('become-pro card · pending', (tester) async {
    await cardState(
      tester,
      name: '32_become_pro_pending',
      status: userv1.ProviderStatus.PROVIDER_STATUS_PENDING_REVIEW,
    );
  });

  testWidgets('become-pro card · rejected', (tester) async {
    await cardState(
      tester,
      name: '33_become_pro_rejected',
      status: userv1.ProviderStatus.PROVIDER_STATUS_REJECTED,
      reason: 'Your selfie was blurry — please retake it in good lighting.',
    );
  });

  testWidgets('become-pro card · blocked', (tester) async {
    await cardState(
      tester,
      name: '34_become_pro_blocked',
      status: userv1.ProviderStatus.PROVIDER_STATUS_BLOCKED,
    );
  });

  testWidgets('become-pro card · live (switch to pro)', (tester) async {
    await cardState(
      tester,
      name: '35_become_pro_live',
      status: userv1.ProviderStatus.PROVIDER_STATUS_LIVE,
    );
  });

  testWidgets('pro welcome screen', (tester) async {
    await captureScreen(
      tester,
      name: '36_provider_welcome',
      child: const ProviderWelcomeScreen(),
    );
  });
}
