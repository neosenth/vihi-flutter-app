import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/shared/widgets/skeletons.dart';
import 'package:vihi/shared/widgets/vihi_image.dart';

void main() {
  testWidgets('VihiSkeletonGroup renders a shared shimmer skeleton tree', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: VihiSkeletonGroup(
            child: Column(
              children: [
                VihiSkeletonAvatar(),
                VihiSkeletonLine(widthFactor: 0.6),
                VihiSkeletonReviewCard(),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byType(VihiSkeletonGroup), findsOneWidget);
    expect(find.byType(VihiSkeletonAvatar), findsOneWidget);
    expect(find.byType(VihiSkeletonLine), findsWidgets);
    expect(find.byType(VihiSkeletonReviewCard), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('VihiSkeletonGroup honors disabled animations', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: VihiSkeletonGroup(
              child: VihiSkeleton(width: 120, height: 20),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(VihiSkeleton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('VihiSkeletonVideoGrid renders stable tile count', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: VihiSkeletonVideoGrid(itemCount: 6)),
      ),
    );

    expect(find.byType(VihiSkeletonVideoTile), findsNWidgets(6));
  });

  testWidgets('VihiSkeletonGroup keeps scroll gestures available', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 240,
            child: VihiSkeletonGroup(
              child: ListView.builder(
                controller: controller,
                itemCount: 16,
                itemBuilder: (context, index) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: VihiSkeleton(height: 64),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -180));
    await tester.pump();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('VihiSkeletonFullscreenVideo renders dark video scaffold', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: VihiSkeletonFullscreenVideo()),
    );

    expect(find.byType(VihiSkeletonFullscreenVideo), findsOneWidget);
    expect(find.byType(VihiSkeletonGroup), findsOneWidget);
    expect(find.byType(VihiSkeleton), findsWidgets);
  });

  testWidgets('VihiImage exposes reusable skeleton placeholder builders', (
    tester,
  ) async {
    final placeholder = VihiImage.skeletonPlaceholder(width: 80, height: 40);
    final avatarPlaceholder = VihiImage.avatarSkeletonPlaceholder(size: 32);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Column(
                children: [
                  placeholder(context, 'https://example.com/a.png'),
                  avatarPlaceholder(context, 'https://example.com/b.png'),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.byType(VihiSkeletonGroup), findsNWidgets(2));
    expect(find.byType(VihiSkeletonAvatar), findsOneWidget);
  });
}
