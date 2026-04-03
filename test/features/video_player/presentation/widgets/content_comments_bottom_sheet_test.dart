import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/features/feed/domain/content_comment.dart';
import 'package:vihi/features/video_player/presentation/widgets/content_comments_bottom_sheet.dart';
import 'package:vihi/l10n/app_localizations.dart';

Widget _sheetHarness(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

Finder _commentTextInList(String text) {
  return find.descendant(of: find.byType(ListView), matching: find.text(text));
}

ContentComment _comment({
  required String id,
  required String authorId,
  required String authorUsername,
  required String text,
  DateTime? createdAt,
  String? parentId,
  int likeCount = 0,
  int replyCount = 0,
  bool isLiked = false,
}) {
  return ContentComment(
    id: id,
    authorId: authorId,
    authorUsername: authorUsername,
    text: text,
    createdAt: createdAt,
    parentId: parentId,
    likeCount: likeCount,
    replyCount: replyCount,
    isLiked: isLiked,
  );
}

void main() {
  testWidgets('reply focuses the composer and opens the keyboard', (
    tester,
  ) async {
    await tester.pumpWidget(
      _sheetHarness(
        ContentCommentsBottomSheet(
          videoId: 'video-1',
          fetchComments: (_) async => [
            _comment(
              id: 'comment-1',
              authorId: 'author-1',
              authorUsername: 'alice',
              text: 'Hello there',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reply'));
    await tester.pump();
    await tester.pump();

    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.focusNode.hasFocus, isTrue);
  });

  testWidgets('optimistic create inserts immediately and reverts on failure', (
    tester,
  ) async {
    final completer = Completer<ContentComment>();

    await tester.pumpWidget(
      _sheetHarness(
        ContentCommentsBottomSheet(
          videoId: 'video-1',
          currentUsername: 'me',
          currentUserId: 'me-id',
          fetchComments: (_) async => const [],
          postComment: (_, text, {parentId, currentCommentCount}) =>
              completer.future,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'New comment');
    await tester.tap(find.byIcon(Iconsax.send_1_copy));
    await tester.pump();

    expect(_commentTextInList('New comment'), findsOneWidget);

    completer.completeError(Exception('failed'));
    await tester.pump();
    await tester.pump();

    expect(_commentTextInList('New comment'), findsNothing);
  });

  testWidgets('optimistic edit reverts on failure', (tester) async {
    final completer = Completer<ContentComment>();

    await tester.pumpWidget(
      _sheetHarness(
        ContentCommentsBottomSheet(
          videoId: 'video-1',
          currentUsername: 'me',
          currentUserId: 'me-id',
          fetchComments: (_) async => [
            _comment(
              id: 'comment-1',
              authorId: 'me-id',
              authorUsername: 'me',
              text: 'Original',
            ),
          ],
          updateComment: (_, __) => completer.future,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(const ValueKey('comment-comment-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit comment'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Edited');
    await tester.tap(find.byIcon(Iconsax.send_1_copy));
    await tester.pump();

    expect(_commentTextInList('Edited'), findsOneWidget);

    completer.completeError(Exception('failed'));
    await tester.pump();
    await tester.pump();

    expect(_commentTextInList('Original'), findsOneWidget);
    expect(_commentTextInList('Edited'), findsNothing);
  });

  testWidgets('optimistic delete reverts on failure', (tester) async {
    final completer = Completer<void>();

    await tester.pumpWidget(
      _sheetHarness(
        ContentCommentsBottomSheet(
          videoId: 'video-1',
          currentUsername: 'me',
          currentUserId: 'me-id',
          fetchComments: (_) async => [
            _comment(
              id: 'comment-1',
              authorId: 'me-id',
              authorUsername: 'me',
              text: 'Delete me',
            ),
          ],
          deleteComment: (_, __, {amount}) => completer.future,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(const ValueKey('comment-comment-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete comment'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pump();

    expect(_commentTextInList('Delete me'), findsNothing);

    completer.completeError(Exception('failed'));
    await tester.pump();
    await tester.pump();

    expect(_commentTextInList('Delete me'), findsOneWidget);
  });

  testWidgets('liked comments render a filled heart and compact time', (
    tester,
  ) async {
    final createdAt = DateTime.now().subtract(const Duration(minutes: 5));

    await tester.pumpWidget(
      _sheetHarness(
        ContentCommentsBottomSheet(
          videoId: 'video-1',
          fetchComments: (_) async => [
            _comment(
              id: 'comment-1',
              authorId: 'author-1',
              authorUsername: 'alice',
              text: 'Nice one',
              createdAt: createdAt,
              likeCount: 1,
              isLiked: true,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Iconsax.heart), findsOneWidget);
    expect(find.text('5m'), findsOneWidget);
  });
}
