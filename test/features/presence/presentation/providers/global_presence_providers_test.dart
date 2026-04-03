import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/presence/presentation/providers/global_presence_providers.dart';

Future<void> _flushAsyncWork() async {
  await Future<void>.delayed(Duration.zero);
}

void main() {
  group('PresenceDemandController', () {
    test('tracks the union of watched user ids across scopes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(
        presenceDemandControllerProvider.notifier,
      );
      notifier.replaceScope('screen-a', {'u1', 'u2'});
      notifier.replaceScope('screen-b', {'u2', 'u3'});

      expect(container.read(watchedPresenceUserIdsProvider), {
        'u1',
        'u2',
        'u3',
      });

      notifier.clearScope('screen-a');

      expect(container.read(watchedPresenceUserIdsProvider), {'u2', 'u3'});
    });

    test('normalizes empty ids away and clears empty scopes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(
        presenceDemandControllerProvider.notifier,
      );
      notifier.replaceScope('screen-a', {'  u1  ', '', '   '});
      notifier.replaceScope('screen-a', const <String>{});

      expect(container.read(presenceDemandControllerProvider), isEmpty);
      expect(container.read(watchedPresenceUserIdsProvider), isEmpty);
    });
  });

  group('PresenceStaticDemandNotifier', () {
    test('registers and clears scope demand asynchronously', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final args = PresenceStaticDemandArgs(
        scopeId: 'profile:user-1',
        userIds: [' user-1 '],
      );
      final subscription = container.listen<Set<String>>(
        presenceStaticDemandProvider(args),
        (_, _) {},
        fireImmediately: true,
      );

      await _flushAsyncWork();
      expect(container.read(watchedPresenceUserIdsProvider), {'user-1'});

      subscription.close();
      await _flushAsyncWork();
      expect(container.read(watchedPresenceUserIdsProvider), isEmpty);
    });
  });

  group('PresenceViewportDemandNotifier', () {
    test('watches visible rows with a +/- 6 row buffer', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final subscription = container.listen<PresenceViewportDemandState>(
        presenceViewportDemandProvider('discover'),
        (_, _) {},
        fireImmediately: true,
      );
      final notifier = container.read(
        presenceViewportDemandProvider('discover').notifier,
      );
      final orderedUserIds = List<String>.generate(
        20,
        (index) => 'user-$index',
      );

      notifier.setOrderedUserIds(orderedUserIds);
      notifier.setIndexVisible(10, true);

      await Future<void>.delayed(
        kPresenceViewportDebounce + const Duration(milliseconds: 25),
      );

      expect(
        container.read(watchedPresenceUserIdsProvider),
        orderedUserIds.sublist(4, 17).toSet(),
      );

      subscription.close();
      await _flushAsyncWork();
      expect(container.read(watchedPresenceUserIdsProvider), isEmpty);
    });
  });
}
