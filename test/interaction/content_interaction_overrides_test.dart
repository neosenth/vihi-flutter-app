import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi/features/interaction/presentation/content_interaction_overrides.dart';

void main() {
  group('ContentInteractionOverridesNotifier', () {
    test('decrementCommentCount clamps at zero', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(
        contentInteractionOverridesProvider.notifier,
      );

      notifier.decrementCommentCount('video-1', currentCount: 0, amount: 3);

      final state = container.read(
        contentInteractionOverridesProvider,
      )['video-1'];
      expect(state, isNotNull);
      expect(state!.commentCount, 0);
    });

    test('setCommentCount and setCommented override server snapshot', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(
        contentInteractionOverridesProvider.notifier,
      );

      notifier.setCommentCount('video-2', 42);
      notifier.setCommented('video-2', isCommented: true);

      final state = container.read(
        contentInteractionOverridesProvider,
      )['video-2'];
      expect(state, isNotNull);
      expect(state!.commentCount, 42);
      expect(state.isCommented, isTrue);
    });

    test('incrementViewCount layers local view count over server state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(
        contentInteractionOverridesProvider.notifier,
      );

      notifier.incrementViewCount('video-3', currentCount: 9);
      notifier.incrementViewCount('video-3', currentCount: 9);

      final state = container.read(
        contentInteractionOverridesProvider,
      )['video-3'];
      expect(state, isNotNull);
      expect(state!.viewCount, 11);
    });
  });
}
