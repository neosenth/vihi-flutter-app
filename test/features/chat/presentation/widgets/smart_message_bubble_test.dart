import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/widgets/message_bubbles/misc_message_bubbles.dart';

Widget _harness(ChatMessage message) {
  return MaterialApp(
    home: Scaffold(
      body: Center(child: SmartMessageBubble(message: message)),
    ),
  );
}

ChatMessage _smartMessage({
  String smartType = 'BID_ACCEPTED',
  Map<String, dynamic>? payload,
  Map<String, dynamic>? extraData,
}) {
  return ChatMessage(
    id: 'm-1',
    text: '',
    isMe: false,
    time: DateTime.now(),
    type: MessageType.smart,
    data: {
      'smart_message_type': smartType,
      'smart_message_payload': jsonEncode(payload ?? <String, dynamic>{}),
      ...?extraData,
    },
  );
}

void main() {
  testWidgets('renders accepted smart-message status', (tester) async {
    final message = _smartMessage(
      smartType: 'BID_ACCEPTED',
      payload: {'action_state': 'accepted'},
    );

    await tester.pumpWidget(_harness(message));

    expect(find.text('Bid accepted'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
  });

  testWidgets('renders denied smart-message status', (tester) async {
    final message = _smartMessage(
      smartType: 'BID_ACCEPTED',
      payload: {'action_state': 'denied'},
    );

    await tester.pumpWidget(_harness(message));

    expect(find.text('Denied'), findsOneWidget);
  });

  testWidgets('renders server-driven action labels', (tester) async {
    final message = _smartMessage(
      smartType: 'JOB_CARD',
      payload: {
        'action_state': 'pending',
        'available_actions': ['ACCEPT_BID', 'DENY_BID'],
        'primary_action_id': 'ACCEPT_BID',
        'secondary_action_id': 'DENY_BID',
        'primary_action_label': 'Approve',
        'secondary_action_label': 'Decline',
      },
    );

    await tester.pumpWidget(_harness(message));

    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
  });

  testWidgets('prefers payload title/message overrides', (tester) async {
    final message = _smartMessage(
      smartType: 'CUSTOM_ALERT',
      payload: {
        'title': 'Schedule Visit',
        'message': 'Visit is due tomorrow at 10 AM.',
      },
    );

    await tester.pumpWidget(_harness(message));

    expect(find.text('Schedule Visit'), findsOneWidget);
    expect(find.text('Visit is due tomorrow at 10 AM.'), findsOneWidget);
  });
}
