import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/feed_distance_badge.dart';

void main() {
  test('returns remote badge for remote gigs', () {
    const video = FeedContent(
      id: 'gig-1',
      contentType: 'gig_post',
      gigSummary: FeedGigSummary(gigId: 'gig-1', gigType: 'GIG_TYPE_REMOTE'),
      distanceKm: 12.4,
    );

    final badge = buildFeedDistanceBadge(video);

    expect(badge, isNotNull);
    expect(badge!.kind, FeedDistanceBadgeKind.remote);
    expect(badge.roundedKm, isNull);
  });

  test('returns rounded distance badge for normal and on-site content', () {
    const video = FeedContent(id: 'video-1', distanceKm: 2.6);

    final badge = buildFeedDistanceBadge(video);

    expect(badge, isNotNull);
    expect(badge!.kind, FeedDistanceBadgeKind.distance);
    expect(badge.roundedKm, 3);
  });

  test('rounds sub-kilometer distances up to 1 km', () {
    const video = FeedContent(
      id: 'gig-2',
      contentType: 'gig_post',
      gigSummary: FeedGigSummary(gigId: 'gig-2', gigType: 'GIG_TYPE_ON_SITE'),
      distanceKm: 0.2,
    );

    final badge = buildFeedDistanceBadge(video);

    expect(badge, isNotNull);
    expect(badge!.kind, FeedDistanceBadgeKind.distance);
    expect(badge.roundedKm, 1);
  });

  test('returns no badge when distance is unavailable', () {
    const video = FeedContent(
      id: 'gig-3',
      contentType: 'gig_post',
      gigSummary: FeedGigSummary(gigId: 'gig-3', gigType: 'GIG_TYPE_HYBRID'),
    );

    expect(buildFeedDistanceBadge(video), isNull);
  });
}
