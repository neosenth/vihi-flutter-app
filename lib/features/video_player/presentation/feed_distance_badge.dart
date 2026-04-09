import 'dart:math' as math;

import '../../feed/domain/feed_content.dart';

enum FeedDistanceBadgeKind { distance, remote }

class FeedDistanceBadge {
  const FeedDistanceBadge.remote()
    : kind = FeedDistanceBadgeKind.remote,
      roundedKm = null;

  const FeedDistanceBadge.distance(this.roundedKm)
    : kind = FeedDistanceBadgeKind.distance;

  final FeedDistanceBadgeKind kind;
  final int? roundedKm;
}

FeedDistanceBadge? buildFeedDistanceBadge(FeedContent video) {
  final normalizedGigType = (video.gigSummary?.gigType ?? '')
      .trim()
      .toUpperCase();
  if (normalizedGigType == 'GIG_TYPE_REMOTE') {
    return const FeedDistanceBadge.remote();
  }

  final distanceKm = video.distanceKm;
  if (distanceKm == null || distanceKm <= 0) {
    return null;
  }

  return FeedDistanceBadge.distance(math.max(1, distanceKm.round()));
}
