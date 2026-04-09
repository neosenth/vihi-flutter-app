import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/core/feed_content_snapshot_codec.dart';

void main() {
  test('snapshot codec round-trips distance and gig summary', () {
    const video = FeedContent(
      id: 'video-1',
      contentId: 'content-1',
      distanceKm: 4.2,
      gigSummary: FeedGigSummary(
        gigId: 'gig-1',
        gigType: 'GIG_TYPE_ON_SITE',
        locationName: 'Dwarka',
      ),
    );

    final snapshot = encodeFeedContentSnapshot(video);
    final decoded = decodeFeedContentSnapshot(snapshot);

    expect(decoded.id, 'video-1');
    expect(decoded.contentId, 'content-1');
    expect(decoded.distanceKm, 4.2);
    expect(decoded.gigSummary, isNotNull);
    expect(decoded.gigSummary!.gigType, 'GIG_TYPE_ON_SITE');
    expect(decoded.gigSummary!.locationName, 'Dwarka');
  });
}
