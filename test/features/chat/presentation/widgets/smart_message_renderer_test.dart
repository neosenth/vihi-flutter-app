import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/widgets/smart_message_renderer.dart';

Widget _harness(ChatMessage message, {ValueChanged<String>? onActionPressed}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SmartMessageRenderer(
          message: message,
          onActionPressed: onActionPressed,
        ),
      ),
    ),
  );
}

ChatMessage _v1Message({
  required String templateId,
  String title = '',
  String body = '',
  String interactionState = 'pending',
  List<Map<String, dynamic>> clientActions = const <Map<String, dynamic>>[],
  Map<String, dynamic> dataHooks = const <String, dynamic>{},
  List<Map<String, dynamic>> attributes = const <Map<String, dynamic>>[],
}) {
  return ChatMessage(
    id: 'smart-1',
    text: '',
    isMe: false,
    time: DateTime.now(),
    type: MessageType.smart,
    data: {
      'smart_message_type': templateId.toUpperCase(),
      'smart_message_payload': jsonEncode({
        'schema_version': 'smart_message_payload_v1',
        'ui_template_id': templateId,
        'title': title,
        'body': body,
        'interaction_state': interactionState,
        'client_actions': clientActions,
        'data_hooks': dataHooks,
        'attributes': attributes,
      }),
    },
  );
}

void main() {
  testWidgets('renders hire confirmation v1 actions and dispatches keys', (
    tester,
  ) async {
    String? tappedAction;
    final message = _v1Message(
      templateId: 'hire_confirmation_v1',
      body: 'You have been hired for this job.',
      clientActions: const [
        {'key': 'ACKNOWLEDGE_HIRE', 'label': 'Acknowledge', 'style': 'primary'},
        {'key': 'OPEN_JOB', 'label': 'Open Job', 'style': 'secondary'},
      ],
    );

    await tester.pumpWidget(
      _harness(message, onActionPressed: (action) => tappedAction = action),
    );

    expect(find.text('Hire confirmation'), findsOneWidget);
    expect(find.text('You have been hired for this job.'), findsOneWidget);
    expect(find.text('Acknowledge'), findsOneWidget);
    expect(find.text('Open Job'), findsOneWidget);

    await tester.tap(find.text('Acknowledge'));
    await tester.pump();

    expect(tappedAction, 'ACKNOWLEDGE_HIRE');
  });

  testWidgets('renders rating request fallback title and attributes', (
    tester,
  ) async {
    final message = _v1Message(
      templateId: 'job_rating_request_v1',
      body: 'Please rate your recent job experience.',
      attributes: const [
        {'label': 'Worker', 'value': 'Alex Mason'},
        {'label': 'Job', 'value': 'Ceiling fan repair'},
      ],
      clientActions: const [
        {'key': 'OPEN_RATING_SHEET', 'label': 'Rate now', 'style': 'primary'},
      ],
    );

    await tester.pumpWidget(_harness(message));

    expect(find.text('Rate this job'), findsOneWidget);
    expect(
      find.text('Please rate your recent job experience.'),
      findsOneWidget,
    );
    expect(find.text('Worker'), findsOneWidget);
    expect(find.text('Alex Mason'), findsOneWidget);
    expect(find.text('Ceiling fan repair'), findsOneWidget);
    expect(find.text('Rate now'), findsOneWidget);
  });

  testWidgets('renders happy code cards without exposing code in payload', (
    tester,
  ) async {
    final message = _v1Message(
      templateId: 'happy_code_poster_session_v1',
      body: 'Use the actions below to view or refresh the happy code.',
      clientActions: const [
        {
          'key': 'FETCH_HAPPY_CODE_FOR_POSTER',
          'label': 'View Code',
          'style': 'primary',
        },
      ],
    );

    await tester.pumpWidget(_harness(message));

    expect(find.text('Happy code'), findsOneWidget);
    expect(
      find.text('Use the actions below to view or refresh the happy code.'),
      findsOneWidget,
    );
    expect(find.text('View Code'), findsOneWidget);
    expect(find.text('824611'), findsNothing);
  });
}
