import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

// Navigation-contract regression for the "set your location" flow.
//
// Committing a location (setActive) fires the router's refreshListenable, which
// re-resolves the current route. For the imperatively-pushed
// `/select-city?change=1` route this collapses the stack and leaves a plain
// `context.pop()` UNABLE to close the screen — the screen stays put. The fix is
// to leave deterministically with `context.go(home)` after a commit, which is
// also the correct destination (a pick always lands on Home with the new
// location). These tests pin that behavior so it can't regress.
void main() {
  GoRouter buildRouter({
    required GlobalKey<NavigatorState> rootKey,
    required bool choiceSeen,
    required ValueNotifier<int> refresh,
    required Widget Function(BuildContext, GoRouterState) homeBuilder,
    required Widget Function(BuildContext, GoRouterState) selectCityBuilder,
    String initial = '/home',
  }) {
    var seen = choiceSeen;
    return GoRouter(
      navigatorKey: rootKey,
      initialLocation: initial,
      refreshListenable: refresh,
      redirect: (context, state) {
        // The gate flips `seen` true on the first commit so the redirect
        // matches the real app once a location exists.
        if (refresh.value > 0) seen = true;
        if (!seen) {
          if (state.uri.path != '/select-city') return '/select-city';
          return null;
        }
        if (state.uri.path == '/select-city' &&
            state.uri.queryParameters['change'] != '1') {
          return '/home';
        }
        return null;
      },
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => shell,
          branches: [
            StatefulShellBranch(
              navigatorKey: GlobalKey<NavigatorState>(),
              routes: [GoRoute(path: '/home', builder: homeBuilder)],
            ),
          ],
        ),
        GoRoute(
          path: '/select-city',
          parentNavigatorKey: rootKey,
          builder: selectCityBuilder,
        ),
      ],
    );
  }

  testWidgets('change-mode: select-city closes after a pick', (tester) async {
    final rootKey = GlobalKey<NavigatorState>();
    final refresh = ValueNotifier<int>(0);

    final router = buildRouter(
      rootKey: rootKey,
      choiceSeen: true, // change mode: a location already exists
      refresh: refresh,
      homeBuilder: (_, _) => const Text('HOME'),
      selectCityBuilder: (_, _) =>
          _SelectCityStub(onCommit: () => refresh.value++),
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    rootKey.currentContext!.push('/select-city?change=1');
    await tester.pumpAndSettle();
    expect(find.text('SELECT CITY'), findsOneWidget);

    await tester.tap(find.text('USE CURRENT LOCATION'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIRM'));
    await tester.pumpAndSettle();

    expect(find.text('SELECT CITY'), findsNothing,
        reason: 'select_city must auto-close after committing a pick');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('first-launch: select-city closes after a pick', (tester) async {
    final rootKey = GlobalKey<NavigatorState>();
    final refresh = ValueNotifier<int>(0);

    final router = buildRouter(
      rootKey: rootKey,
      choiceSeen: false, // first launch: gate forces select-city
      refresh: refresh,
      homeBuilder: (_, _) => const Text('HOME'),
      selectCityBuilder: (_, _) =>
          _SelectCityStub(onCommit: () => refresh.value++),
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('SELECT CITY'), findsOneWidget);

    await tester.tap(find.text('USE CURRENT LOCATION'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIRM'));
    await tester.pumpAndSettle();

    expect(find.text('SELECT CITY'), findsNothing,
        reason: 'select_city must auto-close after committing a pick');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('header switcher sheet dismisses after a pick', (tester) async {
    final rootKey = GlobalKey<NavigatorState>();
    final refresh = ValueNotifier<int>(0);

    final router = buildRouter(
      rootKey: rootKey,
      choiceSeen: true,
      refresh: refresh,
      homeBuilder: (context, _) => Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                useRootNavigator: true,
                builder: (_) => _SwitcherSheetStub(
                  onCommit: () => refresh.value++,
                ),
              ),
              child: const Text('OPEN SWITCHER'),
            ),
          ),
        ),
      ),
      selectCityBuilder: (_, _) => const SizedBox(),
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN SWITCHER'));
    await tester.pumpAndSettle();
    expect(find.text('SWITCHER'), findsOneWidget);

    await tester.tap(find.text('USE CURRENT LOCATION'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIRM'));
    await tester.pumpAndSettle();

    expect(find.text('SWITCHER'), findsNothing,
        reason: 'switcher sheet must dismiss after committing a pick');
    expect(find.text('OPEN SWITCHER'), findsOneWidget);
  });
}

/// Mirrors select_city: open the map picker (raw rootNavigator push), then on a
/// committed result fire the refresh (setActive) and leave with `go(home)`.
class _SelectCityStub extends StatelessWidget {
  const _SelectCityStub({required this.onCommit});

  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('SELECT CITY'),
            ElevatedButton(
              onPressed: () async {
                final result = await Navigator.of(context, rootNavigator: true)
                    .push<String>(
                  MaterialPageRoute(builder: (_) => const _PickerStub()),
                );
                if (result == null) return;
                if (!context.mounted) return;
                await Future<void>(() => onCommit()); // setActive async gap
                if (!context.mounted) return;
                context.go('/home'); // deterministic leave (the fix)
              },
              child: const Text('USE CURRENT LOCATION'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mirrors the header switcher: pick then dismiss the modal sheet.
class _SwitcherSheetStub extends StatelessWidget {
  const _SwitcherSheetStub({required this.onCommit});

  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('SWITCHER'),
        ElevatedButton(
          onPressed: () async {
            final result = await Navigator.of(context, rootNavigator: true)
                .push<String>(
              MaterialPageRoute(builder: (_) => const _PickerStub()),
            );
            if (result == null) return;
            if (!context.mounted) return;
            await Future<void>(() => onCommit());
            if (!context.mounted) return;
            Navigator.of(context).pop(); // dismiss the sheet
          },
          child: const Text('USE CURRENT LOCATION'),
        ),
      ],
    );
  }
}

class _PickerStub extends StatelessWidget {
  const _PickerStub();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop('picked-location'),
          child: const Text('CONFIRM'),
        ),
      ),
    );
  }
}
