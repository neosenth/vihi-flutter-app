import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi/shared/providers/guest_account_gate.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

/// Phase 4 — the deferred login wall. `requireAccount` is the single boundary a
/// guest crosses when they try to add to the cart; it must (1) bounce a guest to
/// the login entry, (2) persist a single-consume resume route to come back to,
/// and (3) let an account-holder straight through. Proven end-to-end with the
/// REAL guard + REAL `AuthStorage` over an in-memory keychain.
void main() {
  late _InMemorySecureStorage storage;

  setUp(() => storage = _InMemorySecureStorage());

  Widget harness(AuthStateNotifier Function() auth, void Function(bool) onResult) {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => Consumer(
            builder: (context, ref, _) {
              // Mirror the real app, where auth is watched widely so it is
              // resolved (not AsyncLoading) by the time the guard reads it.
              ref.watch(authStateProvider);
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async => onResult(
                      await requireAccount(
                        ref,
                        context,
                        resumeRoute: '/pro/p1/service/s1?addPkg=pkg1',
                      ),
                    ),
                    child: const Text('add'),
                  ),
                ),
              );
            },
          ),
        ),
        GoRoute(
          path: AppRoutes.phone,
          builder: (_, _) => const Scaffold(body: Text('LOGIN')),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        authStateProvider.overrideWith(auth),
        secureStorageProvider.overrideWithValue(storage),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('guest is walled to login and the resume route is persisted', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(harness(_GuestNotifier.new, (r) => result = r));
    await tester.pumpAndSettle();

    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();

    expect(result, isFalse, reason: 'caller must stop — the wall fired');
    expect(find.text('LOGIN'), findsOneWidget, reason: 'routed to login entry');
    expect(
      storage.store[AuthStorageKeys.pendingResumeRoute],
      '/pro/p1/service/s1?addPkg=pkg1',
      reason: 'single-consume resume target persisted for after login',
    );
  });

  testWidgets('account-holder passes straight through (no wall, no persist)', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(harness(_AuthedNotifier.new, (r) => result = r));
    await tester.pumpAndSettle();

    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();

    expect(result, isTrue, reason: 'authenticated → proceed to the slot picker');
    expect(find.text('LOGIN'), findsNothing, reason: 'never routed to login');
    expect(
      storage.store.containsKey(AuthStorageKeys.pendingResumeRoute),
      isFalse,
      reason: 'nothing to resume — no wall fired',
    );
  });
}

class _GuestNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async => const AuthState(status: AuthStatus.guest);
}

class _AuthedNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async =>
      AuthState(status: AuthStatus.authenticated, user: User(id: 'u1'));
}

/// Minimal in-memory keychain so the guard's real `AuthStorage` writes/reads land
/// somewhere we can assert on.
class _InMemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> store = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => store[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      store.remove(key);
    } else {
      store[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => store.remove(key);
}
