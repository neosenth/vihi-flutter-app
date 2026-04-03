import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/router/app_back_button_dispatcher.dart';
import 'package:vihi/core/router/shell_path_holder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('second back press on feed requests app exit', (tester) async {
    ShellPathHolder.currentPath = '/feed';
    addTearDown(() => ShellPathHolder.currentPath = null);

    final router = GoRouter(
      initialLocation: '/feed',
      routes: <RouteBase>[
        GoRoute(
          path: '/feed',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const SizedBox.shrink(),
        ),
      ],
    );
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
}
