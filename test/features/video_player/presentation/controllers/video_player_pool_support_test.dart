import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_player/presentation/controllers/video_player_pool_support.dart';

void main() {
  test('owner registry supports acquire suspend transfer and release', () {
    final registry = VideoPlayerPoolOwnerRegistry();

    expect(registry.acquire('feed'), isTrue);
    expect(registry.activeOwnerId, 'feed');
    expect(registry.isActiveOwner('feed'), isTrue);
    final feedEpoch = registry.epoch;

    expect(registry.acquire('feed'), isFalse);
    expect(registry.epoch, feedEpoch);

    expect(registry.suspend('feed'), isTrue);
    expect(registry.isActiveOwner('feed'), isFalse);
    final suspendedEpoch = registry.epoch;
    expect(suspendedEpoch, greaterThan(feedEpoch));

    expect(registry.acquire('shared'), isTrue);
    expect(registry.activeOwnerId, 'shared');
    expect(registry.isActiveOwner('shared'), isTrue);
    expect(registry.isActiveOwner('feed'), isFalse);

    expect(registry.release('feed'), isFalse);
    expect(registry.release('shared'), isTrue);
    expect(registry.activeOwnerId, isNull);
    expect(registry.canMutate('shared'), isFalse);
  });

  test('warmup order prioritizes next item before farther neighbors', () {
    final ordered = buildWarmupSlotOrder(
      currentSlot: 2,
      slots: const [0, 1, 3, 4],
    );

    expect(ordered, const [3, 1, 4, 0]);
  });

  test('warmup order stays deterministic at the start of the window', () {
    final ordered = buildWarmupSlotOrder(
      currentSlot: 0,
      slots: const [4, 1, 3, 2],
    );

    expect(ordered, const [1, 2, 3, 4]);
  });
}
