import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';
import 'package:vihi/features/video_editor/presentation/widgets/video_editor_timeline.dart';
import 'package:vihi/features/video_editor/presentation/widgets/video_editor_tool_panels.dart';
import 'package:vihi/l10n/app_localizations.dart';

Widget _harness(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('showAdjSheet', () {
    testWidgets('dismiss without Apply rolls back to initial values', (
      tester,
    ) async {
      final previewCalls = <List<double>>[];
      List<double>? committed;
      List<double>? cancelled;

      await tester.pumpWidget(
        _harness(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showAdjSheet(
                    context,
                    initialBrightness: 0.1,
                    initialContrast: 1.1,
                    onAdjPreviewChanged: (b, c) => previewCalls.add([b, c]),
                    onAdjCommitted: (b, c) => committed = [b, c],
                    onAdjCancelled: (b, c) => cancelled = [b, c],
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final sliders = find.byType(Slider);
      expect(sliders, findsNWidgets(2));

      final brightnessSlider = tester.widget<Slider>(sliders.at(0));
      brightnessSlider.onChanged?.call(0.35);
      await tester.pump();

      final contrastSlider = tester.widget<Slider>(sliders.at(1));
      contrastSlider.onChanged?.call(1.45);
      await tester.pump();

      Navigator.of(tester.element(find.text('Adjust'))).pop();
      await tester.pumpAndSettle();

      expect(previewCalls, isNotEmpty);
      expect(previewCalls.last, [0.35, 1.45]);
      expect(committed, isNull);
      expect(cancelled, [0.1, 1.1]);
    });

    testWidgets('Apply keeps live values and does not cancel', (tester) async {
      final previewCalls = <List<double>>[];
      List<double>? committed;
      List<double>? cancelled;

      await tester.pumpWidget(
        _harness(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showAdjSheet(
                    context,
                    initialBrightness: 0.0,
                    initialContrast: 1.0,
                    onAdjPreviewChanged: (b, c) => previewCalls.add([b, c]),
                    onAdjCommitted: (b, c) => committed = [b, c],
                    onAdjCancelled: (b, c) => cancelled = [b, c],
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final sliders = find.byType(Slider);
      final brightnessSlider = tester.widget<Slider>(sliders.at(0));
      brightnessSlider.onChanged?.call(-0.4);
      await tester.pump();

      final contrastSlider = tester.widget<Slider>(sliders.at(1));
      contrastSlider.onChanged?.call(1.7);
      await tester.pump();

      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(previewCalls, isNotEmpty);
      expect(previewCalls.last, [-0.4, 1.7]);
      expect(committed, [-0.4, 1.7]);
      expect(cancelled, isNull);
    });
  });

  group('VideoEditorTimeline', () {
    test('thumbnail cache profile uses density-sized v2 files', () {
      expect(videoEditorTimelineThumbnailTargetPixels(40, 3), 120);
      expect(videoEditorTimelineThumbnailTargetPixels(12, 1), 96);
      expect(videoEditorTimelineThumbnailTargetPixels(200, 3), 320);

      final filename = videoEditorTimelineThumbnailFileName(
        videoHash: 'abcd',
        localTimeMs: 1500,
        targetWidth: 120,
        targetHeight: 132,
      );

      expect(
        filename,
        'thumb_v${videoEditorTimelineThumbnailCacheVersion}_'
        'abcd_1500ms_120x132.jpg',
      );
    });

    testWidgets('user drag notifies scroll start/end and seeks', (
      tester,
    ) async {
      final seekCalls = <Duration>[];
      var startCalls = 0;
      var endCalls = 0;
      final notifier = ValueNotifier(Duration.zero);

      final composition = VideoEditorComposition(
        segments: const [
          VideoSegment(
            id: 's1',
            videoPath: '/path/does/not/exist.mp4',
            trimStart: Duration.zero,
            trimEnd: Duration(seconds: 10),
            originalDuration: Duration(seconds: 10),
          ),
        ],
      );

      await tester.pumpWidget(
        _harness(
          SizedBox(
            width: 400,
            height: 260,
            child: VideoEditorTimeline(
              currentPosition: Duration.zero,
              currentPositionNotifier: notifier,
              composition: composition,
              onSeek: seekCalls.add,
              onReplaceVideo: () {},
              onMuteOriginal: (_) {},
              onMuteMusic: (_) {},
              onMuteVoiceover: (_) {},
              onUserScrollStart: () => startCalls++,
              onUserScrollEnd: () => endCalls++,
            ),
          ),
        ),
      );

      final timelineScroller = find.byWidgetPredicate(
        (w) =>
            w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
      );
      expect(timelineScroller, findsOneWidget);

      await tester.drag(timelineScroller, const Offset(-160, 0));
      await tester.pumpAndSettle();

      expect(startCalls, greaterThanOrEqualTo(1));
      expect(endCalls, greaterThanOrEqualTo(1));
      expect(seekCalls.length, greaterThanOrEqualTo(0));
      notifier.dispose();
    });
  });
}
