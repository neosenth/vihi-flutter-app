import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi/features/chat/domain/presence_state.dart';
import 'package:vihi/features/chat/presentation/providers/presence_store.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

void main() {
  group('PresenceStoreNotifier', () {
    test(
      'applies online, offline, and unknown entries from global snapshots',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(presenceStoreProvider.notifier).applyEntries([
          userv1.PresenceEntry(
            userId: 'online-user',
            state: userv1.PresenceState.PRESENCE_STATE_ONLINE,
          ),
          userv1.PresenceEntry(
            userId: 'offline-user',
            state: userv1.PresenceState.PRESENCE_STATE_OFFLINE,
            lastActiveAtMs: Int64(1700000000000),
          ),
          userv1.PresenceEntry(
            userId: 'unknown-user',
            state: userv1.PresenceState.PRESENCE_STATE_UNKNOWN,
          ),
        ]);

        expect(
          container.read(presenceForUserProvider('online-user')),
          const PresenceOnline(),
        );

        final offline = container.read(presenceForUserProvider('offline-user'));
        expect(offline, isA<PresenceLastSeen>());
        expect(
          (offline as PresenceLastSeen).at,
          DateTime.fromMillisecondsSinceEpoch(1700000000000),
        );

        expect(
          container.read(presenceForUserProvider('unknown-user')),
          const PresenceUnknown(),
        );
      },
    );

    test('downgrades only online users to unknown on reconnect', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(presenceStoreProvider.notifier);
      notifier.setOnline('online-user');
      notifier.setOffline('offline-user', 1700000000000);

      notifier.downgradeOnlineToUnknown();

      expect(
        container.read(presenceForUserProvider('online-user')),
        const PresenceUnknown(),
      );
      expect(
        container.read(presenceForUserProvider('offline-user')),
        isA<PresenceLastSeen>(),
      );
    });
  });
}
