// Pivot-audit screenshots: gig detail (populated w/ quotes), place-quote sheet,
// ratings & reviews list, review composer dialog, and a single review card.
// These data-bound screens are rendered by overriding their async providers
// with mock protobuf / domain objects so they show populated content.
import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:vihi_api/common/v1/localization.pb.dart' as locv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userpb;
import 'package:flutter_test/flutter_test.dart';

import 'package:vihi/app.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';
import 'package:vihi/features/gig/presentation/providers/gig_providers.dart';
import 'package:vihi/features/gig/presentation/screens/gig_detail_screen.dart';
import 'package:vihi/features/profile/domain/entities/viewer_profile_data.dart';
import 'package:vihi/features/profile/presentation/providers/profile_reviews_provider.dart';
import 'package:vihi/features/profile/presentation/providers/viewer_profile_provider.dart';
import 'package:vihi/features/profile/presentation/screens/ratings_reviews_screen.dart';
import 'package:vihi/features/reviews/domain/entities/review_models.dart';
import 'package:vihi/features/reviews/presentation/widgets/review_card.dart';
import 'package:vihi/features/reviews/presentation/widgets/review_composer_dialog.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi/shared/widgets/vihi_text_field.dart';

import '_harness.dart';

// ---------------------------------------------------------------------------
// Mock helpers
// ---------------------------------------------------------------------------

locv1.LocalizedText _ltext(String s) =>
    locv1.LocalizedText(sourceText: s, displayText: s);

/// A gig posted by user "me" (so the detail screen renders the quotes list).
gigv1.Gig _mockGig({required String id, required String clientId}) => gigv1.Gig(
  id: id,
  clientId: clientId,
  title: _ltext('Fix leaking kitchen sink & tap'),
  description: _ltext(
    'Kitchen sink has been leaking under the cabinet for a week. Need a '
    'plumber to replace the pipe seal and check the tap washer. Bring tools.',
  ),
  gigType: gigv1.GigType.GIG_TYPE_ONSITE,
  urgency: gigv1.GigUrgency.GIG_URGENCY_URGENT,
  estimatedPrice: fixnum.Int64(50000),
  currency: 'INR',
  locationName: 'Koramangala, Bengaluru',
  status: gigv1.GigStatus.GIG_STATUS_OPEN,
  totalQuoteCount: 3,
  createdAt: fixnum.Int64(
    DateTime.now().subtract(const Duration(hours: 5)).millisecondsSinceEpoch,
  ),
);

gigv1.UserSummary _quoter({
  required String id,
  required String name,
  required String username,
  double rating = 0,
  int completed = 0,
}) => gigv1.UserSummary(
  userId: id,
  username: username,
  displayName: name,
  avgRating: rating,
  completedGigs: completed,
);

gigv1.Quote _mockQuote({
  required String id,
  required gigv1.UserSummary quoter,
  required int amount,
  required String pitch,
  required gigv1.QuoteStatus status,
}) => gigv1.Quote(
  id: id,
  gigId: 'g1',
  quoterId: quoter.userId,
  amount: fixnum.Int64(amount),
  currency: 'INR',
  pitch: pitch,
  status: status,
  quoter: quoter,
  conversationId: 'c_$id',
);

/// Fake auth notifier so screens that read `authStateProvider.value.user.id`
/// see a logged-in user with a stable id.
class _FakeAuthNotifier extends AuthStateNotifier {
  _FakeAuthNotifier(this._userId);
  final String _userId;

  @override
  Future<AuthState> build() async => AuthState(
    status: AuthStatus.authenticated,
    user: userpb.User(id: _userId, username: 'me_user', firstName: 'Me'),
    username: 'me_user',
    displayName: 'Me',
    onboardingCompleted: true,
  );
}

Override _authOverride(String userId) =>
    authStateProvider.overrideWith(() => _FakeAuthNotifier(userId));

Review _mockReview({
  required String id,
  required String name,
  required int score,
  required String text,
  bool edited = false,
}) {
  final created = DateTime(2026, 5, 20);
  return Review(
    id: id,
    gigId: 'g1',
    reviewerUserId: 'rev_$id',
    ratedUserId: 'pro1',
    reviewerName: name,
    score: score,
    createdAt: created,
    updatedAt: edited ? created.add(const Duration(days: 1)) : created,
    reviewText: text,
    feedback: const ReviewFeedback(helpfulCount: 4, notHelpfulCount: 0),
    permissions: const ReviewViewerPermissions(canVote: true),
  );
}

void main() {
  setUpAll(prepareTestEnv);

  // 09 — gig detail, populated with quote cards (viewer is the poster).
  testWidgets('09 gig detail', (tester) async {
    final gig = _mockGig(id: 'g1', clientId: 'me');
    final quotes = gigv1.GetGigQuotesResponse(
      quotes: [
        _mockQuote(
          id: 'q1',
          quoter: _quoter(
            id: 'u1',
            name: 'Ravi Plumbing Co.',
            username: 'ravi_plumb',
            rating: 4.8,
            completed: 37,
          ),
          amount: 45000,
          pitch:
              'I can come by this evening. 10+ years fixing kitchen leaks, '
              'parts included in the price.',
          status: gigv1.QuoteStatus.QUOTE_STATUS_PENDING,
        ),
        _mockQuote(
          id: 'q2',
          quoter: _quoter(
            id: 'u2',
            name: 'Anita Fixit',
            username: 'anita_fix',
            rating: 4.5,
            completed: 12,
          ),
          amount: 52000,
          pitch: 'Available tomorrow morning. Free follow-up visit.',
          status: gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED,
        ),
      ],
    );
    await captureScreen(
      tester,
      name: '09_gig_detail',
      overrides: [
        _authOverride('me'),
        gigDetailProvider(
          'g1',
        ).overrideWith((ref) async => GigResult.success(gigv1.GetGigResponse(gig: gig))),
        gigQuotesProvider(
          'g1',
        ).overrideWith((ref) async => GigResult.success(quotes)),
      ],
      child: const GigDetailScreen(gigId: 'g1'),
    );
  });

  // 04 — place a quote (the bottom sheet a pro fills in: amount + pitch form).
  // The app shows this form only via an imperative modal bottom sheet whose
  // content widget is private; a modal route renders in an overlay OUTSIDE the
  // harness's captured RepaintBoundary (verified: it captured a blank backdrop).
  // So this is a faithful reproduction of that form built from the SAME widgets
  // (VihiInputDecorations.standard, the dark sheet frame, the real l10n labels)
  // and the same field layout as _PlaceQuoteSheetContent.
  testWidgets('04 send quote', (tester) async {
    await captureScreen(
      tester,
      name: '04_send_quote',
      child: sheetHost(const _PlaceQuoteFormReplica()),
    );
  });

  // 08 — ratings & reviews list (populated with two reviews + summary).
  testWidgets('08 ratings', (tester) async {
    await captureScreen(
      tester,
      name: '08_ratings',
      overrides: [
        _authOverride('viewer'),
        viewerProfileProvider('pro1').overrideWith(
          (ref) => Stream.value(
            const ViewerProfileData(
              userId: 'pro1',
              username: 'ravi_plumb',
              displayName: 'Ravi Plumbing Co.',
              rating: '4.6',
              totalRatings: '28',
              gigsCount: '31',
            ),
          ),
        ),
        profileReviewSummaryProvider('pro1').overrideWith(
          (ref) async => const ReviewSummary(
            userId: 'pro1',
            averageRating: 4.6,
            totalRatings: 28,
            totalReviews: 19,
            completedGigsAsPro: 31,
            completedGigsAsClient: 4,
            cancellationCount: 1,
            fiveStarCount: 18,
            fourStarCount: 6,
            threeStarCount: 3,
            twoStarCount: 1,
            oneStarCount: 0,
          ),
        ),
        profileReviewListControllerProvider(
          const ReviewListQuery(userId: 'pro1'),
        ).overrideWith(
          () => _StubReviewListController([
            _mockReview(
              id: 'r1',
              name: 'Priya Nair',
              score: 5,
              text:
                  'Showed up on time and fixed the leak in under an hour. Very '
                  'professional and tidy. Would hire again!',
            ),
            _mockReview(
              id: 'r2',
              name: 'Karthik R',
              score: 4,
              text: 'Good work overall, slightly late but communicated well.',
              edited: true,
            ),
          ]),
        ),
      ],
      child: const RatingsReviewsScreen(
        args: RatingsReviewsRouteArgs(userId: 'pro1'),
      ),
    );
  });

  // 08b — review composer dialog (rate-your-experience).
  testWidgets('08b review composer', (tester) async {
    await captureScreen(
      tester,
      name: '08b_review_composer',
      child: sheetHost(
        const ReviewComposerDialog(
          engineerName: 'Ravi Plumbing Co.',
          gigId: 'g1',
          ratedUserId: 'pro1',
        ),
      ),
    );
  });

  // 08c — a single review card.
  testWidgets('08c review card', (tester) async {
    await captureScreen(
      tester,
      name: '08c_review_card',
      child: sheetHost(
        Padding(
          padding: const EdgeInsets.all(20),
          child: ReviewCard(
            review: _mockReview(
              id: 'r1',
              name: 'Priya Nair',
              score: 5,
              text:
                  'Showed up on time and fixed the leak in under an hour. Very '
                  'professional and tidy. Would hire again!',
            ),
          ),
        ),
      ),
    );
  });
}

/// Stub for the reviews list NotifierProvider.family — returns a fixed,
/// already-loaded list so the screen renders review cards immediately.
class _StubReviewListController extends ReviewListController {
  _StubReviewListController(this._reviews)
    : super(const ReviewListQuery(userId: 'pro1'));
  final List<Review> _reviews;

  @override
  ReviewListState build() =>
      ReviewListState(reviews: _reviews, isLoading: false, hasMore: false);
}

/// Faithful replica of the place-quote bottom sheet content (the private
/// `_PlaceQuoteSheetContent`/`_PlaceQuoteSheetFrame`): dark rounded sheet,
/// gig title, type/quote-count chips, "quotes left today" line, amount + pitch
/// fields (real VihiInputDecorations + l10n labels), and a Submit button.
class _PlaceQuoteFormReplica extends StatelessWidget {
  const _PlaceQuoteFormReplica();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = AppTheme.darkTheme(const Locale('en', 'IN'));
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Theme(
          data: dark,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fix leaking kitchen sink & tap',
                        style: dark.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Kitchen sink has been leaking under the cabinet for a '
                        'week. Need a plumber to replace the pipe seal and check '
                        'the tap washer. Bring tools.',
                        style: dark.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _ReplicaChip(label: l10n.gigQuoteCount(3)),
                          const _ReplicaChip(
                            label: 'On-site',
                            icon: Icons.location_on_outlined,
                            color: Color(0xFFF16D34),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.quotesLeftToday(4),
                        style: dark.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        decoration: VihiInputDecorations.standard(
                          context,
                          labelText: l10n.quoteAmountLabel,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        maxLines: 3,
                        decoration: VihiInputDecorations.standard(
                          context,
                          labelText: l10n.quotePitchLabel,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {},
                          child: Text(l10n.submitQuoteAction),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReplicaChip extends StatelessWidget {
  const _ReplicaChip({required this.label, this.icon, this.color});
  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? Theme.of(context).textTheme.labelMedium?.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? Colors.white).withValues(alpha: color == null ? 0.10 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: color == null
            ? null
            : Border.all(color: color!.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
