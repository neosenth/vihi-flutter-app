import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/foreground_sync_coordinator.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

class _StaticAuthStateNotifier extends AuthStateNotifier {
  _StaticAuthStateNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

void main() {
  test('push-open sync runs all actions and forwards push payload', () async {
    var now = DateTime(2026, 3, 26, 12, 0, 0);
    var notificationsCalls = 0;
    var inboxCalls = 0;
    var chatCalls = 0;
    var viewerLocationCalls = 0;
    final order = <String>[];
    Map<String, String>? lastPushData;

    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(
          () => _StaticAuthStateNotifier(
            AuthState(
              status: AuthStatus.authenticated,
              user: User(id: 'user-1'),
            ),
          ),
        ),
        foregroundSyncClockProvider.overrideWith(
          (ref) =>
              () => now,
        ),
        foregroundSyncConnectivityRestoredProvider.overrideWith(
          (ref) => const Stream<void>.empty(),
        ),
        notificationsForegroundSyncActionProvider.overrideWith((ref) {
          return () async {
            notificationsCalls++;
            order.add('notifications');
          };
        }),
        inboxForegroundSyncActionProvider.overrideWith((ref) {
          return () async {
            inboxCalls++;
            order.add('inbox');
          };
        }),
        activeChatForegroundSyncActionProvider.overrideWith((ref) {
          return ({Map<String, String>? pushData}) async {
            chatCalls++;
            order.add('chat');
            lastPushData = pushData;
          };
        }),
        viewerLocationForegroundSyncActionProvider.overrideWith((ref) {
          return () async {
            viewerLocationCalls++;
            order.add('viewer_location');
          };
        }),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(foregroundSyncCoordinatorProvider)
        .requestForegroundSync(
          reason: ForegroundSyncReason.pushOpen,
          pushData: const {'type': 'chat', 'conversation_id': 'conv-1'},
        );

    expect(notificationsCalls, 1);
    expect(inboxCalls, 1);
    expect(chatCalls, 1);
    expect(viewerLocationCalls, 1);
    expect(order, ['viewer_location', 'notifications', 'inbox', 'chat']);
    expect(lastPushData?['conversation_id'], 'conv-1');
  });

  test(
    'foreground resume sync is throttled but push-open bypasses throttle',
    () async {
      var now = DateTime(2026, 3, 26, 12, 30, 0);
      var notificationsCalls = 0;
      var viewerLocationCalls = 0;

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            () => _StaticAuthStateNotifier(
              AuthState(
                status: AuthStatus.authenticated,
                user: User(id: 'user-1'),
              ),
            ),
          ),
          foregroundSyncClockProvider.overrideWith(
            (ref) =>
                () => now,
          ),
          foregroundSyncConnectivityRestoredProvider.overrideWith(
            (ref) => const Stream<void>.empty(),
          ),
          notificationsForegroundSyncActionProvider.overrideWith((ref) {
            return () async {
              notificationsCalls++;
            };
          }),
          inboxForegroundSyncActionProvider.overrideWith((ref) {
            return () async {};
          }),
          activeChatForegroundSyncActionProvider.overrideWith((ref) {
            return ({Map<String, String>? pushData}) async {};
          }),
          viewerLocationForegroundSyncActionProvider.overrideWith((ref) {
            return () async {
              viewerLocationCalls++;
            };
          }),
        ],
      );
      addTearDown(container.dispose);

      final coordinator = container.read(foregroundSyncCoordinatorProvider);
      await coordinator.requestForegroundSync(
        reason: ForegroundSyncReason.foregroundResume,
      );
      await coordinator.requestForegroundSync(
        reason: ForegroundSyncReason.foregroundResume,
      );
      expect(notificationsCalls, 1);
      expect(viewerLocationCalls, 1);

      now = now.add(const Duration(seconds: 10));
      await coordinator.requestForegroundSync(
        reason: ForegroundSyncReason.pushOpen,
        pushData: const {'type': 'chat'},
      );
      expect(notificationsCalls, 2);
      expect(viewerLocationCalls, 2);

      now = now.add(const Duration(seconds: 16));
      await coordinator.requestForegroundSync(
        reason: ForegroundSyncReason.foregroundResume,
      );
      expect(notificationsCalls, 3);
      expect(viewerLocationCalls, 3);
    },
  );
}
