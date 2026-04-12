import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import 'content_presentation_override.dart';
import '../../interaction/presentation/content_interaction_overrides.dart';

/// Minimal creator info for feed/profile display. Resolved by creator_id via GetUserSummaries.
class CreatorSummary {
  const CreatorSummary({
    required this.id,
    this.username = '',
    this.displayName,
    this.avatarUrl,
    this.isVerified = false,
  });

  final String id;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerified;
}

/// Gig summary for a gig post shown in the feed. From feed API GigSummary.
class FeedGigSummary {
  const FeedGigSummary({
    required this.gigId,
    this.title = '',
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
    final merged = copyWith(caption: o.caption ?? caption);
    if (!isGigPost || gigSummary == null) {
      return merged;
    }
    return merged.copyWith(
      gigSummary: gigSummary!.copyWith(
        title: o.gigTitle ?? gigSummary!.title,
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
}
