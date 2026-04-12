import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi/features/feed/domain/content_presentation_override.dart';
import 'package:vihi/features/feed/presentation/providers/content_presentation_overrides.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

void main() {
  test('setOverride merges fields and clearOverride removes the entry', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(contentPresentationOverridesProvider.notifier)
        .setOverride(
          'content-1',
          const ContentPresentationOverride(caption: 'First caption'),
        );
    container
        .read(contentPresentationOverridesProvider.notifier)
        .setOverride(
          'content-1',
          const ContentPresentationOverride(
            gigTitle: 'Updated title',
            urgency: gigv1.GigUrgency.GIG_URGENCY_URGENT,
          ),
        );

    final override = container.read(
      contentPresentationOverridesProvider,
    )['content-1'];
    expect(override?.caption, 'First caption');
    expect(override?.gigTitle, 'Updated title');
    expect(override?.urgency, gigv1.GigUrgency.GIG_URGENCY_URGENT);

    container
        .read(contentPresentationOverridesProvider.notifier)
        .clearOverride('content-1');

    expect(
      container
          .read(contentPresentationOverridesProvider)
          .containsKey('content-1'),
      isFalse,
    );
  });
}
