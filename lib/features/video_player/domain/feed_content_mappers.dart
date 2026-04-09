import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../feed/domain/feed_content.dart';
import '../../gig/domain/gig_type.dart';

FeedContent feedProtoToDomain(feedv1.FeedItem p) {
  final creator = p.hasCreator() ? p.creator : null;
  final caption = p.hasCaption() && p.caption.isNotEmpty ? p.caption : '';
  final hlsUrl = p.hasHlsUrl() && p.hlsUrl.isNotEmpty ? p.hlsUrl : null;
  final thumbnailUrl = p.hasThumbnailUrl() && p.thumbnailUrl.isNotEmpty
      ? p.thumbnailUrl
      : null;
  final isResolved = hlsUrl != null;
  final gigSummary = p.hasGig() ? gigSummaryFromProto(p.gig) : null;
  final distanceKm = p.distanceKm > 0 ? p.distanceKm : null;

  return FeedContent(
    id: p.contentId,
    contentId: p.contentId,
    contentType: p.contentType,
    heroMediaAssetId: p.heroMediaAssetId,
    creatorId: p.creatorId,
    username: creator?.username ?? '',
    displayName: creator?.displayName,
    creatorAvatarUrl: creator?.avatarUrl,
    caption: caption,
    hlsUrl: hlsUrl,
    playbackUrlSource: hlsUrl != null ? 'inline_hls' : null,
    thumbnailUrl: thumbnailUrl,
    viewCount: p.viewCount.toInt(),
    likeCount: p.likeCount.toInt(),
    commentCount: p.commentCount.toInt(),
    shareCount: p.shareCount.toInt(),
    saveCount: p.bookmarkCount.toInt(),
    distanceKm: distanceKm,
    isLiked: p.hasIsLiked() ? p.isLiked : null,
    isBookmarked: p.hasIsBookmarked() ? p.isBookmarked : null,
    isCommented: p.hasIsCommented() ? p.isCommented : null,
    isResolved: isResolved,
    visibility: p.hasVisibility() ? p.visibility : null,
    videoStatus: p.hasHeroMediaStatus() ? p.heroMediaStatus : null,
    gigSummary: gigSummary,
  );
}

FeedGigSummary gigSummaryFromProto(feedv1.GigSummary j) {
  return FeedGigSummary(
    gigId: j.gigId,
    title: j.title,
    estimatedPrice: j.estimatedPrice.toInt(),
    acceptedPrice: j.acceptedPrice.toInt(),
    currency: j.currency,
    gigStatus: j.gigStatus,
    quoteCount: j.quoteCount.toInt(),
    gigType: gigTypeKey(j.gigType),
    locationName: j.locationName,
    urgency: j.urgency,
    hasQuote: j.hasQuote,
    myQuoteId: j.myQuoteId,
    canQuote: j.canQuote,
  );
}
