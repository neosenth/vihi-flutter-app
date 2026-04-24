import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../feed/domain/feed_content.dart';

Map<String, dynamic> encodeFeedContentSnapshot(FeedContent v) {
  return {
    'id': v.id,
    'contentId': v.contentId,
    'contentType': v.contentType,
    'heroMediaAssetId': v.heroMediaAssetId,
    'creatorId': v.creatorId,
    'hlsUrl': v.hlsUrl,
    'playbackUrlSource': v.playbackUrlSource,
    'localFilePath': v.localFilePath,
    'thumbnailUrl': v.thumbnailUrl,
    'username': v.username,
    'displayName': v.displayName,
    'creatorAvatarUrl': v.creatorAvatarUrl,
    'caption': v.caption,
    'sourceCaption': v.sourceCaption,
    'isCaptionTranslated': v.isCaptionTranslated,
    'captionSourceLocale': v.captionSourceLocale,
    'captionDisplayLocale': v.captionDisplayLocale,
    'captionAvailability': v.captionAvailability.value,
    'likeCount': v.likeCount,
    'commentCount': v.commentCount,
    'shareCount': v.shareCount,
    'saveCount': v.saveCount,
    'distanceKm': v.distanceKm,
    'isLiked': v.isLiked,
    'isBookmarked': v.isBookmarked,
    'isCommented': v.isCommented,
    'isResolved': v.isResolved,
    'error': v.error,
    'visibility': v.visibility,
    'videoStatus': v.videoStatus,
    'captionTracks': v.captionTracks.map((track) => track.toJson()).toList(),
    'gigSummary': v.gigSummary == null
        ? null
        : {
            'gigId': v.gigSummary!.gigId,
            'title': v.gigSummary!.title,
            'sourceTitle': v.gigSummary!.sourceTitle,
            'isTitleTranslated': v.gigSummary!.isTitleTranslated,
            'titleSourceLocale': v.gigSummary!.titleSourceLocale,
            'titleDisplayLocale': v.gigSummary!.titleDisplayLocale,
            'titleAvailability': v.gigSummary!.titleAvailability.value,
            'estimatedPrice': v.gigSummary!.estimatedPrice,
            'acceptedPrice': v.gigSummary!.acceptedPrice,
            'currency': v.gigSummary!.currency,
            'gigStatus': v.gigSummary!.gigStatus,
            'quoteCount': v.gigSummary!.quoteCount,
            'gigType': v.gigSummary!.gigType,
            'locationName': v.gigSummary!.locationName,
            'urgency': v.gigSummary!.urgency.value,
            'hasQuote': v.gigSummary!.hasQuote,
            'myQuoteId': v.gigSummary!.myQuoteId,
            'canQuote': v.gigSummary!.canQuote,
          },
  };
}

FeedContent decodeFeedContentSnapshot(Map<String, dynamic> json) {
  final gigJson = json['gigSummary'] as Map<String, dynamic>?;
  final gig = gigJson == null
      ? null
      : FeedGigSummary(
          gigId: (gigJson['gigId'] as String?) ?? '',
          title: (gigJson['title'] as String?) ?? '',
          sourceTitle:
              (gigJson['sourceTitle'] as String?) ??
              (gigJson['title'] as String?) ??
              '',
          isTitleTranslated: (gigJson['isTitleTranslated'] as bool?) ?? false,
          titleSourceLocale: (gigJson['titleSourceLocale'] as String?) ?? '',
          titleDisplayLocale: (gigJson['titleDisplayLocale'] as String?) ?? '',
          titleAvailability: _translationAvailabilityFromJson(
            gigJson['titleAvailability'],
          ),
          estimatedPrice: (gigJson['estimatedPrice'] as num?)?.toInt() ?? 0,
          acceptedPrice: (gigJson['acceptedPrice'] as num?)?.toInt() ?? 0,
          currency: (gigJson['currency'] as String?) ?? '',
          gigStatus: (gigJson['gigStatus'] as String?) ?? '',
          quoteCount: (gigJson['quoteCount'] as num?)?.toInt() ?? 0,
          gigType: (gigJson['gigType'] as String?) ?? '',
          locationName: (gigJson['locationName'] as String?) ?? '',
          urgency:
              gigv1.GigUrgency.valueOf(
                (gigJson['urgency'] as num?)?.toInt() ?? 0,
              ) ??
              gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED,
          hasQuote: (gigJson['hasQuote'] as bool?) ?? false,
          myQuoteId: (gigJson['myQuoteId'] as String?) ?? '',
          canQuote: (gigJson['canQuote'] as bool?) ?? true,
        );
  return FeedContent(
    id: (json['id'] as String?) ?? '',
    contentId: (json['contentId'] as String?) ?? (json['id'] as String?) ?? '',
    contentType: (json['contentType'] as String?) ?? '',
    heroMediaAssetId: (json['heroMediaAssetId'] as String?) ?? '',
    creatorId: (json['creatorId'] as String?) ?? '',
    hlsUrl: json['hlsUrl'] as String?,
    playbackUrlSource: json['playbackUrlSource'] as String?,
    localFilePath: json['localFilePath'] as String?,
    thumbnailUrl: json['thumbnailUrl'] as String?,
    username: (json['username'] as String?) ?? '',
    displayName: json['displayName'] as String?,
    creatorAvatarUrl: json['creatorAvatarUrl'] as String?,
    caption: (json['caption'] as String?) ?? '',
    sourceCaption:
        (json['sourceCaption'] as String?) ??
        (json['caption'] as String?) ??
        '',
    isCaptionTranslated: (json['isCaptionTranslated'] as bool?) ?? false,
    captionSourceLocale: (json['captionSourceLocale'] as String?) ?? '',
    captionDisplayLocale: (json['captionDisplayLocale'] as String?) ?? '',
    captionAvailability: _translationAvailabilityFromJson(
      json['captionAvailability'],
    ),
    likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
    commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
    shareCount: (json['shareCount'] as num?)?.toInt() ?? 0,
    saveCount: (json['saveCount'] as num?)?.toInt() ?? 0,
    distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    isLiked: json['isLiked'] as bool?,
    isBookmarked: json['isBookmarked'] as bool?,
    isCommented: json['isCommented'] as bool?,
    isResolved: (json['isResolved'] as bool?) ?? false,
    error: json['error'] as String?,
    visibility: json['visibility'] as String?,
    videoStatus: json['videoStatus'] as String?,
    captionTracks: ((json['captionTracks'] as List?) ?? const [])
        .whereType<Map>()
        .map(
          (value) => VideoCaptionTrack.fromJson(value.cast<String, dynamic>()),
        )
        .whereType<VideoCaptionTrack>()
        .toList(growable: false),
    gigSummary: gig,
  );
}

localizationv1.TranslationAvailability _translationAvailabilityFromJson(
  Object? value,
) {
  if (value is num) {
    return localizationv1.TranslationAvailability.valueOf(value.toInt()) ??
        localizationv1
            .TranslationAvailability
            .TRANSLATION_AVAILABILITY_UNSPECIFIED;
  }
  if (value is String) {
    for (final availability in localizationv1.TranslationAvailability.values) {
      if (availability.name == value) {
        return availability;
      }
    }
  }
  return localizationv1
      .TranslationAvailability
      .TRANSLATION_AVAILABILITY_UNSPECIFIED;
}
