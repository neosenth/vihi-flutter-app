import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/domain/video_editor_callbacks.dart';
import 'package:vihi/features/video_editor/domain/video_editor_config.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';
import 'package:vihi/features/video_editor/presentation/providers/video_editor_provider.dart';
import 'package:vihi/features/video_editor/presentation/screens/video_editor_screen.dart';
import 'package:vihi/features/video_editor/presentation/widgets/editor_floating_icon_button.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  group('VideoEditorScreen 60s limit', () {
    Future<ProviderContainer> pumpEditor(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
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
      'export attempt shows a dialog until composition is trimmed under the cap',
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

        final exportButton = tester.widget<EditorFloatingIconButton>(
          find.byKey(const ValueKey('video_editor_export_button')),
        );
        expect(exportButton.onPressed, isNotNull);

        await tester.tap(
          find.byKey(const ValueKey('video_editor_export_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Video is too long'), findsOneWidget);
        expect(
          find.text(
            'Your video is longer than 60 seconds. Please trim it to continue.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('OK'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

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

        final enabledExportButton = tester.widget<EditorFloatingIconButton>(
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
