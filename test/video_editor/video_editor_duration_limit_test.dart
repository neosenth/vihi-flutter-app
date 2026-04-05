import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/domain/video_editor_callbacks.dart';
import 'package:vihi/features/video_editor/domain/video_editor_config.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';
import 'package:vihi/features/video_editor/presentation/providers/video_editor_provider.dart';
import 'package:vihi/features/video_editor/presentation/screens/video_editor_screen.dart';

void main() {
  group('VideoEditorScreen 60s limit', () {
    Future<ProviderContainer> pumpEditor(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: VideoEditorScreen(
              config: const VideoEditorConfig(
                maxDuration: Duration(seconds: 60),
              ),
              callbacks: VideoEditorCallbacksImpl(
                onExport: (_) {},
                onCancel: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return ProviderScope.containerOf(
        tester.element(find.byType(VideoEditorScreen)),
      );
    }

    testWidgets(
      'export stays disabled until composition is trimmed under the cap',
      (tester) async {
        final container = await pumpEditor(tester);
        final notifier = container.read(videoEditorProvider.notifier);

        notifier.setSegments(const [
          VideoSegment(
            id: 'clip_1',
            videoPath: '/tmp/does_not_exist.mp4',
            trimStart: Duration.zero,
            trimEnd: Duration(seconds: 75),
            originalDuration: Duration(seconds: 75),
          ),
        ]);
        await tester.pump();

        expect(find.textContaining('Trim to 1:00 to continue'), findsOneWidget);
        final exportButton = tester.widget<IconButton>(
          find.byKey(const ValueKey('video_editor_export_button')),
        );
        expect(exportButton.onPressed, isNull);

        notifier.setSegments(const [
          VideoSegment(
            id: 'clip_1',
            videoPath: '/tmp/does_not_exist.mp4',
            trimStart: Duration.zero,
            trimEnd: Duration(seconds: 60),
            originalDuration: Duration(seconds: 75),
          ),
        ]);
        await tester.pump();

        expect(find.textContaining('Limit reached'), findsOneWidget);
        final enabledExportButton = tester.widget<IconButton>(
          find.byKey(const ValueKey('video_editor_export_button')),
        );
        expect(enabledExportButton.onPressed, isNotNull);
      },
    );

    testWidgets('adding clips is blocked once the cap is reached', (
      tester,
    ) async {
      final container = await pumpEditor(tester);
      final notifier = container.read(videoEditorProvider.notifier);

      notifier.setSegments(const [
        VideoSegment(
          id: 'clip_1',
          videoPath: '/tmp/does_not_exist.mp4',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 60),
          originalDuration: Duration(seconds: 60),
        ),
      ]);
      await tester.pump();

      await tester.tap(find.text('Add'));
      await tester.pump();

      expect(
        find.text(
          'You have reached the 60s limit. Trim or delete to add another clip.',
        ),
        findsOneWidget,
      );
    });
  });
}
