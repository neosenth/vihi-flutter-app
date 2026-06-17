// Pivot-audit screenshots (extras): settings hub, identity verification,
// quotes hub, notifications, chat inbox, and discover. Data-bound screens are
// rendered by overriding their state notifiers with mock data. The
// connectivity_plus platform channels are stubbed so providers that build the
// api client / network-recovery service don't throw in the test environment.
import 'dart:async';

import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userpb;
import 'package:vihi_api/verification/v1/verification.pb.dart' as verv1;

import 'package:vihi/core/services/permission_service.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_permission_provider.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:vihi/features/profile/presentation/screens/settings_screen.dart';
import 'package:vihi/features/quotes/presentation/providers/quotes_hub_providers.dart';
import 'package:vihi/features/quotes/presentation/screens/quotes_hub_screen.dart';
import 'package:vihi/features/search/domain/entities/discover_home_data.dart';
import 'package:vihi/features/search/presentation/providers/discover_home_provider.dart';
import 'package:vihi/features/search/presentation/screens/discover_screen.dart';
import 'package:vihi/features/verification/presentation/providers/identity_verification_provider.dart';
import 'package:vihi/features/verification/presentation/screens/identity_verification_screen.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';

import '_harness.dart';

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

Override _authOverride(String userId) =>
    authStateProvider.overrideWith(() => _FakeAuthNotifier(userId));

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

/// Verification overview with selfie verified + Aadhaar pending.
class _StubVerificationNotifier extends IdentityVerificationNotifier {
  @override
  IdentityVerificationState build() => IdentityVerificationState(
    isLoading: false,
    summary: verv1.UserVerificationSummary(
      userId: 'me',
      selfieStatus: verv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED,
      governmentIdStatus:
          verv1.VerificationStatus.VERIFICATION_STATUS_NOT_STARTED,
      governmentIdRequired: true,
      governmentIdRequiredAfterGigs: 5,
      completedGigsAsProCount: 3,
    ),
  );
}

/// Quotes hub "received" tab populated with a couple of gigs that got quotes.
class _StubReceivedQuoteGigsNotifier extends ReceivedQuoteGigsNotifier {
  @override
  ReceivedQuoteGigsState build() => ReceivedQuoteGigsState(
    isLoading: false,
    hasMore: false,
    totalGigCount: 2,
    pendingGigCount: 1,
    gigs: [
      gigv1.ReceivedQuoteGigSummary(
        gigId: 'g1',
        contentId: 'c1',
        gigTitle: 'Fix leaking kitchen sink & tap',
        state: gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_PENDING,
        activeQuoteCount: 3,
        bestQuoteAmount: fixnum.Int64(45000),
        currency: 'INR',
        latestQuoteAt: fixnum.Int64(
          DateTime.now()
              .subtract(const Duration(hours: 2))
              .millisecondsSinceEpoch,
        ),
      ),
      gigv1.ReceivedQuoteGigSummary(
        gigId: 'g2',
        contentId: 'c2',
        gigTitle: 'Paint two bedroom walls',
        state: gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_ACCEPTED,
        activeQuoteCount: 5,
        bestQuoteAmount: fixnum.Int64(120000),
        currency: 'INR',
        latestQuoteAt: fixnum.Int64(
          DateTime.now()
              .subtract(const Duration(days: 1))
              .millisecondsSinceEpoch,
        ),
      ),
    ],
  );
}

void main() {
  setUpAll(() async {
    await prepareTestEnv();
    _stubConnectivity();
  });

  // 14 — settings hub.
  testWidgets('14 settings', (tester) async {
    await captureScreen(
      tester,
      name: '14_settings',
      overrides: [_authOverride('me')],
      child: const SettingsScreen(),
    );
  });

  // 12 — identity verification overview (selfie verified, Aadhaar pending).
  testWidgets('12 verification', (tester) async {
    await captureScreen(
      tester,
      name: '12_verification',
      overrides: [
        _authOverride('me'),
        identityVerificationProvider.overrideWith(
          _StubVerificationNotifier.new,
        ),
      ],
      child: const IdentityVerificationScreen(),
    );
  });

  // 11 — quotes hub (received quotes on your gigs).
  testWidgets('11 quotes hub', (tester) async {
    await captureScreen(
      tester,
      name: '11_quotes_hub',
      overrides: [
        _authOverride('me'),
        receivedQuoteGigsProvider.overrideWith(
          _StubReceivedQuoteGigsNotifier.new,
        ),
      ],
      child: const QuotesHubScreen(),
    );
  });

  // NOTE: 10_inbox (InboxScreen) could not be captured with this harness:
  // InboxScreen.build calls GoRouterState.of(context) (to read the
  // ?shareContentId query param), which throws "no GoRouterState above the
  // current context" because the harness mounts screens under a plain
  // MaterialApp, not MaterialApp.router. A GoRouter context cannot be injected
  // via the captured child subtree (the lookup walks above it). The
  // _conversation() helper + mock data are kept below for a future router-aware
  // harness.

  // 15 — notifications feed (empty state + filter chips). Permission granted so
  // the screen doesn't query a platform permission plugin.
  testWidgets('15 notifications', (tester) async {
    await captureScreen(
      tester,
      name: '15_notifications',
      overrides: [
        _authOverride('me'),
        notificationPermissionStatusProvider.overrideWith(
          (ref) async => PermissionAccessStatus.granted,
        ),
        notificationsNotifierProvider.overrideWith(
          _StubNotificationsNotifier.new,
        ),
      ],
      child: const NotificationsScreen(),
    );
  });

  // 13 — discover / search home (search entry + scaffold).
  testWidgets('13 search discover', (tester) async {
    await captureScreen(
      tester,
      name: '13_search_discover',
      overrides: [
        _authOverride('me'),
        discoverHomeProvider.overrideWith(_StubDiscoverNotifier.new),
      ],
      child: const DiscoverScreen(),
    );
  });
}

/// Notifications with an empty (already-loaded) list so the screen renders the
/// header + filter chips + empty state rather than a loading spinner.
class _StubNotificationsNotifier extends NotificationsNotifier {
  @override
  NotificationsState build() => const NotificationsState(
    isLoading: false,
    hasMore: false,
    alerts: [],
    unreadCount: 0,
  );
}

/// Discover home in a loaded (empty-sections) state so the screen renders its
/// scaffold + search entry without performing a network fetch. Returns the
/// value synchronously so the AsyncNotifier resolves to data immediately
/// (no loading-skeleton frame, which has a transient paint issue when empty).
class _StubDiscoverNotifier extends DiscoverHomeNotifier {
  @override
  FutureOr<DiscoverHomeData> build() => const DiscoverHomeData();
}
