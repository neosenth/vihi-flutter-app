enum ProfileReviewSortOrder { newest, oldest }

enum ProfileReviewMediaType { image, video }

class ProfileReviewMedia {
  const ProfileReviewMedia({required this.url, required this.type});

  final String url;
  final ProfileReviewMediaType type;

  bool get isVideo => type == ProfileReviewMediaType.video;
}

class ProfileReview {
  const ProfileReview({
    required this.id,
    required this.reviewerUserId,
    required this.reviewerName,
    required this.score,
    required this.createdAt,
    this.reviewerUsername,
    this.reviewerAvatarUrl,
    this.reviewText = '',
    this.media = const [],
  });

  final String id;
  final String reviewerUserId;
  final String reviewerName;
  final String? reviewerUsername;
  final String? reviewerAvatarUrl;
  final int score;
  final DateTime createdAt;
  final String reviewText;
  final List<ProfileReviewMedia> media;

  bool get hasMedia => media.isNotEmpty;
  bool get hasText => reviewText.trim().isNotEmpty;
  ProfileReviewMedia? get primaryMedia => media.isEmpty ? null : media.first;
}

class ProfileReviewSummary {
  const ProfileReviewSummary({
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

class ProfileReviewPage {
  const ProfileReviewPage({
    required this.reviews,
    required this.hasNext,
    required this.totalItems,
  });

  final List<ProfileReview> reviews;
  final bool hasNext;
  final int totalItems;
}
