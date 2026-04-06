import 'dart:io';

enum ReviewSortOrder { newest, oldest }

enum ReviewMediaType { image, video }

enum ReviewFeedbackVote { none, helpful, notHelpful }

class ReviewMediaAttachment {
  const ReviewMediaAttachment({
    required this.id,
    required this.type,
    required this.sourceUrl,
    required this.thumbnailUrl,
    required this.mimeType,
    required this.width,
    required this.height,
    required this.durationMs,
    required this.sortOrder,
  });

  final String id;
  final ReviewMediaType type;
  final String sourceUrl;
  final String thumbnailUrl;
  final String mimeType;
  final int width;
  final int height;
  final int durationMs;
  final int sortOrder;

  bool get isVideo => type == ReviewMediaType.video;
  String get previewUrl =>
      thumbnailUrl.trim().isNotEmpty ? thumbnailUrl : sourceUrl;
}

class ReviewFeedback {
  const ReviewFeedback({
    this.helpfulCount = 0,
    this.notHelpfulCount = 0,
    this.viewerVote = ReviewFeedbackVote.none,
  });

  final int helpfulCount;
  final int notHelpfulCount;
  final ReviewFeedbackVote viewerVote;

  ReviewFeedback copyWith({
    int? helpfulCount,
    int? notHelpfulCount,
    ReviewFeedbackVote? viewerVote,
  }) {
    return ReviewFeedback(
      helpfulCount: helpfulCount ?? this.helpfulCount,
      notHelpfulCount: notHelpfulCount ?? this.notHelpfulCount,
      viewerVote: viewerVote ?? this.viewerVote,
    );
  }
}

class ReviewViewerPermissions {
  const ReviewViewerPermissions({
    this.canEdit = false,
    this.canDelete = false,
    this.canVote = false,
    this.canReport = false,
  });

  final bool canEdit;
  final bool canDelete;
  final bool canVote;
  final bool canReport;
}

class Review {
  const Review({
    required this.id,
    required this.gigId,
    required this.reviewerUserId,
    required this.ratedUserId,
    required this.reviewerName,
    required this.score,
    required this.createdAt,
    required this.updatedAt,
    this.reviewerUsername,
    this.reviewerAvatarUrl,
    this.reviewText = '',
    this.media = const [],
    this.feedback = const ReviewFeedback(),
    this.permissions = const ReviewViewerPermissions(),
  });

  final String id;
  final String gigId;
  final String reviewerUserId;
  final String ratedUserId;
  final String reviewerName;
  final String? reviewerUsername;
  final String? reviewerAvatarUrl;
  final int score;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String reviewText;
  final List<ReviewMediaAttachment> media;
  final ReviewFeedback feedback;
  final ReviewViewerPermissions permissions;

  bool get hasMedia => media.isNotEmpty;
  bool get hasText => reviewText.trim().isNotEmpty;
  bool get isEdited =>
      updatedAt.isAfter(createdAt.add(const Duration(seconds: 1)));
  ReviewMediaAttachment? get primaryMedia => media.isEmpty ? null : media.first;

  Review copyWith({
    String? id,
    String? gigId,
    String? reviewerUserId,
    String? ratedUserId,
    String? reviewerName,
    String? reviewerUsername,
    String? reviewerAvatarUrl,
    int? score,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? reviewText,
    List<ReviewMediaAttachment>? media,
    ReviewFeedback? feedback,
    ReviewViewerPermissions? permissions,
  }) {
    return Review(
      id: id ?? this.id,
      gigId: gigId ?? this.gigId,
      reviewerUserId: reviewerUserId ?? this.reviewerUserId,
      ratedUserId: ratedUserId ?? this.ratedUserId,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewerUsername: reviewerUsername ?? this.reviewerUsername,
      reviewerAvatarUrl: reviewerAvatarUrl ?? this.reviewerAvatarUrl,
      score: score ?? this.score,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reviewText: reviewText ?? this.reviewText,
      media: media ?? this.media,
      feedback: feedback ?? this.feedback,
      permissions: permissions ?? this.permissions,
    );
  }
}

class ReviewSummary {
  const ReviewSummary({
    required this.userId,
    required this.averageRating,
    required this.totalRatings,
    required this.totalReviews,
    required this.completedGigsAsPro,
    required this.completedGigsAsClient,
    required this.cancellationCount,
    required this.fiveStarCount,
    required this.fourStarCount,
    required this.threeStarCount,
    required this.twoStarCount,
    required this.oneStarCount,
  });

  final String userId;
  final double averageRating;
  final int totalRatings;
  final int totalReviews;
  final int completedGigsAsPro;
  final int completedGigsAsClient;
  final int cancellationCount;
  final int fiveStarCount;
  final int fourStarCount;
  final int threeStarCount;
  final int twoStarCount;
  final int oneStarCount;

  int get gigsDone => completedGigsAsPro + completedGigsAsClient;
  List<int> get distributionCounts => [
    fiveStarCount,
    fourStarCount,
    threeStarCount,
    twoStarCount,
    oneStarCount,
  ];
}

class ReviewPage {
  const ReviewPage({
    required this.reviews,
    required this.hasNext,
    required this.totalItems,
  });

  final List<Review> reviews;
  final bool hasNext;
  final int totalItems;
}

class UploadedReviewAttachment {
  const UploadedReviewAttachment({
    required this.confirmedUploadId,
    required this.remoteMedia,
  });

  final String confirmedUploadId;
  final ReviewMediaAttachment remoteMedia;
}

class ReviewDraftAttachment {
  const ReviewDraftAttachment({
    required this.id,
    required this.type,
    this.sourceFile,
    this.thumbnailFile,
    this.remoteSourceUrl,
    this.remoteThumbnailUrl,
    this.confirmedUploadId,
    this.uploadProgress = 0,
    this.uploadError,
    this.isUploading = false,
    this.isExisting = false,
  });

  final String id;
  final ReviewMediaType type;
  final File? sourceFile;
  final File? thumbnailFile;
  final String? remoteSourceUrl;
  final String? remoteThumbnailUrl;
  final String? confirmedUploadId;
  final double uploadProgress;
  final String? uploadError;
  final bool isUploading;
  final bool isExisting;

  bool get isVideo => type == ReviewMediaType.video;
  bool get hasLocalFiles => sourceFile != null && thumbnailFile != null;
  String? get previewPathOrUrl {
    if (thumbnailFile != null) {
      return thumbnailFile!.path;
    }
    if (sourceFile != null && !isVideo) {
      return sourceFile!.path;
    }
    if ((remoteThumbnailUrl ?? '').trim().isNotEmpty) {
      return remoteThumbnailUrl!.trim();
    }
    if ((remoteSourceUrl ?? '').trim().isNotEmpty) {
      return remoteSourceUrl!.trim();
    }
    return null;
  }

  ReviewDraftAttachment copyWith({
    String? id,
    ReviewMediaType? type,
    File? sourceFile,
    bool clearSourceFile = false,
    File? thumbnailFile,
    bool clearThumbnailFile = false,
    String? remoteSourceUrl,
    bool clearRemoteSourceUrl = false,
    String? remoteThumbnailUrl,
    bool clearRemoteThumbnailUrl = false,
    String? confirmedUploadId,
    bool clearConfirmedUploadId = false,
    double? uploadProgress,
    String? uploadError,
    bool clearUploadError = false,
    bool? isUploading,
    bool? isExisting,
  }) {
    return ReviewDraftAttachment(
      id: id ?? this.id,
      type: type ?? this.type,
      sourceFile: clearSourceFile ? null : (sourceFile ?? this.sourceFile),
      thumbnailFile: clearThumbnailFile
          ? null
          : (thumbnailFile ?? this.thumbnailFile),
      remoteSourceUrl: clearRemoteSourceUrl
          ? null
          : (remoteSourceUrl ?? this.remoteSourceUrl),
      remoteThumbnailUrl: clearRemoteThumbnailUrl
          ? null
          : (remoteThumbnailUrl ?? this.remoteThumbnailUrl),
      confirmedUploadId: clearConfirmedUploadId
          ? null
          : (confirmedUploadId ?? this.confirmedUploadId),
      uploadProgress: uploadProgress ?? this.uploadProgress,
      uploadError: clearUploadError ? null : (uploadError ?? this.uploadError),
      isUploading: isUploading ?? this.isUploading,
      isExisting: isExisting ?? this.isExisting,
    );
  }

  factory ReviewDraftAttachment.fromExisting(ReviewMediaAttachment media) {
    return ReviewDraftAttachment(
      id: media.id,
      type: media.type,
      remoteSourceUrl: media.sourceUrl,
      remoteThumbnailUrl: media.thumbnailUrl,
      isExisting: true,
    );
  }
}
