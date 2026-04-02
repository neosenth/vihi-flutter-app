import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/interaction/presentation/content_interaction_overrides.dart';

void main() {
  test('mergeWith applies local view count overrides', () {
    const video = FeedContent(
      id: 'video-1',
      contentId: 'video-1',
      viewCount: 5,
      likeCount: 2,
    );

    const merged = ContentInteractionState(viewCount: 6);
    final result = video.mergeWith(merged);

    expect(result.viewCount, 6);
    expect(result.likeCount, 2);
  });
}
