import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/features/chat/presentation/widgets/dialogs/rating_dialog.dart';

void main() {
  testWidgets('submits rating and review text', (tester) async {
    int submittedRating = 0;
    String submittedReview = '';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => RatingDialog(
                    engineerName: 'Alex',
                    onSubmit: (rating, review, attachments) async {
                      submittedRating = rating;
                      submittedReview = review;
                    },
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Iconsax.star_copy).at(3));
    await tester.enterText(find.byType(TextField), 'Solid work');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(submittedRating, 4);
    expect(submittedReview, 'Solid work');
  });
}
