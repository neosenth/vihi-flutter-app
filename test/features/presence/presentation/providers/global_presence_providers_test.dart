import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi/features/presence/presentation/providers/global_presence_providers.dart';

void main() {
  group('PresenceWatchRegistryNotifier', () {
    test('tracks the union of watched user ids across tokens', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(presenceWatchRegistryProvider.notifier);
      notifier.register('screen-a', {'u1', 'u2'});
      notifier.register('screen-b', {'u2', 'u3'});

      expect(container.read(watchedPresenceUserIdsProvider), {
        'u1',
        'u2',
        'u3',
      });

      notifier.unregister('screen-a');

      expect(container.read(watchedPresenceUserIdsProvider), {'u2', 'u3'});
    });

    test('normalizes empty and whitespace-only ids away', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(presenceWatchRegistryProvider.notifier);
      notifier.register('screen-a', {'  u1  ', '', '   '});

      expect(container.read(watchedPresenceUserIdsProvider), {'u1'});
    });
  });
}
