import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/audio_track.dart';
import '../../domain/overlay_layer.dart';
import '../../domain/video_editor_composition.dart';
import '../../domain/video_segment.dart';

/// Max undo/redo stack depth (bounds memory for composition snapshots).
const int _kUndoStackDepth = 10;

/// Max overlay layers per composition (bounds memory and rasterization cost).
const int maxOverlayLayers = 30;

/// Max audio tracks per composition.
const int maxAudioTracks = 10;

class VideoEditorNotifier extends Notifier<VideoEditorComposition> {
  final List<VideoEditorComposition> _undoStack = [];
  final List<VideoEditorComposition> _redoStack = [];

  void _pushUndo() {
    _redoStack.clear();
    _undoStack.add(state);
    if (_undoStack.length > _kUndoStackDepth) {
      _undoStack.removeAt(0);
    }
  }

  @override
  VideoEditorComposition build() {
    return const VideoEditorComposition();
  }

  String _newSegmentId() => 'seg_${DateTime.now().microsecondsSinceEpoch}';

  Duration _clampRangeStart(Duration start, Duration end) =>
      start <= end ? start : end;
  Duration _clampRangeEnd(Duration start, Duration end) =>
      end >= start ? end : start;

  void setSegments(List<VideoSegment> segments) {
    _pushUndo();
    state = state.copyWith(segments: List.of(segments));
  }

  void addSegment(VideoSegment segment, {int? index}) {
    _pushUndo();
    final normalized = segment.copyWith(
      id: segment.id.isEmpty ? _newSegmentId() : segment.id,
      trimStart: _clampRangeStart(segment.trimStart, segment.trimEnd),
      trimEnd: _clampRangeEnd(segment.trimStart, segment.trimEnd),
    );
    final next = List<VideoSegment>.from(state.segments);
    final at = (index ?? next.length).clamp(0, next.length);
    next.insert(at, normalized);
    state = state.copyWith(segments: next);
  }

  void removeSegment(String segmentId) {
    _pushUndo();
    final next = state.segments.where((s) => s.id != segmentId).toList();
    state = state.copyWith(segments: next);
  }

  void reorderSegments(List<String> orderedIds) {
    _pushUndo();
    if (state.segments.isEmpty) return;
    final byId = {for (final s in state.segments) s.id: s};
    final ordered = <VideoSegment>[];
    for (final id in orderedIds) {
      final seg = byId.remove(id);
      if (seg != null) ordered.add(seg);
    }
    ordered.addAll(byId.values);
    state = state.copyWith(segments: ordered);
  }

  void setSegmentTrim(String segmentId, Duration start, Duration end) {
    _pushUndo();
    final safeStart = _clampRangeStart(start, end);
    final safeEnd = _clampRangeEnd(start, end);
    final next = state.segments
        .map(
          (s) => s.id == segmentId
              ? s.copyWith(trimStart: safeStart, trimEnd: safeEnd)
              : s,
        )
        .toList();
    state = state.copyWith(segments: next);
  }

  void replaceSegment(String segmentId, String newVideoPath, Duration duration) {
    _pushUndo();
    final next = state.segments
        .map(
          (s) => s.id == segmentId
              ? s.copyWith(
                  videoPath: newVideoPath,
                  trimStart: Duration.zero,
                  trimEnd: duration,
                  originalDuration: duration,
                )
              : s,
        )
        .toList();
    state = state.copyWith(segments: next);
  }

  void splitSegment(String segmentId, Duration localSplitTime) {
    _pushUndo();
    final next = <VideoSegment>[];
    for (final s in state.segments) {
      if (s.id != segmentId) {
        next.add(s);
        continue;
      }
      final split = localSplitTime < s.trimStart
          ? s.trimStart
          : (localSplitTime > s.trimEnd ? s.trimEnd : localSplitTime);
      // Not enough span to split; keep original.
      if (split <= s.trimStart || split >= s.trimEnd) {
        next.add(s);
        continue;
      }
      next.add(
        s.copyWith(
          id: _newSegmentId(),
          trimStart: s.trimStart,
          trimEnd: split,
        ),
      );
      next.add(
        s.copyWith(
          id: _newSegmentId(),
          trimStart: split,
          trimEnd: s.trimEnd,
        ),
      );
    }
    state = state.copyWith(segments: next);
  }

  void clearSegments() {
    _pushUndo();
    state = state.copyWith(
      clearSegments: true,
    );
  }

  // ── Overlay layers ──────────────────────────────────────────────────

  /// Returns true if the layer was added, false if at [maxOverlayLayers] limit.
  bool addLayer(OverlayLayer layer) {
    if (state.layers.length >= maxOverlayLayers) return false;
    _pushUndo();
    state = state.copyWith(layers: [...state.layers, layer]);
    return true;
  }

  void removeLayer(String layerId) {
    _pushUndo();
    state = state.copyWith(
      layers: state.layers.where((l) => l.id != layerId).toList(),
    );
  }

  void updateLayer(String layerId, OverlayLayer updated) {
    _pushUndo();
    state = state.copyWith(
      layers: state.layers.map((l) => l.id == layerId ? updated : l).toList(),
    );
  }

  // ── Audio tracks ────────────────────────────────────────────────────

  /// Returns true if the track was added, false if at [maxAudioTracks] limit.
  bool addAudioTrack(AudioTrack track) {
    if (state.audioTracks.length >= maxAudioTracks) return false;
    _pushUndo();
    state = state.copyWith(audioTracks: [...state.audioTracks, track]);
    return true;
  }

  void removeAudioTrack(String trackId) {
    _pushUndo();
    state = state.copyWith(
      audioTracks: state.audioTracks.where((t) => t.id != trackId).toList(),
    );
  }

  void toggleAudioTrackMute(String trackId) {
    _pushUndo();
    state = state.copyWith(
      audioTracks: state.audioTracks
          .map((t) => t.id == trackId ? t.copyWith(muted: !t.muted) : t)
          .toList(),
    );
  }

  void updateAudioTrackTiming(
      String trackId, Duration start, Duration end) {
    _pushUndo();
    state = state.copyWith(
      audioTracks: state.audioTracks
          .map((t) =>
              t.id == trackId ? t.copyWith(startTime: start, endTime: end) : t)
          .toList(),
    );
  }

  // ── Legacy audio (backward compat) ─────────────────────────────────

  void setMusicPath(String? path) {
    _pushUndo();
    state = state.copyWith(musicPath: path, clearMusicPath: path == null);
  }

  void setVoiceoverPath(String? path) {
    _pushUndo();
    state = state.copyWith(
      voiceoverPath: path,
      clearVoiceoverPath: path == null,
    );
  }

  // ── Adjustments ────────────────────────────────────────────────────

  void setAdj({double? brightness, double? contrast}) {
    _pushUndo();
    state = state.copyWith(
      brightness: brightness ?? state.brightness,
      contrast: contrast ?? state.contrast,
    );
  }

  void setFilterId(String? filterId) {
    _pushUndo();
    state = state.copyWith(
      filterId: filterId,
      clearFilterId: filterId == null,
    );
  }

  void setMuteOriginal(bool mute) {
    state = state.copyWith(muteOriginal: mute);
  }

  void setMuteMusic(bool mute) {
    state = state.copyWith(muteMusic: mute);
  }

  void setMuteVoiceover(bool mute) {
    state = state.copyWith(muteVoiceover: mute);
  }

  // ── Undo / Redo ────────────────────────────────────────────────────

  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(state);
    state = _undoStack.removeLast();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(state);
    state = _redoStack.removeLast();
  }

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void reset() {
    _undoStack.clear();
    _redoStack.clear();
    state = const VideoEditorComposition();
  }

  /// Restores editor state from a persisted draft (e.g. after app restart or re-open).
  /// Clears undo/redo so this is treated as a fresh load. For save: read [state] from the provider and persist elsewhere.
  void restoreState(VideoEditorComposition composition) {
    _undoStack.clear();
    _redoStack.clear();
    state = composition;
  }
}

final videoEditorProvider =
    NotifierProvider<VideoEditorNotifier, VideoEditorComposition>(
      VideoEditorNotifier.new,
    );
