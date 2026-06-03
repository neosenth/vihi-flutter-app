import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/l10n/locale_provider.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/create_post/presentation/providers/video_post_provider.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/profile/presentation/providers/app_version_provider.dart';
import 'package:vihi/features/profile/presentation/screens/settings_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi/shared/providers/session_teardown_provider.dart';
import 'package:vihi/shared/widgets/bottom_nav_bar.dart';

const _stressLocales = <Locale>[
  Locale('kn', 'IN'),
  Locale('ml', 'IN'),
  Locale('ta', 'IN'),
  Locale('hi', 'IN'),
];

class _StaticLocaleNotifier extends LocaleNotifier {
  _StaticLocaleNotifier(this.locale);

  final Locale locale;

  @override
  Future<LocaleState> build() async {
    return LocaleState(locale: locale);
  }
}

class _StaticAuthStateNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    return const AuthState(status: AuthStatus.unauthenticated);
  }
}

class _NoopSessionTeardownNotifier extends SessionTeardownNotifier {
  @override
  SessionResetState build() => const SessionResetState();
}

class _StaticVideoPostNotifier extends VideoPostNotifier {
  @override
  VideoPostState build() => const VideoPostState();
}

Widget _localizedHarness({
  required Locale locale,
  required Widget home,
  List overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      localeProvider.overrideWith(() => _StaticLocaleNotifier(locale)),
      ...overrides,
    ],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.lightTheme(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

Future<void> _setCompactPhoneSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 800);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _expectNoFlutterException(WidgetTester tester, String reason) {
  final exception = tester.takeException();
  expect(exception, isNull, reason: reason);
}

void main() {
  testWidgets('settings screen does not overflow in long locales', (
    tester,
  ) async {
    await _setCompactPhoneSurface(tester);

    for (final locale in _stressLocales) {
      await tester.pumpWidget(
        _localizedHarness(
          locale: locale,
          overrides: [
            authStateProvider.overrideWith(() => _StaticAuthStateNotifier()),
            appVersionProvider.overrideWith((ref) async => 'v1.0.0'),
            sessionTeardownProvider.overrideWith(
              () => _NoopSessionTeardownNotifier(),
            ),
          ],
          home: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();
      _expectNoFlutterException(tester, 'initial settings layout in $locale');

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      _expectNoFlutterException(tester, 'scrolled settings layout in $locale');
    }
  });

  testWidgets('bottom navigation labels fit in long locales', (tester) async {
    await _setCompactPhoneSurface(tester);

    for (final locale in _stressLocales) {
      await tester.pumpWidget(
        _localizedHarness(
          locale: locale,
          overrides: [
            videoPostProvider.overrideWith(() => _StaticVideoPostNotifier()),
            notificationsUnreadCountProvider.overrideWith((ref) => 0),
          ],
          home: const Scaffold(
            bottomNavigationBar: BottomNavBar(
              currentIndex: 4,
              onTabTap: _noopTabTap,
              useLightStyle: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectNoFlutterException(tester, 'bottom nav layout in $locale');
    }
  });
}

void _noopTabTap(int index) {}
