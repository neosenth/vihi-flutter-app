import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/l10n/locale_provider.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/profile/presentation/providers/app_version_provider.dart';
import 'package:vihi/features/profile/presentation/screens/settings_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi/shared/providers/session_teardown_provider.dart';
import 'package:vihi/shared/widgets/logout_card.dart';

class _StaticLocaleNotifier extends LocaleNotifier {
  _StaticLocaleNotifier(this.locale);

  final Locale locale;

  @override
  Future<LocaleState> build() async {
    return LocaleState(locale: locale);
  }

  @override
  Future<void> setLocale(Locale nextLocale) async {
    state = AsyncValue.data(LocaleState(locale: nextLocale));
  }
}

class _FakeSessionTeardownNotifier extends SessionTeardownNotifier {
  _FakeSessionTeardownNotifier(this.logoutCompleter);

  final Completer<void> logoutCompleter;
  int logoutCalls = 0;

  @override
  SessionResetState build() => const SessionResetState();

  @override
  Future<void> logout({
    required LogoutReason reason,
    bool attemptRemoteRevoke = true,
  }) async {
    logoutCalls++;
    await logoutCompleter.future;
  }
}

class _StaticAuthStateNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    return const AuthState(status: AuthStatus.unauthenticated);
  }
}

Widget _buildHarness(_FakeSessionTeardownNotifier notifier) {
  return ProviderScope(
    overrides: [
      localeProvider.overrideWith(
        () => _StaticLocaleNotifier(const Locale('en', 'IN')),
      ),
      authStateProvider.overrideWith(() => _StaticAuthStateNotifier()),
      appVersionProvider.overrideWith((ref) async => 'v1.0.0'),
      sessionTeardownProvider.overrideWith(() => notifier),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme(const Locale('en', 'IN')),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SettingsScreen(),
    ),
  );
}

// Logout moved off Settings onto the Account screen (extracted to the shared
// LogoutCard). The dialog-behaviour coverage now exercises that widget directly.
Widget _buildLogoutCardHarness(_FakeSessionTeardownNotifier notifier) {
  return ProviderScope(
    overrides: [sessionTeardownProvider.overrideWith(() => notifier)],
    child: MaterialApp(
      theme: AppTheme.lightTheme(const Locale('en', 'IN')),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: Consumer(
          builder: (context, ref, _) => LogoutCard(
            onTap: () => showLogoutConfirmation(context, ref),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('debug settings expose onboarding restart action', (
    tester,
  ) async {
    final logoutCompleter = Completer<void>();
    final notifier = _FakeSessionTeardownNotifier(logoutCompleter);

    await tester.pumpWidget(_buildHarness(notifier));
    await tester.pump();

    expect(kDebugMode, isTrue);
    expect(find.text('Developer'), findsOneWidget);
    expect(find.text('Restart onboarding flow'), findsOneWidget);

    logoutCompleter.complete();
  });

  testWidgets('slim preferences: privacy before app update, no migrated rows', (
    tester,
  ) async {
    final logoutCompleter = Completer<void>();
    final notifier = _FakeSessionTeardownNotifier(logoutCompleter);

    await tester.pumpWidget(_buildHarness(notifier));
    await tester.pump();

    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('App update'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Privacy')).dy,
      lessThan(tester.getTopLeft(find.text('App update')).dy),
    );
    // These moved to the Account screen — no longer in Settings.
    expect(find.text('Notification'), findsNothing);
    expect(find.text('Language'), findsNothing);
    expect(find.text('Appearance'), findsNothing);
    expect(find.text('Help & Support'), findsNothing);
    expect(find.text('Logout'), findsNothing);

    logoutCompleter.complete();
  });

  testWidgets(
    'logout dialog blocks dismissal and disables actions on confirm',
    (tester) async {
      final logoutCompleter = Completer<void>();
      final notifier = _FakeSessionTeardownNotifier(logoutCompleter);

      await tester.pumpWidget(_buildLogoutCardHarness(notifier));
      await tester.pump();

      await tester.tap(find.text('Logout').first);
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to logout?'), findsOneWidget);

      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to logout?'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to logout?'), findsOneWidget);

      await tester.tap(find.text('Logout').last);
      await tester.pump();

      expect(notifier.logoutCalls, 1);
      expect(find.text('Are you sure you want to logout?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(find.text('Are you sure you want to logout?'), findsOneWidget);

      logoutCompleter.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Are you sure you want to logout?'), findsNothing);
    },
  );
}
