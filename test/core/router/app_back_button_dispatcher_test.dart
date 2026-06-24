import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/router/app_back_button_dispatcher.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/core/router/shell_path_holder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  GoRouter buildShellRouter(String initial) => GoRouter(
    initialLocation: initial,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const SizedBox.shrink(),
      ),
      GoRoute(
        path: AppRoutes.takes,
        builder: (context, state) => const SizedBox.shrink(),
      ),
      GoRoute(
        path: AppRoutes.bookings,
        builder: (context, state) => const SizedBox.shrink(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const SizedBox.shrink(),
      ),
    ],
  );

  testWidgets('second back press on home requests app exit', (tester) async {
    ShellPathHolder.currentPath = AppRoutes.home;
    addTearDown(() => ShellPathHolder.currentPath = null);

    final router = buildShellRouter(AppRoutes.home);
    addTearDown(router.dispose);

    var snackbarCalls = 0;
    var exitCalls = 0;
    final dispatcher = AppBackButtonDispatcher(
      getRouter: () => router,
      onShowExitSnackbar: () => snackbarCalls++,
      onRequestExit: () async {
        exitCalls++;
      },
    );
    addTearDown(dispatcher.dispose);

    expect(await dispatcher.didPopRoute(), isTrue);
    expect(snackbarCalls, 1);
    expect(exitCalls, 0);

    expect(await dispatcher.didPopRoute(), isTrue);
    expect(snackbarCalls, 1);
    expect(exitCalls, 1);
  });

  testWidgets('back press on a secondary tab root navigates to home', (
    tester,
  ) async {
    ShellPathHolder.currentPath = AppRoutes.account;
    addTearDown(() => ShellPathHolder.currentPath = null);

    final router = buildShellRouter(AppRoutes.account);
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    final dispatcher = AppBackButtonDispatcher(
      getRouter: () => router,
      onShowExitSnackbar: () {},
      onRequestExit: () async {},
    );
    addTearDown(dispatcher.dispose);

    expect(await dispatcher.didPopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, AppRoutes.home);
  });
}
