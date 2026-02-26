import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../feed/domain/feed_video.dart';

FeedVideo feedProtoToDomain(feedv1.FeedVideo p) {
  final creator = p.hasCreator() ? p.creator : null;
  final caption = p.hasCaption() && p.caption.isNotEmpty ? p.caption : '';
  final hlsUrl = p.hasHlsUrl() && p.hlsUrl.isNotEmpty ? p.hlsUrl : null;
  final thumbnailUrl = p.hasThumbnailUrl() && p.thumbnailUrl.isNotEmpty
      ? p.thumbnailUrl
      : null;
  final vttUrl = p.hasVttUrl() && p.vttUrl.isNotEmpty ? p.vttUrl : null;
  final isResolved =
      hlsUrl != null || caption.isNotEmpty || thumbnailUrl != null;
  final isJob = p.hasIsJob() && p.isJob;
  final jobSummary = p.hasJob() ? jobSummaryFromProto(p.job) : null;

  return FeedVideo(
    id: p.videoId,
    creatorId: p.creatorId,
    username: creator?.username ?? '',
    displayName: creator?.displayName,
    creatorAvatarUrl: creator?.avatarUrl,
    caption: caption,
    hlsUrl: hlsUrl,
    thumbnailUrl: thumbnailUrl,
    vttUrl: vttUrl,
    likeCount: p.likeCount.toInt(),
    commentCount: p.commentCount.toInt(),
    shareCount: p.shareCount.toInt(),
    saveCount: p.bookmarkCount.toInt(),
    isLiked: p.hasIsLiked() ? p.isLiked : null,
    isBookmarked: p.hasIsBookmarked() ? p.isBookmarked : null,
    isCommented: p.hasIsCommented() ? p.isCommented : null,
    isResolved: isResolved,
    visibility: p.hasVisibility() ? p.visibility : null,
    videoStatus: p.hasVideoStatus() ? p.videoStatus : null,
    isJob: isJob,
    jobSummary: jobSummary,
  );
}

FeedJobSummary jobSummaryFromProto(feedv1.JobSummary j) {
  return FeedJobSummary(
    jobId: j.jobId,
    title: j.title,
    tags: j.tags,
    estimatedPrice: j.estimatedPrice.toInt(),
    acceptedPrice: j.acceptedPrice.toInt(),
    currency: j.currency,
    jobStatus: j.jobStatus,
    bidCount: j.bidCount.toInt(),
    jobType: j.jobType,
    locationName: j.locationName,
    deadline: j.deadline.toInt(),
    urgency: j.urgency,
    hasBid: j.hasBid,
    myBidId: j.myBidId,
    canBid: j.canBid,
  );
}
