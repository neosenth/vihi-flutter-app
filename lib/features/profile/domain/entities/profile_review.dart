import '../../../reviews/domain/entities/review_models.dart';

export '../../../reviews/domain/entities/review_models.dart'
    show
        Review,
        ReviewDraftAttachment,
        ReviewFeedback,
        ReviewFeedbackVote,
        ReviewMediaAttachment,
        ReviewMediaType,
        ReviewPage,
        ReviewSortOrder,
        ReviewSummary,
        ReviewViewerPermissions,
        UploadedReviewAttachment;

typedef ProfileReview = Review;
typedef ProfileReviewMedia = ReviewMediaAttachment;
typedef ProfileReviewSummary = ReviewSummary;
typedef ProfileReviewPage = ReviewPage;
typedef ProfileReviewSortOrder = ReviewSortOrder;
typedef ProfileReviewMediaType = ReviewMediaType;
