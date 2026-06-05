import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/router/app_router.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/first_use_assistance/data/first_use_assistance_repository.dart';
import 'package:vihi/features/first_use_assistance/domain/first_use_intent.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/main.dart' as app_main;
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

class _AuthenticatedAuthStateNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    return AuthState(
      status: AuthStatus.authenticated,
      onboardingCompleted: true,
      user: User(id: 'user-1', username: 'suresh', firstName: 'Suresh'),
      username: 'suresh',
      displayName: 'Suresh Paul',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets(
    'authenticated users with no local first-use choice are routed to first-use',
    (tester) async {
      await tester.pumpWidget(_buildRouterHarness(database));
      await tester.pumpAndSettle();

      expect(find.text('ViHi makes everyday help easy'), findsOneWidget);
      expect(find.text('Post a task'), findsOneWidget);
      expect(find.text('Find work nearby'), findsOneWidget);
    },
  );

  testWidgets('first-use choice screen fits regular mobile heights', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildRouterHarness(database));
    await tester.pumpAndSettle();

    expect(find.text('ViHi makes everyday help easy'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('first-use-get-help-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('first-use-find-work-card')),
      findsOneWidget,
    );
    expect(find.byIcon(Iconsax.arrow_right_copy), findsNothing);
    expect(find.byIcon(Iconsax.arrow_right_3_copy), findsNothing);
    expect(tester.takeException(), isNull);

    final findWorkCardBottom = tester
        .getBottomLeft(find.byKey(const ValueKey('first-use-find-work-card')))
        .dy;
    expect(findWorkCardBottom, lessThanOrEqualTo(844));
  });

  testWidgets('first-use choice screen remains safe on tight mobile heights', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 720);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildRouterHarness(database));
    await tester.pumpAndSettle();

    expect(find.text('ViHi makes everyday help easy'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('first-use-get-help-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('first-use-find-work-card')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'first-use resumes the selected client intro when not completed',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await FirstUseAssistanceRepository(
        database,
      ).selectIntent(FirstUseIntent.getHelp);

      await tester.pumpWidget(_buildRouterHarness(database));
      await tester.pumpAndSettle();

      expect(
        find.text('Show the work you need done. Get offers faster.'),
        findsOneWidget,
      );
      expect(find.text('Show me around'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('client intro back returns to first-use role choice', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await FirstUseAssistanceRepository(
      database,
    ).selectIntent(FirstUseIntent.getHelp);

    await tester.pumpWidget(_buildRouterHarness(database));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();

    expect(find.text('ViHi makes everyday help easy'), findsOneWidget);
    expect(find.text('Post a task'), findsOneWidget);
    expect(find.text('Find work nearby'), findsOneWidget);
  });

  testWidgets('first-use resumes the selected pro intro when not completed', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await FirstUseAssistanceRepository(
      database,
    ).selectIntent(FirstUseIntent.findWork);

    await tester.pumpWidget(_buildRouterHarness(database));
    await tester.pumpAndSettle();

    expect(find.text('Find nearby work you can do'), findsOneWidget);
    expect(find.text('Browse requests'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pro intro back returns to first-use role choice', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await FirstUseAssistanceRepository(
      database,
    ).selectIntent(FirstUseIntent.findWork);

    await tester.pumpWidget(_buildRouterHarness(database));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();

    expect(find.text('ViHi makes everyday help easy'), findsOneWidget);
    expect(find.text('Post a task'), findsOneWidget);
    expect(find.text('Find work nearby'), findsOneWidget);
  });
}

Widget _buildRouterHarness(AppDatabase database) {
  return ProviderScope(
    overrides: [
      app_main.initialAuthStatusProvider.overrideWithValue(
        AuthStatus.authenticated,
      ),
      authStateProvider.overrideWith(_AuthenticatedAuthStateNotifier.new),
      appDatabaseProvider.overrideWithValue(database),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final router = ref.watch(appRouterProvider);
        return MaterialApp.router(
          theme: AppTheme.lightTheme(const Locale('en', 'IN')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        );
      },
    ),
  );
}
