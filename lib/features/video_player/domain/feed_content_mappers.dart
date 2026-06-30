import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../core/l10n/localized_text_value.dart';
import '../../feed/domain/feed_content.dart';

FeedContent feedProtoToDomain(feedv1.FeedItem p) {
  final creator = p.hasCreator() ? p.creator : null;
  final body = p.hasBody() ? p.body : null;
  final caption = body == null ? '' : localizedDisplayText(body);
  final sourceCaption = body == null ? '' : localizedSourceText(body);
  final hlsUrl = p.hasHlsUrl() && p.hlsUrl.isNotEmpty ? p.hlsUrl : null;
  final thumbnailUrl = p.hasThumbnailUrl() && p.thumbnailUrl.isNotEmpty
      ? p.thumbnailUrl
      : null;
  final isResolved = hlsUrl != null;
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
    sourceCaption: sourceCaption,
    isCaptionTranslated: body != null && localizedIsTranslated(body),
    captionSourceLocale: body == null ? '' : localizedSourceLocale(body),
    captionDisplayLocale: body == null ? '' : localizedDisplayLocale(body),
    captionAvailability: body == null
        ? localizationv1
              .TranslationAvailability
              .TRANSLATION_AVAILABILITY_UNSPECIFIED
        : localizedAvailability(body),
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
    linkedPackageId: p.linkedPackageId,
  );
}
