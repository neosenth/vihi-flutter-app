// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('Widget smoke test', (WidgetTester tester) async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();

    // Basic framework smoke test independent of native plugin setup.
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: Text('ViHi')),
        ),
      ),
    );

    expect(find.text('ViHi'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
