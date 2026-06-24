import '../../../reviews/presentation/providers/reviews_providers.dart';

export '../../../reviews/presentation/providers/reviews_providers.dart'
    show
        ReviewListController,
        ReviewListQuery,
        ReviewListState,
        invalidateReviewData,
        myBookingReviewProvider,
        reviewListControllerProvider,
        reviewStripProvider,
        reviewSummaryProvider;

typedef ProfileReviewListController = ReviewListController;
typedef ProfileReviewListQuery = ReviewListQuery;
typedef ProfileReviewListState = ReviewListState;

final profileReviewSummaryProvider = reviewSummaryProvider;
final profileReviewStripProvider = reviewStripProvider;
final profileReviewListControllerProvider = reviewListControllerProvider;
