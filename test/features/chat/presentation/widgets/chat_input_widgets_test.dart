import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/widgets/chat_input_widgets.dart';

void main() {
  testWidgets('blocked action bar triggers delete and unblock callbacks', (
    tester,
  ) async {
    var deleteTapped = 0;
    var unblockTapped = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatBlockedActionBar(
            deleteLabel: 'Delete chat',
            unblockLabel: 'Unblock',
            onDeleteChat: () {
              deleteTapped++;
            },
            onUnblock: () {
              unblockTapped++;
            },
          ),
        ),
      ),
    );

    expect(find.text('Delete chat'), findsOneWidget);
    expect(find.text('Unblock'), findsOneWidget);

    await tester.tap(find.text('Delete chat'));
    await tester.pump();
    await tester.tap(find.text('Unblock'));
    await tester.pump();

    expect(deleteTapped, 1);
    expect(unblockTapped, 1);
  });

  testWidgets('blocked notice renders title and message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatBlockedNotice(
            title: "You can't message this account",
            message: 'This account has restricted this conversation.',
          ),
        ),
      ),
    );

    expect(find.text("You can't message this account"), findsOneWidget);
    expect(
      find.text('This account has restricted this conversation.'),
      findsOneWidget,
    );
  });
}
