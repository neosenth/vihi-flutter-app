import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/shared/widgets/vihi_empty_state.dart';

void main() {
  testWidgets('renders shared empty state content and icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: VihiEmptyState(
            title: 'No items yet',
            message: 'Content will show up here when it is available.',
            icon: Iconsax.search_normal_copy,
          ),
        ),
      ),
    );

    expect(find.byIcon(Iconsax.search_normal_copy), findsOneWidget);
    expect(find.text('No items yet'), findsOneWidget);
    expect(
      find.text('Content will show up here when it is available.'),
      findsOneWidget,
    );
  });

  testWidgets('renders scrollable empty state wrapper', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: VihiScrollableEmptyState(
            title: 'Nothing here yet',
            message: 'Pull to refresh once content is available.',
          ),
        ),
      ),
    );

    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(
      find.text('Pull to refresh once content is available.'),
      findsOneWidget,
    );
    expect(find.byType(ListView), findsOneWidget);
  });
}
