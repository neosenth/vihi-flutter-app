import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

import '../../../core/l10n/locale_codes.dart';
import 'content_presentation_override.dart';
import '../../interaction/presentation/content_interaction_overrides.dart';

class VideoCaptionTrack {
  const VideoCaptionTrack({
    required this.locale,
    required this.url,
    this.format = 'vtt',
    this.status = '',
    this.isSource = false,
  });

  final String locale;
  final String url;
  final String format;
  final String status;
  final bool isSource;

  factory VideoCaptionTrack.fromVideoProto(videov1.CaptionTrack track) {
    return VideoCaptionTrack(
      locale: canonicalLocaleTagOrEmpty(track.locale),
      url: track.url,
      format: track.format,
      status: track.status,
      isSource: track.isSource,
    );
  }

  String get label {
    final option = _languageOptionForLocale(locale);
    if (option == null) {
      return isSource ? 'Original captions' : 'Captions';
    }
    return '${option.nativeName} (${option.code})';
  }

  String get detailLabel {
    final option = _languageOptionForLocale(locale);
    final parts = <String>[];
    if (option != null) {
      parts.add(option.name);
    }
    if (isSource) {
      parts.add('Original captions');
    }
    return parts.join(' • ');
  }

  Map<String, dynamic> toJson() => {
    'locale': locale,
    'url': url,
    'format': format,
    'status': status,
    'isSource': isSource,
  };

  static VideoCaptionTrack? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final url = (json['url'] as String?)?.trim() ?? '';
    if (url.isEmpty) return null;
    return VideoCaptionTrack(
      locale: canonicalLocaleTagOrEmpty((json['locale'] as String?) ?? ''),
      url: url,
      format: (json['format'] as String?) ?? 'vtt',
      status: (json['status'] as String?) ?? '',
      isSource: (json['isSource'] as bool?) ?? false,
    );
  }
}

LanguageOption? _languageOptionForLocale(String locale) {
  final normalized = canonicalLocaleTagOrEmpty(locale);
  if (normalized.isEmpty) return null;
  for (final option in supportedLanguages) {
    if (option.code == normalized) {
      return option;
    }
  }
  return null;
}

/// Minimal creator info for feed/profile display. Resolved by creator_id via GetUserSummaries.
class CreatorSummary {
  const CreatorSummary({
    required this.id,
    this.username = '',
    this.displayName,
    this.avatarUrl,
  });

  final String id;
  final String username;
  final String? displayName;
  final String? avatarUrl;
}

/// Gig summary for a gig post shown in the feed. From feed API GigSummary.
class FeedGigSummary {
  const FeedGigSummary({
    required this.gigId,
    this.title = '',
    this.sourceTitle = '',
    this.isTitleTranslated = false,
    this.titleSourceLocale = '',
    this.titleDisplayLocale = '',
    this.titleAvailability = localizationv1
        .TranslationAvailability
        .TRANSLATION_AVAILABILITY_UNSPECIFIED,
    this.estimatedPrice = 0,
    this.acceptedPrice = 0,
    this.currency = '',
    this.gigStatus = '',
    this.quoteCount = 0,
    this.gigType = '',
    this.locationName = '',
    this.urgency = gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED,
    this.hasQuote = false,
    this.myQuoteId = '',
    this.canQuote = true,
  });

  final String gigId;
  final String title;
  final String sourceTitle;
  final bool isTitleTranslated;
  final String titleSourceLocale;
  final String titleDisplayLocale;
  final localizationv1.TranslationAvailability titleAvailability;
  final int estimatedPrice;
  final int acceptedPrice;
  final String currency;
  final String gigStatus;
  final int quoteCount;
  final String gigType;
  final String locationName;
  final gigv1.GigUrgency urgency;
  final bool hasQuote;
  final String myQuoteId;
  final bool canQuote;

  FeedGigSummary copyWith({
    String? gigId,
    String? title,
    String? sourceTitle,
    bool? isTitleTranslated,
    String? titleSourceLocale,
    String? titleDisplayLocale,
    localizationv1.TranslationAvailability? titleAvailability,
    int? estimatedPrice,
    int? acceptedPrice,
    String? currency,
    String? gigStatus,
    int? quoteCount,
    String? gigType,
    String? locationName,
    gigv1.GigUrgency? urgency,
    bool? hasQuote,
    String? myQuoteId,
    bool? canQuote,
  }) {
    return FeedGigSummary(
      gigId: gigId ?? this.gigId,
      title: title ?? this.title,
      sourceTitle: sourceTitle ?? this.sourceTitle,
      isTitleTranslated: isTitleTranslated ?? this.isTitleTranslated,
      titleSourceLocale: titleSourceLocale ?? this.titleSourceLocale,
      titleDisplayLocale: titleDisplayLocale ?? this.titleDisplayLocale,
      titleAvailability: titleAvailability ?? this.titleAvailability,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      acceptedPrice: acceptedPrice ?? this.acceptedPrice,
      currency: currency ?? this.currency,
      gigStatus: gigStatus ?? this.gigStatus,
      quoteCount: quoteCount ?? this.quoteCount,
      gigType: gigType ?? this.gigType,
      locationName: locationName ?? this.locationName,
      urgency: urgency ?? this.urgency,
      hasQuote: hasQuote ?? this.hasQuote,
      myQuoteId: myQuoteId ?? this.myQuoteId,
      canQuote: canQuote ?? this.canQuote,
    );
  }

  bool get hasTranslatedTitle {
    final source = sourceTitle.trim();
    final display = title.trim();
    return isTitleTranslated && source.isNotEmpty && display != source;
  }

  String titleFor({required bool showOriginal}) {
    return showOriginal && hasTranslatedTitle ? sourceTitle : title;
  }

  bool get hasPendingTitleLocalization =>
      titleAvailability ==
      localizationv1.TranslationAvailability.TRANSLATION_AVAILABILITY_PENDING;

  bool get hasFailedTitleLocalization =>
      titleAvailability ==
      localizationv1.TranslationAvailability.TRANSLATION_AVAILABILITY_FAILED;

  bool needsTitleLocalizationRefresh(String currentLocale) {
    if (!hasPendingTitleLocalization) return false;
    final target = _normalizeLocaleCode(currentLocale);
    if (target.isEmpty) return false;
    return !_sameLocale(titleSourceLocale, target);
  }
}

/// Domain model for a single content item in the feed.
/// Playback URLs are resolved asynchronously via [FeedPlaybackResolver].
/// Creator display (username, avatar) is resolved by [creatorId] via GetUserSummaries + cache.
class FeedContent {
  final String id;
  final String contentId;
  final String contentType;
  final String heroMediaAssetId;

  /// Creator user ID; use with GetUserSummaries (or creator resolver) to get username/avatar.
  final String creatorId;
  final String? hlsUrl;

  /// How the current playback URL became available.
  /// `inline_hls` means feed/profile API already included the URL.
  /// `resolver_fallback` means we had to call GetPlaybackURLs.
  final String? playbackUrlSource;

  final String? localFilePath;
  final String? thumbnailUrl;
  final String username;

  /// Creator display name (from CreatorSummary / GetUserSummaries).
  final String? displayName;

  /// Creator avatar URL (from CreatorSummary / GetUserSummaries).
  final String? creatorAvatarUrl;
  final String caption;
  final String sourceCaption;
  final bool isCaptionTranslated;
  final String captionSourceLocale;
  final String captionDisplayLocale;
  final localizationv1.TranslationAvailability captionAvailability;
  final int viewCount;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final int saveCount;
  final double? distanceKm;

  /// From feed API or local overrides after like.
  final bool? isLiked;

  /// From feed API or local overrides after bookmark.
  final bool? isBookmarked;

  /// From feed API or local overrides (user has commented on this video).
  final bool? isCommented;
  final bool isResolved;
  final String? error;

  /// Owner-only: from GetCreatorFeed when viewer == creator (processing/draft UI).
  final String? visibility;
  final String? videoStatus;

  final FeedGigSummary? gigSummary;
  final List<VideoCaptionTrack> captionTracks;

  const FeedContent({
    required this.id,
    this.contentId = '',
    this.contentType = '',
    this.heroMediaAssetId = '',
    this.creatorId = '',
    this.hlsUrl,
    this.playbackUrlSource,
    this.localFilePath,
    this.thumbnailUrl,
    this.username = '',
    this.displayName,
    this.creatorAvatarUrl,
    this.caption = '',
    this.sourceCaption = '',
    this.isCaptionTranslated = false,
    this.captionSourceLocale = '',
    this.captionDisplayLocale = '',
    this.captionAvailability = localizationv1
        .TranslationAvailability
        .TRANSLATION_AVAILABILITY_UNSPECIFIED,
    this.viewCount = 0,
    this.likeCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.saveCount = 0,
    this.distanceKm,
    this.isLiked,
    this.isBookmarked,
    this.isCommented,
    this.isResolved = false,
    this.error,
    this.visibility,
    this.videoStatus,
    this.gigSummary,
    this.captionTracks = const [],
  });

  FeedContent copyWith({
    String? id,
    String? contentId,
    String? contentType,
    String? heroMediaAssetId,
    String? creatorId,
    String? hlsUrl,
    String? playbackUrlSource,
    String? localFilePath,
    String? thumbnailUrl,
    String? username,
    String? displayName,
    String? creatorAvatarUrl,
    String? caption,
    String? sourceCaption,
    bool? isCaptionTranslated,
    String? captionSourceLocale,
    String? captionDisplayLocale,
    localizationv1.TranslationAvailability? captionAvailability,
    int? viewCount,
    int? likeCount,
    int? commentCount,
    int? shareCount,
    int? saveCount,
    double? distanceKm,
    bool? isLiked,
    bool? isBookmarked,
    bool? isCommented,
    bool? isResolved,
    String? error,
    String? visibility,
    String? videoStatus,
    FeedGigSummary? gigSummary,
    List<VideoCaptionTrack>? captionTracks,
  }) {
    return FeedContent(
      id: id ?? this.id,
      contentId: contentId ?? this.contentId,
      contentType: contentType ?? this.contentType,
      heroMediaAssetId: heroMediaAssetId ?? this.heroMediaAssetId,
      creatorId: creatorId ?? this.creatorId,
      hlsUrl: hlsUrl ?? this.hlsUrl,
      playbackUrlSource: playbackUrlSource ?? this.playbackUrlSource,
      localFilePath: localFilePath ?? this.localFilePath,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      creatorAvatarUrl: creatorAvatarUrl ?? this.creatorAvatarUrl,
      caption: caption ?? this.caption,
      sourceCaption: sourceCaption ?? this.sourceCaption,
      isCaptionTranslated: isCaptionTranslated ?? this.isCaptionTranslated,
      captionSourceLocale: captionSourceLocale ?? this.captionSourceLocale,
      captionDisplayLocale: captionDisplayLocale ?? this.captionDisplayLocale,
      captionAvailability: captionAvailability ?? this.captionAvailability,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      saveCount: saveCount ?? this.saveCount,
      distanceKm: distanceKm ?? this.distanceKm,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isCommented: isCommented ?? this.isCommented,
      isResolved: isResolved ?? this.isResolved,
      error: error ?? this.error,
      visibility: visibility ?? this.visibility,
      videoStatus: videoStatus ?? this.videoStatus,
      gigSummary: gigSummary ?? this.gigSummary,
      captionTracks: captionTracks ?? this.captionTracks,
    );
  }

  /// Merge optional overrides (from local like/bookmark/comment/share) into this video.
  FeedContent mergeWith(ContentInteractionState? o) {
    if (o == null) return this;
    final merged = copyWith(
      viewCount: o.viewCount ?? viewCount,
      likeCount: o.likeCount ?? likeCount,
      isLiked: o.isLiked ?? isLiked,
      commentCount: o.commentCount ?? commentCount,
      saveCount: o.saveCount ?? saveCount,
      isBookmarked: o.isBookmarked ?? isBookmarked,
      isCommented: o.isCommented ?? isCommented,
      shareCount: o.shareCount ?? shareCount,
    );
    if (isGigPost && gigSummary != null) {
      return merged.copyWith(
        gigSummary: gigSummary!.copyWith(
          quoteCount: o.quoteCount ?? gigSummary!.quoteCount,
          hasQuote: o.hasQuote ?? gigSummary!.hasQuote,
        ),
      );
    }
    return merged;
  }

  /// Merge local presentation overrides from edit flows until canonical feed
  /// projections catch up.
  FeedContent mergePresentation(ContentPresentationOverride? o) {
    if (o == null) return this;
    final merged = copyWith(
      caption: o.caption ?? caption,
      sourceCaption: o.caption ?? sourceCaption,
      isCaptionTranslated: o.caption != null ? false : isCaptionTranslated,
      captionAvailability: o.caption != null
          ? localizationv1
                .TranslationAvailability
                .TRANSLATION_AVAILABILITY_SOURCE
          : captionAvailability,
    );
    if (!isGigPost || gigSummary == null) {
      return merged;
    }
    return merged.copyWith(
      gigSummary: gigSummary!.copyWith(
        title: o.gigTitle ?? gigSummary!.title,
        sourceTitle: o.gigTitle ?? gigSummary!.sourceTitle,
        isTitleTranslated: o.gigTitle != null
            ? false
            : gigSummary!.isTitleTranslated,
        titleAvailability: o.gigTitle != null
            ? localizationv1
                  .TranslationAvailability
                  .TRANSLATION_AVAILABILITY_SOURCE
            : gigSummary!.titleAvailability,
        estimatedPrice: o.estimatedPrice ?? gigSummary!.estimatedPrice,
        currency: o.currency ?? gigSummary!.currency,
        gigType: o.gigType ?? gigSummary!.gigType,
        locationName: o.locationName ?? gigSummary!.locationName,
        urgency: o.urgency ?? gigSummary!.urgency,
      ),
    );
  }

  bool matchesPresentation(ContentPresentationOverride override) {
    if (override.caption != null && caption != override.caption) {
      return false;
    }
    if (override.gigTitle != null && gigSummary?.title != override.gigTitle) {
      return false;
    }
    if (override.estimatedPrice != null &&
        gigSummary?.estimatedPrice != override.estimatedPrice) {
      return false;
    }
    if (override.currency != null &&
        gigSummary?.currency != override.currency) {
      return false;
    }
    if (override.gigType != null && gigSummary?.gigType != override.gigType) {
      return false;
    }
    if (override.locationName != null &&
        gigSummary?.locationName != override.locationName) {
      return false;
    }
    if (override.urgency != null && gigSummary?.urgency != override.urgency) {
      return false;
    }
    return true;
  }

  bool get hasPlayableUrl =>
      (hlsUrl != null && hlsUrl!.isNotEmpty) ||
      (localFilePath != null && localFilePath!.isNotEmpty);

  String get playbackIdentity =>
      heroMediaAssetId.isNotEmpty ? heroMediaAssetId : id;

  bool get isGigPost =>
      contentType.toLowerCase() == 'gig_post' || gigSummary != null;

  /// True when backend reports this video as processing (own profile).
  bool get isProcessing =>
      videoStatus != null && videoStatus!.toUpperCase().contains('PROCESSING');

  /// True when backend reports draft/private (own profile).
  bool get isDraft =>
      visibility != null && visibility!.toUpperCase().contains('PRIVATE');

  bool get hasTranslatedCaption {
    final source = sourceCaption.trim();
    final display = caption.trim();
    return isCaptionTranslated && source.isNotEmpty && display != source;
  }

  bool get hasTranslatedContent =>
      hasTranslatedCaption || (gigSummary?.hasTranslatedTitle ?? false);

  bool get hasPendingTextLocalization =>
      captionAvailability ==
          localizationv1
              .TranslationAvailability
              .TRANSLATION_AVAILABILITY_PENDING ||
      (gigSummary?.hasPendingTitleLocalization ?? false);

  bool get hasFailedTextLocalization =>
      captionAvailability ==
          localizationv1
              .TranslationAvailability
              .TRANSLATION_AVAILABILITY_FAILED ||
      (gigSummary?.hasFailedTitleLocalization ?? false);

  bool needsTextLocalizationRefresh(String currentLocale) {
    final target = _normalizeLocaleCode(currentLocale);
    if (target.isEmpty) return false;
    final captionPending =
        captionAvailability ==
            localizationv1
                .TranslationAvailability
                .TRANSLATION_AVAILABILITY_PENDING &&
        !_sameLocale(captionSourceLocale, target);
    return captionPending ||
        (gigSummary?.needsTitleLocalizationRefresh(target) ?? false);
  }

  String captionFor({required bool showOriginal}) {
    return showOriginal && hasTranslatedCaption ? sourceCaption : caption;
  }

  String gigTitleFor({required bool showOriginal}) {
    final summary = gigSummary;
    if (summary == null) return '';
    return summary.titleFor(showOriginal: showOriginal);
  }
}

String _normalizeLocaleCode(String locale) {
  return canonicalLocaleTagOrEmpty(locale);
}

bool _sameLocale(String a, String b) {
  final left = _normalizeLocaleCode(a);
  final right = _normalizeLocaleCode(b);
  return left.isNotEmpty && right.isNotEmpty && left == right;
}
