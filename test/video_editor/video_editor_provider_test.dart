import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi/features/video_editor/domain/audio_track.dart';
import 'package:vihi/features/video_editor/domain/overlay_layer.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';
import 'package:vihi/features/video_editor/presentation/providers/video_editor_provider.dart';

void main() {
  group('VideoEditorNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state is empty composition', () {
      final composition = container.read(videoEditorProvider);
      expect(composition.segments, isEmpty);
      expect(composition.layers, isEmpty);
      expect(composition.audioTracks, isEmpty);
    });

    test('setSegments updates first segment and duration', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/video.mp4',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 30),
        ),
      ]);
      final c = container.read(videoEditorProvider);
      expect(c.primarySegment?.videoPath, '/video.mp4');
      expect(c.totalDuration, const Duration(seconds: 30));
    });

    test('setInitialSegments treats the first editor clip as baseline', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setInitialSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/video.mp4',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 30),
        ),
      ]);

      expect(notifier.canUndo, false);
      expect(notifier.canRedo, false);
      notifier.undo();
      final c = container.read(videoEditorProvider);
      expect(c.segments.length, 1);
      expect(c.primarySegment?.videoPath, '/video.mp4');
    });

    test('setSegmentTrim updates selected segment range', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 60),
        ),
      ]);
      notifier.setSegmentTrim(
        's1',
        const Duration(seconds: 5),
        const Duration(seconds: 20),
      );
      final c = container.read(videoEditorProvider);
      expect(c.primarySegment?.trimStart, const Duration(seconds: 5));
      expect(c.primarySegment?.trimEnd, const Duration(seconds: 20));
    });

    test('addLayer adds to layers', () {
      final layer = TextLayer(
        id: 'l1',
        position: Offset.zero,
        rect: Rect.fromLTWH(0, 0, 100, 50),
        text: 'Hi',
      );
      container.read(videoEditorProvider.notifier).addLayer(layer);
      final c = container.read(videoEditorProvider);
      expect(c.layers.length, 1);
      expect(c.layers.first.id, 'l1');
    });

    test('removeLayer removes by id', () {
      final layer = TextLayer(
        id: 'l1',
        position: Offset.zero,
        rect: Rect.fromLTWH(0, 0, 100, 50),
        text: 'Hi',
      );
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addLayer(layer);
      notifier.removeLayer('l1');
      final c = container.read(videoEditorProvider);
      expect(c.layers, isEmpty);
    });

    test('undo reverts last change', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
        ),
      ]);
      final afterSet = container.read(videoEditorProvider);
      notifier.setSegmentTrim(
        's1',
        const Duration(seconds: 1),
        const Duration(seconds: 5),
      );
      expect(
        container.read(videoEditorProvider).primarySegment?.trimStart,
        const Duration(seconds: 1),
      );
      notifier.undo();
      final c = container.read(videoEditorProvider);
      expect(c.primarySegment?.trimStart, afterSet.primarySegment?.trimStart);
      expect(c.primarySegment?.trimEnd, afterSet.primarySegment?.trimEnd);
    });

    test('redo re-applies undone change', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
        ),
      ]);
      notifier.setSegmentTrim(
        's1',
        const Duration(seconds: 1),
        const Duration(seconds: 5),
      );
      notifier.undo();
      expect(
        container.read(videoEditorProvider).primarySegment?.trimStart,
        Duration.zero,
      );
      notifier.redo();
      expect(
        container.read(videoEditorProvider).primarySegment?.trimStart,
        const Duration(seconds: 1),
      );
    });

    test('canUndo and canRedo reflect stack state', () {
      final notifier = container.read(videoEditorProvider.notifier);
      expect(notifier.canUndo, false);
      expect(notifier.canRedo, false);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
        ),
      ]);
      expect(notifier.canUndo, true);
      expect(notifier.canRedo, false);
      notifier.undo();
      expect(notifier.canUndo, false);
      expect(notifier.canRedo, true);
    });

    test('same-value segment update does not create redundant undo entry', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments([
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
          originalDuration: Duration(seconds: 10),
        ),
      ]);

      notifier.setSegments([
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
          originalDuration: Duration(seconds: 10),
        ),
      ]);

      notifier.undo();
      expect(container.read(videoEditorProvider).segments, isEmpty);
    });

    test('reset clears state and stacks', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
        ),
      ]);
      notifier.reset();
      final c = container.read(videoEditorProvider);
      expect(c.segments, isEmpty);
      expect(c.layers, isEmpty);
      expect(c.audioTracks, isEmpty);
      expect(notifier.canUndo, false);
      expect(notifier.canRedo, false);
    });

    test('setMuteOriginal supports undo', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
        ),
      ]);
      notifier.setMuteOriginal(true);
      notifier.undo();
      final c = container.read(videoEditorProvider);
      expect(c.muteOriginal, false);
      expect(c.segments.length, 1);
    });

    test('preview adjustment commits as one undoable edit', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
        ),
      ]);
      notifier.previewAdj(brightness: 0.4, contrast: 1.5);
      expect(container.read(videoEditorProvider).brightness, 0.4);
      notifier.commitAdj(brightness: 0.4, contrast: 1.5);
      notifier.undo();
      final c = container.read(videoEditorProvider);
      expect(c.brightness, 0.0);
      expect(c.contrast, 0.0);
      expect(c.segments.length, 1);
      notifier.redo();
      expect(container.read(videoEditorProvider).brightness, 0.4);
    });

    test('same-value layer commit does not create redundant undo entry', () {
      final notifier = container.read(videoEditorProvider.notifier);
      final layer = TextLayer(
        id: 'l1',
        position: Offset.zero,
        rect: Rect.fromLTWH(0, 0, 100, 50),
        text: 'Hi',
      );
      notifier.addLayer(layer);
      notifier.commitLayerUpdate(
        'l1',
        layer.copyWith(
          position: Offset.zero,
          rect: Rect.fromLTWH(0, 0, 100, 50),
        ),
      );

      notifier.undo();
      expect(container.read(videoEditorProvider).layers, isEmpty);
    });

    test('preview adjustment can be cancelled without touching undo stack', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 's1',
          videoPath: '/v',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
        ),
      ]);
      notifier.previewAdj(brightness: -0.3, contrast: 1.7);
      notifier.cancelPreviewMutation();
      expect(container.read(videoEditorProvider).brightness, 0.0);
      notifier.undo();
      expect(container.read(videoEditorProvider).segments, isEmpty);
    });

    test('restoreState replaces state and clears undo/redo', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.setSegments(const [
        VideoSegment(
          id: 'sA',
          videoPath: '/a',
          trimStart: Duration(seconds: 2),
          trimEnd: Duration(seconds: 15),
        ),
      ]);
      final saved = container.read(videoEditorProvider);
      notifier.setSegments(const [
        VideoSegment(
          id: 'sB',
          videoPath: '/b',
          trimStart: Duration.zero,
          trimEnd: Duration(seconds: 10),
        ),
      ]);
      notifier.restoreState(saved);
      final c = container.read(videoEditorProvider);
      expect(c.primarySegment?.videoPath, '/a');
      expect(c.primarySegment?.trimStart, const Duration(seconds: 2));
      expect(c.primarySegment?.trimEnd, const Duration(seconds: 15));
      expect(notifier.canUndo, false);
      expect(notifier.canRedo, false);
    });

    // ── Audio track tests ──────────────────────────────────────────

    test('addAudioTrack adds to audioTracks', () {
      final notifier = container.read(videoEditorProvider.notifier);
      final track = AudioTrack(
        id: 'a1',
        path: '/audio.mp3',
        label: 'Test Track',
        endTime: Duration(seconds: 30),
      );
      final added = notifier.addAudioTrack(track);
      expect(added, true);
      final c = container.read(videoEditorProvider);
      expect(c.audioTracks.length, 1);
      expect(c.audioTracks.first.id, 'a1');
      expect(c.audioTracks.first.label, 'Test Track');
    });

    test('addAudioTrack respects maxAudioTracks limit', () {
      final notifier = container.read(videoEditorProvider.notifier);
      for (int i = 0; i < maxAudioTracks; i++) {
        notifier.addAudioTrack(
          AudioTrack(
            id: 'a$i',
            path: '/audio$i.mp3',
            endTime: Duration(seconds: 10),
          ),
        );
      }
      final added = notifier.addAudioTrack(
        AudioTrack(
          id: 'overflow',
          path: '/overflow.mp3',
          endTime: Duration(seconds: 10),
        ),
      );
      expect(added, false);
      expect(
        container.read(videoEditorProvider).audioTracks.length,
        maxAudioTracks,
      );
    });

    test('removeAudioTrack removes by id', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addAudioTrack(
        AudioTrack(
          id: 'a1',
          path: '/audio.mp3',
          endTime: Duration(seconds: 30),
        ),
      );
      notifier.addAudioTrack(
        AudioTrack(
          id: 'a2',
          path: '/audio2.mp3',
          endTime: Duration(seconds: 20),
        ),
      );
      notifier.removeAudioTrack('a1');
      final c = container.read(videoEditorProvider);
      expect(c.audioTracks.length, 1);
      expect(c.audioTracks.first.id, 'a2');
    });

    test('toggleAudioTrackMute toggles mute flag', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addAudioTrack(
        AudioTrack(
          id: 'a1',
          path: '/audio.mp3',
          endTime: Duration(seconds: 30),
        ),
      );
      expect(
        container.read(videoEditorProvider).audioTracks.first.muted,
        false,
      );
      notifier.toggleAudioTrackMute('a1');
      expect(container.read(videoEditorProvider).audioTracks.first.muted, true);
      notifier.toggleAudioTrackMute('a1');
      expect(
        container.read(videoEditorProvider).audioTracks.first.muted,
        false,
      );
    });

    test('updateAudioTrackTiming changes start and end time', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addAudioTrack(
        AudioTrack(
          id: 'a1',
          path: '/audio.mp3',
          endTime: Duration(seconds: 30),
        ),
      );
      notifier.updateAudioTrackTiming(
        'a1',
        Duration(seconds: 5),
        Duration(seconds: 25),
      );
      final track = container.read(videoEditorProvider).audioTracks.first;
      expect(track.startTime, Duration(seconds: 5));
      expect(track.endTime, Duration(seconds: 25));
    });

    test('addAudioTrack supports undo', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addAudioTrack(
        AudioTrack(
          id: 'a1',
          path: '/audio.mp3',
          endTime: Duration(seconds: 30),
        ),
      );
      expect(container.read(videoEditorProvider).audioTracks.length, 1);
      notifier.undo();
      expect(container.read(videoEditorProvider).audioTracks, isEmpty);
    });

    test('removeAudioTrack supports undo/redo', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addAudioTrack(
        AudioTrack(
          id: 'a1',
          path: '/audio.mp3',
          endTime: Duration(seconds: 30),
        ),
      );
      notifier.removeAudioTrack('a1');
      expect(container.read(videoEditorProvider).audioTracks, isEmpty);
      notifier.undo();
      expect(container.read(videoEditorProvider).audioTracks.length, 1);
      notifier.redo();
      expect(container.read(videoEditorProvider).audioTracks, isEmpty);
    });

    test('multiple audio tracks can coexist', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addAudioTrack(
        AudioTrack(
          id: 'music1',
          path: '/music.mp3',
          label: 'Sugar - Maroon 5',
          endTime: Duration(seconds: 30),
          type: AudioTrackType.music,
        ),
      );
      notifier.addAudioTrack(
        AudioTrack(
          id: 'voice1',
          path: '/voice.mp3',
          label: 'Narration',
          endTime: Duration(seconds: 20),
          type: AudioTrackType.voiceover,
        ),
      );
      notifier.addAudioTrack(
        AudioTrack(
          id: 'sfx1',
          path: '/sfx.mp3',
          label: 'Whoosh',
          startTime: Duration(seconds: 5),
          endTime: Duration(seconds: 8),
          type: AudioTrackType.sfx,
        ),
      );
      final c = container.read(videoEditorProvider);
      expect(c.audioTracks.length, 3);
      expect(c.audioTrackById('music1')?.type, AudioTrackType.music);
      expect(c.audioTrackById('voice1')?.type, AudioTrackType.voiceover);
      expect(c.audioTrackById('sfx1')?.type, AudioTrackType.sfx);
      expect(c.audioTrackById('sfx1')?.startTime, Duration(seconds: 5));
    });

    test('reset clears audio tracks', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addAudioTrack(
        AudioTrack(
          id: 'a1',
          path: '/audio.mp3',
          endTime: Duration(seconds: 30),
        ),
      );
      notifier.reset();
      expect(container.read(videoEditorProvider).audioTracks, isEmpty);
    });

    // ── textLayers helper tests ──────────────────────────────────────

    test('textLayers returns only TextLayer instances', () {
      final notifier = container.read(videoEditorProvider.notifier);
      notifier.addLayer(
        TextLayer(
          id: 't1',
          position: Offset.zero,
          rect: Rect.fromLTWH(0, 0, 100, 50),
          text: 'Hello',
        ),
      );
      notifier.addLayer(
        StickerLayer(
          id: 's1',
          position: Offset(10, 10),
          rect: Rect.fromLTWH(10, 10, 80, 80),
        ),
      );
      notifier.addLayer(
        TextLayer(
          id: 't2',
          position: Offset(20, 20),
          rect: Rect.fromLTWH(20, 20, 100, 50),
          text: 'World',
        ),
      );
      final c = container.read(videoEditorProvider);
      expect(c.layers.length, 3);
      expect(c.textLayers.length, 2);
      expect(c.textLayers.first.id, 't1');
      expect(c.textLayers.last.id, 't2');
    });
  });
}
