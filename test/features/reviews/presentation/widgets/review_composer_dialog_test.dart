import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/reviews/data/repositories/reviews_repository.dart';
import 'package:vihi/features/reviews/domain/entities/review_models.dart';
import 'package:vihi/features/reviews/presentation/widgets/review_composer_dialog.dart';
import 'package:vihi/l10n/app_localizations.dart';

class _FakeTransport implements connect.Transport {
  @override
  Future<connect.StreamResponse<I, O>> stream<
    I extends Object,
    O extends Object
  >(connect.Spec<I, O> spec, Stream<I> input, [connect.CallOptions? options]) {
    throw UnimplementedError();
  }

  @override
  Future<connect.UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    connect.Spec<I, O> spec,
    I input, [
    connect.CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _FakeReviewsRepository extends ReviewsRepository {
  _FakeReviewsRepository()
    : super(_FakeTransport(), AuthStorage(const FlutterSecureStorage()));

  int? submittedScore;
  String? submittedReviewText;
  List<ReviewDraftAttachment> submittedAttachments = const [];
  int? updatedScore;
  String? updatedReviewText;
  List<ReviewDraftAttachment>? updatedAttachments;

  @override
  Future<ReviewResult<Review>> submitReview({
    required String bookingId,
    required int score,
    String reviewText = '',
    List<ReviewDraftAttachment> attachments = const [],
  }) async {
    submittedScore = score;
    submittedReviewText = reviewText;
    submittedAttachments = attachments;
    return ReviewResult.success(
      Review(
        id: 'review-1',
        bookingId: bookingId,
        reviewerUserId: 'reviewer-1',
        ratedUserId: 'rated-1',
        reviewerName: 'Reviewer',
        score: score,
        createdAt: DateTime(2026, 4, 7),
        updatedAt: DateTime(2026, 4, 7),
        reviewText: reviewText,
      ),
    );
  }

  @override
  Future<ReviewResult<Review>> updateReview({
    required String ratingId,
    required int score,
    String reviewText = '',
    List<ReviewDraftAttachment>? attachments,
  }) async {
    updatedScore = score;
    updatedReviewText = reviewText;
    updatedAttachments = attachments;
    return ReviewResult.success(
      Review(
        id: ratingId,
        bookingId: 'booking-1',
        reviewerUserId: 'reviewer-1',
        ratedUserId: 'rated-1',
        reviewerName: 'Reviewer',
        score: score,
        createdAt: DateTime(2026, 4, 7),
        updatedAt: DateTime(2026, 4, 7, 1),
        reviewText: reviewText,
        media: const [],
      ),
    );
  }
}

void main() {
  testWidgets('submits rating and review text through the shared composer', (
    tester,
  ) async {
    final repository = _FakeReviewsRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reviewsRepositoryProvider.overrideWith((ref) => repository),
        ],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => const ReviewComposerDialog(
                      proName: 'Alex',
                      bookingId: 'booking-1',
                      ratedUserId: 'rated-1',
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.star_rounded).at(3));
    await tester.enterText(find.byType(TextField), 'Solid work');
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();

    expect(repository.submittedScore, 4);
    expect(repository.submittedReviewText, 'Solid work');
    expect(repository.submittedAttachments, isEmpty);
  });

  testWidgets('allows removing all media while editing a review', (
    tester,
  ) async {
    final repository = _FakeReviewsRepository();
    final existingReview = Review(
      id: 'review-1',
      bookingId: 'booking-1',
      reviewerUserId: 'reviewer-1',
      ratedUserId: 'rated-1',
      reviewerName: 'Reviewer',
      score: 5,
      createdAt: DateTime(2026, 4, 7),
      updatedAt: DateTime(2026, 4, 7),
      reviewText: 'Great work',
      media: [
        ReviewMediaAttachment(
          id: 'media-1',
          type: ReviewMediaType.image,
          sourceUrl: 'https://media.dev.vihi.neosenth.com/review/images/a.jpg',
          thumbnailUrl:
              'https://media.dev.vihi.neosenth.com/review/thumbnails/a.jpg',
          mimeType: 'image/jpeg',
          width: 0,
          height: 0,
          durationMs: 0,
          sortOrder: 0,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reviewsRepositoryProvider.overrideWith((ref) => repository),
        ],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: ReviewComposerDialog(
              proName: 'Alex',
              bookingId: 'booking-1',
              ratedUserId: 'rated-1',
              existingReview: existingReview,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Update review'));
    await tester.pumpAndSettle();

    expect(repository.updatedScore, 5);
    expect(repository.updatedReviewText, 'Great work');
    expect(repository.updatedAttachments, isEmpty);
  });
}
