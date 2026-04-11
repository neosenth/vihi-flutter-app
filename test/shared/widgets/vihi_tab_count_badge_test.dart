import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/shared/widgets/vihi_tab_count_badge.dart';

void main() {
  test('formatTabBadgeCount rounds counts as expected', () {
    expect(formatTabBadgeCount(0), isNull);
    expect(formatTabBadgeCount(1), '1');
    expect(formatTabBadgeCount(99), '99');
    expect(formatTabBadgeCount(100), '99+');
    expect(formatTabBadgeCount(999), '99+');
    expect(formatTabBadgeCount(1000), '1K+');
    expect(formatTabBadgeCount(1549), '1K+');
    expect(formatTabBadgeCount(12000), '12K+');
    expect(formatTabBadgeCount(1000000), '1M+');
  });

  testWidgets('VihiTabCountBadge hides zero counts', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VihiTabCountBadge(count: 0))),
    );

    expect(find.text('0'), findsNothing);
  });

  testWidgets('VihiTabCountBadge renders compact large counts', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VihiTabCountBadge(count: 1200))),
    );

    expect(find.text('1K+'), findsOneWidget);
  });
}
