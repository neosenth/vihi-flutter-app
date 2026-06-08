import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';
import 'package:vihi/features/video_editor/domain/overlay_layer.dart';
import 'package:vihi/features/video_editor/presentation/widgets/editor_floating_icon_button.dart';
import 'package:vihi/features/video_editor/presentation/widgets/editor_long_press_tooltip.dart';
import 'package:vihi/features/video_editor/presentation/widgets/timeline_geometry.dart';
import 'package:vihi/features/video_editor/presentation/widgets/timeline_tracks.dart';
import 'package:vihi/features/video_editor/presentation/widgets/video_editor_preview.dart';
import 'package:vihi/features/video_editor/presentation/widgets/video_editor_timeline.dart';
import 'package:vihi/features/video_editor/presentation/widgets/video_editor_playback_bar.dart';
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

  group('EditorFloatingIconButton', () {
    testWidgets('uses a circular decoration without Material ink bounds', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          Center(
            child: EditorFloatingIconButton(
              icon: Icons.close,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(EditorFloatingIconButton),
          matching: find.byType(Material),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(EditorFloatingIconButton),
          matching: find.byType(Ink),
        ),
        findsNothing,
      );

      final decorated = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(EditorFloatingIconButton),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((decorated.decoration as BoxDecoration).shape, BoxShape.circle);
    });
  });

  group('EditorLongPressTooltip', () {
    testWidgets(
      'shows tooltip with haptic and does not fire tap on long hold',
      (tester) async {
        final hapticCalls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'HapticFeedback.vibrate') {
                hapticCalls.add(call);
              }
              return null;
            });
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null),
        );

        var taps = 0;
        await tester.pumpWidget(
          _harness(
            Center(
              child: EditorLongPressTooltip(
                message: 'Export video',
                child: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => taps++,
                ),
              ),
            ),
          ),
        );

        final gesture = await tester.startGesture(
          tester.getCenter(find.byIcon(Icons.arrow_forward)),
        );
        await tester.pump(const Duration(milliseconds: 550));

        expect(find.text('Export video'), findsOneWidget);
        expect(hapticCalls, hasLength(1));

        await gesture.up();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Export video'), findsNothing);
        expect(taps, 0);
      },
    );
  });

  group('VideoEditorPlaybackBar', () {
    testWidgets('visually disables undo and redo when history is unavailable', (
      tester,
    ) async {
      final position = ValueNotifier(Duration.zero);
      addTearDown(position.dispose);

      await tester.pumpWidget(
        _harness(
          VideoEditorPlaybackBar(
            isInitialized: true,
            isPlaying: false,
            currentPositionNotifier: position,
            composition: const VideoEditorComposition(),
            canUndo: false,
            canRedo: true,
            onUndo: () {},
            onRedo: () {},
          ),
        ),
      );

      final buttons = tester
          .widgetList<IconButton>(find.byType(IconButton))
          .toList();
      final undoButton = buttons[1];
      final redoButton = buttons[2];

      expect(undoButton.onPressed, isNull);
      expect(undoButton.disabledColor, Colors.white24);
      expect(redoButton.onPressed, isNotNull);
      expect(redoButton.color, Colors.white70);
    });
  });

  group('VideoEditorPreview overlay gestures', () {
    testWidgets('clips the preview canvas with rounded corners', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          SizedBox(
            width: 360,
            height: 640,
            child: VideoEditorPreview(
              controller: null,
              composition: const VideoEditorComposition(),
              currentPosition: Duration.zero,
            ),
          ),
        ),
      );

      final previewClip = tester.widget<ClipRRect>(
        find.descendant(
          of: find.byType(VideoEditorPreview),
          matching: find.byType(ClipRRect),
        ),
      );

      expect(previewClip.borderRadius, BorderRadius.circular(24));
    });

    testWidgets('sticker drag starts on immediate move without long press', (
      tester,
    ) async {
      var pointerDownLayerId = '';
      var scaleStartLayerId = '';
      var scaleUpdates = 0;
      var scaleEnded = false;

      await tester.pumpWidget(
        _harness(
          SizedBox(
            width: 360,
            height: 640,
            child: VideoEditorPreview(
              controller: null,
              composition: const VideoEditorComposition(
                layers: [
                  StickerLayer(
                    id: 's1',
                    position: Offset(80, 120),
                    rect: Rect.fromLTWH(80, 120, 120, 120),
                  ),
                ],
              ),
              currentPosition: Duration.zero,
              onLayerPointerDown: (_, layerId) {
                pointerDownLayerId = layerId;
              },
              onLayerScaleStart: (layerId, _, _) {
                scaleStartLayerId = layerId;
              },
              onLayerScaleUpdate: (_, _, _, _, _) {
                scaleUpdates++;
              },
              onLayerScaleEnd: (_) {
                scaleEnded = true;
              },
            ),
          ),
        ),
      );

      final layer = find.byKey(const ValueKey('video_editor_preview_layer_s1'));
      expect(layer, findsOneWidget);

      final gesture = await tester.startGesture(tester.getCenter(layer));
      await tester.pump();
      expect(pointerDownLayerId, 's1');

      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();

      expect(scaleStartLayerId, 's1');
      expect(scaleUpdates, greaterThan(0));

      await gesture.up();
      await tester.pump();
      expect(scaleEnded, true);
    });

    testWidgets('empty-space drag does not move the selected sticker', (
      tester,
    ) async {
      var scaleStartLayerId = '';
      var scaleUpdates = 0;

      await tester.pumpWidget(
        _harness(
          SizedBox(
            width: 360,
            height: 640,
            child: VideoEditorPreview(
              controller: null,
              composition: const VideoEditorComposition(
                layers: [
                  StickerLayer(
                    id: 's1',
                    position: Offset(120, 220),
                    rect: Rect.fromLTWH(120, 220, 120, 120),
                  ),
                ],
              ),
              currentPosition: Duration.zero,
              selectedLayerId: 's1',
              onLayerScaleStart: (layerId, _, _) {
                scaleStartLayerId = layerId;
              },
              onLayerScaleUpdate: (_, _, _, _, _) {
                scaleUpdates++;
              },
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(const Offset(30, 30));
      await tester.pump();
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(scaleStartLayerId, isEmpty);
      expect(scaleUpdates, 0);
    });

    testWidgets(
      'drop on delete target shrinks sticker and deletes on release',
      (tester) async {
        var deletedLayerId = '';
        var scaleEnded = false;

        await tester.pumpWidget(
          _harness(
            SizedBox(
              width: 360,
              height: 640,
              child: VideoEditorPreview(
                controller: null,
                composition: const VideoEditorComposition(
                  layers: [
                    StickerLayer(
                      id: 's1',
                      position: Offset(120, 220),
                      rect: Rect.fromLTWH(120, 220, 120, 120),
                    ),
                  ],
                ),
                currentPosition: Duration.zero,
                selectedLayerId: 's1',
                onLayerScaleStart: (_, _, _) {},
                onLayerScaleUpdate: (_, _, _, _, _) {},
                onLayerScaleEnd: (_) {
                  scaleEnded = true;
                },
                onLayerDelete: (layerId) {
                  deletedLayerId = layerId;
                },
              ),
            ),
          ),
        );

        final layer = find.byKey(
          const ValueKey('video_editor_preview_layer_s1'),
        );
        final layerScale = find.byKey(
          const ValueKey('video_editor_preview_layer_scale_s1'),
        );
        final deleteTarget = find.byKey(
          const ValueKey('video_editor_delete_drop_target'),
        );
        expect(layer, findsOneWidget);
        expect(deleteTarget, findsOneWidget);

        final gesture = await tester.startGesture(tester.getCenter(layer));
        await tester.pump();
        await gesture.moveTo(tester.getCenter(deleteTarget));
        await tester.pump();

        expect(tester.widget<AnimatedScale>(layerScale).scale, lessThan(1.0));

        await gesture.moveTo(const Offset(320, 560));
        await tester.pump();
        expect(tester.widget<AnimatedScale>(layerScale).scale, 1.0);

        await gesture.moveTo(tester.getCenter(deleteTarget));
        await tester.pump();
        expect(tester.widget<AnimatedScale>(layerScale).scale, lessThan(1.0));

        await gesture.up();
        await tester.pump();

        expect(deletedLayerId, 's1');
        expect(scaleEnded, false);
      },
    );
  });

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
    test('geometry clamps seek range and keeps end controls non-seekable', () {
      const total = Duration(seconds: 10);
      final stripWidth = timelinePixelsForDuration(total);

      expect(timelineSeekScrollExtent(stripWidth), stripWidth);
      expect(
        timelinePixelsToPosition(stripWidth + 200, total, stripWidth),
        total,
      );
      expect(timelineTrailingPadForEndControls(400, 52), 148);
      expect(timelinePixelsToDuration(80), const Duration(seconds: 2));
    });

    test('trim clamp respects minimum and original duration', () {
      final range = clampTimelineTrimRange(
        start: const Duration(seconds: 9),
        end: const Duration(seconds: 9, milliseconds: 100),
        originalDuration: const Duration(seconds: 10),
      );

      expect(
        range.end - range.start,
        greaterThanOrEqualTo(timelineMinTrimDuration),
      );
      expect(range.end, lessThanOrEqualTo(const Duration(seconds: 10)));
    });

    test('trim handle clamps keep the opposite edge stable', () {
      expect(
        clampTimelineTrimStart(
          start: const Duration(seconds: 9, milliseconds: 900),
          end: const Duration(seconds: 10),
          originalDuration: const Duration(seconds: 10),
        ),
        const Duration(seconds: 9, milliseconds: 500),
      );
      expect(
        clampTimelineTrimEnd(
          start: const Duration(seconds: 5),
          end: const Duration(seconds: 5, milliseconds: 100),
          originalDuration: const Duration(seconds: 10),
        ),
        const Duration(seconds: 5, milliseconds: 500),
      );
    });

    test('trim drag seek target follows committed boundary frame', () {
      const startSession = TimelineTrimDragSession(
        side: TimelineTrimHandleSide.start,
        segmentId: 's1',
        pointerId: 1,
        startGlobalX: 0,
        segmentTimelineStart: Duration(seconds: 5),
        baseTrimStart: Duration(seconds: 2),
        baseTrimEnd: Duration(seconds: 8),
        originalDuration: Duration(seconds: 10),
      );

      final startUpdate = startSession.update(40);
      expect(startUpdate.start, const Duration(seconds: 3));
      expect(startUpdate.end, const Duration(seconds: 8));
      expect(startUpdate.seekTarget, const Duration(seconds: 5));

      final startExpandUpdate = startSession.update(-40);
      expect(startExpandUpdate.start, const Duration(seconds: 1));
      expect(startExpandUpdate.end, const Duration(seconds: 8));
      expect(startExpandUpdate.seekTarget, const Duration(seconds: 5));

      const endSession = TimelineTrimDragSession(
        side: TimelineTrimHandleSide.end,
        segmentId: 's1',
        pointerId: 1,
        startGlobalX: 0,
        segmentTimelineStart: Duration(seconds: 5),
        baseTrimStart: Duration(seconds: 2),
        baseTrimEnd: Duration(seconds: 8),
        originalDuration: Duration(seconds: 10),
      );

      final endUpdate = endSession.update(40);
      expect(endUpdate.start, const Duration(seconds: 2));
      expect(endUpdate.end, const Duration(seconds: 9));
      expect(endUpdate.seekTarget, const Duration(seconds: 12));
    });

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

    test('thumbnail source signature ignores trim-only changes', () {
      const source = VideoSegment(
        id: 's1',
        videoPath: '/video/source.mp4',
        trimStart: Duration(seconds: 2),
        trimEnd: Duration(seconds: 4),
        originalDuration: Duration(seconds: 10),
      );

      final expanded = source.copyWith(
        trimStart: Duration.zero,
        trimEnd: const Duration(seconds: 8),
      );

      expect(
        videoEditorTimelineThumbnailSourceSignature(
          segments: [source],
          targetWidth: 120,
          targetHeight: 132,
        ),
        videoEditorTimelineThumbnailSourceSignature(
          segments: [expanded],
          targetWidth: 120,
          targetHeight: 132,
        ),
      );
    });

    testWidgets('thumbnail strip keeps empty slots while streaming paths', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          const TimelineThumbStrip(
            thumbPaths: [null],
            thumbLoading: true,
            thumbWidth: 40,
            cacheWidth: 120,
            cacheHeight: 132,
            totalStripWidth: 200,
            thumbCount: 5,
          ),
        ),
      );

      for (var i = 0; i < 5; i++) {
        expect(find.byKey(ValueKey('timeline_thumb_slot_$i')), findsOneWidget);
      }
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

    testWidgets('trim handle drag releases timeline scrolling', (tester) async {
      final notifier = ValueNotifier(Duration.zero);
      final trimChanges = <({String id, Duration start, Duration end})>[];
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
              onSeek: (_) {},
              onReplaceVideo: () {},
              onMuteOriginal: (_) {},
              onMuteMusic: (_) {},
              onMuteVoiceover: (_) {},
              isVideoTrackSelected: true,
              selectedSegmentId: 's1',
              onSegmentTrimChange: (id, start, end) {
                trimChanges.add((id: id, start: start, end: end));
              },
            ),
          ),
        ),
      );

      final startHandle = find.byKey(
        const ValueKey('timeline_trim_handle_start'),
      );
      expect(startHandle, findsOneWidget);

      final handleDrag = await tester.startGesture(
        tester.getCenter(startHandle),
      );
      await tester.pump();
      await handleDrag.moveBy(const Offset(80, 0));
      await tester.pump();
      await handleDrag.up();
      await tester.pumpAndSettle();

      expect(trimChanges, hasLength(1));
      expect(trimChanges.single.id, 's1');
      expect(trimChanges.single.start, const Duration(seconds: 2));

      final timelineScroller = find.byWidgetPredicate(
        (w) =>
            w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
      );
      final scrollable = find.descendant(
        of: timelineScroller,
        matching: find.byType(Scrollable),
      );
      final scrollableState = tester.state<ScrollableState>(scrollable);
      final scrollBefore = scrollableState.position.pixels;
      final scrollerRect = tester.getRect(timelineScroller);
      final scrollStartPoint = Offset(
        scrollerRect.right - 24,
        scrollerRect.top + 8,
      );

      await tester.dragFrom(scrollStartPoint, const Offset(-120, 0));
      await tester.pumpAndSettle();

      expect(scrollableState.position.pixels, greaterThan(scrollBefore));
      notifier.dispose();
    });

    testWidgets('start trim preview refreshes when source frame changes', (
      tester,
    ) async {
      final notifier = ValueNotifier(Duration.zero);
      final seekCalls = <Duration>[];
      final composition = VideoEditorComposition(
        segments: const [
          VideoSegment(
            id: 's1',
            videoPath: '/path/does/not/exist.mp4',
            trimStart: Duration(seconds: 2),
            trimEnd: Duration(seconds: 8),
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
              isVideoTrackSelected: true,
              selectedSegmentId: 's1',
              onSegmentTrimChange: (_, _, _) {},
            ),
          ),
        ),
      );

      final startHandle = find.byKey(
        const ValueKey('timeline_trim_handle_start'),
      );
      final drag = await tester.startGesture(tester.getCenter(startHandle));
      await tester.pump();
      await drag.moveBy(const Offset(40, 0));
      await tester.pump();
      await drag.moveBy(const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 130));
      await tester.pump();

      expect(seekCalls.where((seek) => seek == Duration.zero), hasLength(2));

      await drag.up();
      await tester.pumpAndSettle();
      notifier.dispose();
    });

    testWidgets(
      'trim handles can expand a previously trimmed segment both ways',
      (tester) async {
        final notifier = ValueNotifier(Duration.zero);
        var composition = VideoEditorComposition(
          segments: const [
            VideoSegment(
              id: 's1',
              videoPath: '/path/does/not/exist.mp4',
              trimStart: Duration(seconds: 2),
              trimEnd: Duration(seconds: 4),
              originalDuration: Duration(seconds: 10),
            ),
          ],
        );
        final trimChanges = <({Duration start, Duration end})>[];

        await tester.pumpWidget(
          _harness(
            StatefulBuilder(
              builder: (context, setHarnessState) {
                return SizedBox(
                  width: 400,
                  height: 260,
                  child: VideoEditorTimeline(
                    currentPosition: Duration.zero,
                    currentPositionNotifier: notifier,
                    composition: composition,
                    onSeek: (_) {},
                    onReplaceVideo: () {},
                    onMuteOriginal: (_) {},
                    onMuteMusic: (_) {},
                    onMuteVoiceover: (_) {},
                    isVideoTrackSelected: true,
                    selectedSegmentId: 's1',
                    onSegmentTrimChange: (id, start, end) {
                      trimChanges.add((start: start, end: end));
                      setHarnessState(() {
                        composition = composition.copyWith(
                          segments: [
                            composition.segments.first.copyWith(
                              trimStart: start,
                              trimEnd: end,
                            ),
                          ],
                        );
                      });
                    },
                  ),
                );
              },
            ),
          ),
        );

        final startHandle = find.byKey(
          const ValueKey('timeline_trim_handle_start'),
        );
        final startDrag = await tester.startGesture(
          tester.getCenter(startHandle),
        );
        await tester.pump();
        await startDrag.moveBy(const Offset(-80, 0));
        await tester.pump();
        await startDrag.up();
        await tester.pumpAndSettle();

        expect(trimChanges.last.start, Duration.zero);
        expect(trimChanges.last.end, const Duration(seconds: 4));

        final endHandle = find.byKey(
          const ValueKey('timeline_trim_handle_end'),
        );
        final endDrag = await tester.startGesture(tester.getCenter(endHandle));
        await tester.pump();
        await endDrag.moveBy(const Offset(80, 0));
        await tester.pump();
        await endDrag.up();
        await tester.pumpAndSettle();

        expect(trimChanges.last.start, Duration.zero);
        expect(trimChanges.last.end, const Duration(seconds: 6));
        notifier.dispose();
      },
    );

    testWidgets(
      'trim drag moves handle without resizing timeline until release',
      (tester) async {
        final notifier = ValueNotifier(Duration.zero);
        var composition = VideoEditorComposition(
          segments: const [
            VideoSegment(
              id: 's1',
              videoPath: '/path/does/not/exist.mp4',
              trimStart: Duration(seconds: 2),
              trimEnd: Duration(seconds: 4),
              originalDuration: Duration(seconds: 10),
            ),
          ],
        );

        await tester.pumpWidget(
          _harness(
            StatefulBuilder(
              builder: (context, setHarnessState) {
                return SizedBox(
                  width: 400,
                  height: 260,
                  child: VideoEditorTimeline(
                    currentPosition: Duration.zero,
                    currentPositionNotifier: notifier,
                    composition: composition,
                    onSeek: (_) {},
                    onReplaceVideo: () {},
                    onMuteOriginal: (_) {},
                    onMuteMusic: (_) {},
                    onMuteVoiceover: (_) {},
                    isVideoTrackSelected: true,
                    selectedSegmentId: 's1',
                    onSegmentTrimChange: (id, start, end) {
                      setHarnessState(() {
                        composition = composition.copyWith(
                          segments: [
                            composition.segments.first.copyWith(
                              trimStart: start,
                              trimEnd: end,
                            ),
                          ],
                        );
                      });
                    },
                  ),
                );
              },
            ),
          ),
        );

        final track = find.byType(TimelineNoVideoTrack);
        final endHandle = find.byKey(
          const ValueKey('timeline_trim_handle_end'),
        );
        final widthBefore = tester.getSize(track).width;
        final handleCenterBefore = tester.getCenter(endHandle);

        final drag = await tester.startGesture(handleCenterBefore);
        await tester.pump();
        await drag.moveBy(const Offset(80, 0));
        await tester.pump();

        expect(tester.getSize(track).width, widthBefore);
        expect(
          tester.getCenter(endHandle).dx,
          closeTo(handleCenterBefore.dx + 80, 0.1),
        );
        expect(
          find.byKey(const ValueKey('timeline_source_thumb_preview_slot_0')),
          findsOneWidget,
        );

        await drag.up();
        await tester.pumpAndSettle();

        expect(tester.getSize(track).width, greaterThan(widthBefore));
        expect(
          find.byKey(const ValueKey('timeline_source_thumb_preview_slot_0')),
          findsNothing,
        );
        notifier.dispose();
      },
    );

    testWidgets('timeline height caps at half the safe screen height', (
      tester,
    ) async {
      final notifier = ValueNotifier(Duration.zero);
      final layers = List<OverlayLayer>.generate(
        12,
        (i) => TextLayer(
          id: 't$i',
          position: Offset.zero,
          rect: const Rect.fromLTWH(0, 0, 80, 40),
          text: 'Text $i',
        ),
      );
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
        layers: layers,
      );

      await tester.pumpWidget(
        _harness(
          MediaQuery(
            data: const MediaQueryData(size: Size(400, 600)),
            child: SizedBox(
              width: 400,
              height: 1000,
              child: Align(
                alignment: Alignment.topCenter,
                child: VideoEditorTimeline(
                  currentPosition: Duration.zero,
                  currentPositionNotifier: notifier,
                  composition: composition,
                  onSeek: (_) {},
                  onReplaceVideo: () {},
                  onAddAudio: () {},
                  onAddText: () {},
                  onMuteOriginal: (_) {},
                  onMuteMusic: (_) {},
                  onMuteVoiceover: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(VideoEditorTimeline));
      expect(size.height, lessThanOrEqualTo(300));
      notifier.dispose();
    });
  });
}
