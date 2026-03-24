import '../../feed/domain/feed_video.dart';

Map<String, dynamic> encodeFeedVideoSnapshot(FeedVideo v) {
  return {
    'id': v.id,
    'creatorId': v.creatorId,
    'hlsUrl': v.hlsUrl,
    'playbackUrlSource': v.playbackUrlSource,
    'localFilePath': v.localFilePath,
    'thumbnailUrl': v.thumbnailUrl,
    'username': v.username,
    'displayName': v.displayName,
    'creatorAvatarUrl': v.creatorAvatarUrl,
    'caption': v.caption,
    'likeCount': v.likeCount,
    'commentCount': v.commentCount,
    'shareCount': v.shareCount,
    'saveCount': v.saveCount,
    'isLiked': v.isLiked,
    'isBookmarked': v.isBookmarked,
    'isCommented': v.isCommented,
    'isResolved': v.isResolved,
    'error': v.error,
    'visibility': v.visibility,
    'videoStatus': v.videoStatus,
    'isJob': v.isJob,
    'jobSummary': v.jobSummary == null
        ? null
        : {
            'jobId': v.jobSummary!.jobId,
            'title': v.jobSummary!.title,
            'tags': v.jobSummary!.tags,
            'estimatedPrice': v.jobSummary!.estimatedPrice,
            'acceptedPrice': v.jobSummary!.acceptedPrice,
            'currency': v.jobSummary!.currency,
            'jobStatus': v.jobSummary!.jobStatus,
            'bidCount': v.jobSummary!.bidCount,
            'jobType': v.jobSummary!.jobType,
            'locationName': v.jobSummary!.locationName,
            'deadline': v.jobSummary!.deadline,
            'urgency': v.jobSummary!.urgency,
            'hasBid': v.jobSummary!.hasBid,
            'myBidId': v.jobSummary!.myBidId,
            'canBid': v.jobSummary!.canBid,
          },
  };
}

FeedVideo decodeFeedVideoSnapshot(Map<String, dynamic> json) {
  final jobJson = json['jobSummary'] as Map<String, dynamic>?;
  final job = jobJson == null
      ? null
      : FeedJobSummary(
          jobId: (jobJson['jobId'] as String?) ?? '',
          title: (jobJson['title'] as String?) ?? '',
          tags: ((jobJson['tags'] as List<dynamic>?) ?? const [])
              .map((e) => e.toString())
              .toList(growable: false),
          // Backward compatibility: old snapshots may still use budget keys.
          estimatedPrice:
              (jobJson['estimatedPrice'] as num?)?.toInt() ??
              (jobJson['budgetMax'] as num?)?.toInt() ??
              (jobJson['budgetMin'] as num?)?.toInt() ??
              0,
          acceptedPrice: (jobJson['acceptedPrice'] as num?)?.toInt() ?? 0,
          currency: (jobJson['currency'] as String?) ?? '',
          jobStatus: (jobJson['jobStatus'] as String?) ?? '',
          bidCount: (jobJson['bidCount'] as num?)?.toInt() ?? 0,
          jobType: (jobJson['jobType'] as String?) ?? '',
          locationName: (jobJson['locationName'] as String?) ?? '',
          deadline: (jobJson['deadline'] as num?)?.toInt() ?? 0,
          urgency: (jobJson['urgency'] as String?) ?? '',
          hasBid: (jobJson['hasBid'] as bool?) ?? false,
          myBidId: (jobJson['myBidId'] as String?) ?? '',
          canBid: (jobJson['canBid'] as bool?) ?? true,
        );
  return FeedVideo(
    id: (json['id'] as String?) ?? '',
    creatorId: (json['creatorId'] as String?) ?? '',
    hlsUrl: json['hlsUrl'] as String?,
    playbackUrlSource: json['playbackUrlSource'] as String?,
    localFilePath: json['localFilePath'] as String?,
    thumbnailUrl: json['thumbnailUrl'] as String?,
    username: (json['username'] as String?) ?? '',
    displayName: json['displayName'] as String?,
    creatorAvatarUrl: json['creatorAvatarUrl'] as String?,
    caption: (json['caption'] as String?) ?? '',
    likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
    commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
    shareCount: (json['shareCount'] as num?)?.toInt() ?? 0,
    saveCount: (json['saveCount'] as num?)?.toInt() ?? 0,
    isLiked: json['isLiked'] as bool?,
    isBookmarked: json['isBookmarked'] as bool?,
    isCommented: json['isCommented'] as bool?,
    isResolved: (json['isResolved'] as bool?) ?? false,
    error: json['error'] as String?,
    visibility: json['visibility'] as String?,
    videoStatus: json['videoStatus'] as String?,
    isJob: (json['isJob'] as bool?) ?? false,
    jobSummary: job,
  );
}
