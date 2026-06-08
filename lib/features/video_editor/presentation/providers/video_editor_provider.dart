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
  VideoEditorComposition? _previewBaseState;

  bool _sameList<T>(
    List<T> a,
    List<T> b,
    bool Function(T left, T right) sameItem,
  ) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!sameItem(a[i], b[i])) return false;
    }
    return true;
  }

  bool _sameBytes(List<int>? a, List<int>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool _sameSegment(VideoSegment a, VideoSegment b) {
    return identical(a, b) ||
        (a.id == b.id &&
            a.assetId == b.assetId &&
            a.videoPath == b.videoPath &&
            a.trimStart == b.trimStart &&
            a.trimEnd == b.trimEnd &&
            a.originalDuration == b.originalDuration);
  }

  bool _sameLayer(OverlayLayer a, OverlayLayer b) {
    if (identical(a, b)) return true;
    if (a.runtimeType != b.runtimeType ||
        a.id != b.id ||
        a.position != b.position ||
        a.rect != b.rect ||
        a.startTime != b.startTime ||
        a.endTime != b.endTime) {
      return false;
    }
    if (a is TextLayer && b is TextLayer) {
      return a.text == b.text &&
          a.fontSize == b.fontSize &&
          a.color == b.color &&
          a.fontFamily == b.fontFamily &&
          a.backgroundColor == b.backgroundColor &&
          a.rotationRadians == b.rotationRadians &&
          a.textDecoration == b.textDecoration &&
          a.fontWeight == b.fontWeight &&
          a.italic == b.italic &&
          a.stylePresetId == b.stylePresetId;
    }
    if (a is StickerLayer && b is StickerLayer) {
      return a.imagePath == b.imagePath &&
          _sameBytes(a.imageBytes, b.imageBytes);
    }
    if (a is DrawingLayer && b is DrawingLayer) {
      return a.imagePath == b.imagePath &&
          _sameBytes(a.imageBytes, b.imageBytes);
    }
    return false;
  }

  bool _sameAudioTrack(AudioTrack a, AudioTrack b) {
    return identical(a, b) ||
        (a.id == b.id &&
            a.path == b.path &&
            a.label == b.label &&
            a.startTime == b.startTime &&
            a.endTime == b.endTime &&
            a.muted == b.muted &&
            a.type == b.type);
  }

  bool _sameComposition(VideoEditorComposition a, VideoEditorComposition b) {
    return identical(a, b) ||
        (_sameList(a.segments, b.segments, _sameSegment) &&
            _sameList(a.layers, b.layers, _sameLayer) &&
            _sameList(a.audioTracks, b.audioTracks, _sameAudioTrack) &&
            a.musicPath == b.musicPath &&
            a.voiceoverPath == b.voiceoverPath &&
            a.brightness == b.brightness &&
            a.contrast == b.contrast &&
            a.filterId == b.filterId &&
            a.muteOriginal == b.muteOriginal &&
            a.muteMusic == b.muteMusic &&
            a.muteVoiceover == b.muteVoiceover);
  }

  void _pushUndo() {
    _redoStack.clear();
    _undoStack.add(state);
    if (_undoStack.length > _kUndoStackDepth) {
      _undoStack.removeAt(0);
    }
  }

  void _setState(VideoEditorComposition next, {required bool undoable}) {
    if (_sameComposition(state, next)) return;
    if (undoable) _previewBaseState = null;
    if (undoable) {
      _pushUndo();
    }
    state = next;
  }

  void _beginPreviewMutation() {
    _previewBaseState ??= state;
  }

  void cancelPreviewMutation() {
    final base = _previewBaseState;
    if (base == null) return;
    _previewBaseState = null;
    state = base;
  }

  void _commitPreviewMutation(VideoEditorComposition next) {
    final base = _previewBaseState;
    if (base == null) {
      _setState(next, undoable: true);
      return;
    }
    _previewBaseState = null;
    if (_sameComposition(base, next)) {
      state = next;
      return;
    }
    _redoStack.clear();
    _undoStack.add(base);
    if (_undoStack.length > _kUndoStackDepth) {
      _undoStack.removeAt(0);
    }
    state = next;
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
    _setState(state.copyWith(segments: List.of(segments)), undoable: true);
  }

  void setInitialSegments(List<VideoSegment> segments) {
    restoreState(VideoEditorComposition(segments: List.of(segments)));
  }

  void addSegment(VideoSegment segment, {int? index}) {
    final normalized = segment.copyWith(
      id: segment.id.isEmpty ? _newSegmentId() : segment.id,
      trimStart: _clampRangeStart(segment.trimStart, segment.trimEnd),
      trimEnd: _clampRangeEnd(segment.trimStart, segment.trimEnd),
    );
    final next = List<VideoSegment>.from(state.segments);
    final at = (index ?? next.length).clamp(0, next.length);
    next.insert(at, normalized);
    _setState(state.copyWith(segments: next), undoable: true);
  }

  void removeSegment(String segmentId) {
    final next = state.segments.where((s) => s.id != segmentId).toList();
    _setState(state.copyWith(segments: next), undoable: true);
  }

  void reorderSegments(List<String> orderedIds) {
    if (state.segments.isEmpty) return;
    final byId = {for (final s in state.segments) s.id: s};
    final ordered = <VideoSegment>[];
    for (final id in orderedIds) {
      final seg = byId.remove(id);
      if (seg != null) ordered.add(seg);
    }
    ordered.addAll(byId.values);
    _setState(state.copyWith(segments: ordered), undoable: true);
  }

  void setSegmentTrim(String segmentId, Duration start, Duration end) {
    final safeStart = _clampRangeStart(start, end);
    final safeEnd = _clampRangeEnd(start, end);
    final next = state.segments
        .map(
          (s) => s.id == segmentId
              ? s.copyWith(trimStart: safeStart, trimEnd: safeEnd)
              : s,
        )
        .toList();
    _setState(state.copyWith(segments: next), undoable: true);
  }

  void replaceSegment(
    String segmentId,
    String newVideoPath,
    Duration duration,
  ) {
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
    _setState(state.copyWith(segments: next), undoable: true);
  }

  void splitSegment(String segmentId, Duration localSplitTime) {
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
        s.copyWith(id: _newSegmentId(), trimStart: s.trimStart, trimEnd: split),
      );
      next.add(
        s.copyWith(id: _newSegmentId(), trimStart: split, trimEnd: s.trimEnd),
      );
    }
    _setState(state.copyWith(segments: next), undoable: true);
  }

  void clearSegments() {
    _setState(state.copyWith(clearSegments: true), undoable: true);
  }

  // ── Overlay layers ──────────────────────────────────────────────────

  /// Returns true if the layer was added, false if at [maxOverlayLayers] limit.
  bool addLayer(OverlayLayer layer) {
    if (state.layers.length >= maxOverlayLayers) return false;
    _setState(state.copyWith(layers: [...state.layers, layer]), undoable: true);
    return true;
  }

  void removeLayer(String layerId) {
    _setState(
      state.copyWith(
        layers: state.layers.where((l) => l.id != layerId).toList(),
      ),
      undoable: true,
    );
  }

  void updateLayer(String layerId, OverlayLayer updated) {
    commitLayerUpdate(layerId, updated);
  }

  void previewLayerUpdate(String layerId, OverlayLayer updated) {
    _setState(
      state.copyWith(
        layers: state.layers.map((l) => l.id == layerId ? updated : l).toList(),
      ),
      undoable: false,
    );
  }

  void commitLayerUpdate(String layerId, OverlayLayer updated) {
    _setState(
      state.copyWith(
        layers: state.layers.map((l) => l.id == layerId ? updated : l).toList(),
      ),
      undoable: true,
    );
  }

  // ── Audio tracks ────────────────────────────────────────────────────

  /// Returns true if the track was added, false if at [maxAudioTracks] limit.
  bool addAudioTrack(AudioTrack track) {
    if (state.audioTracks.length >= maxAudioTracks) return false;
    _setState(
      state.copyWith(audioTracks: [...state.audioTracks, track]),
      undoable: true,
    );
    return true;
  }

  void removeAudioTrack(String trackId) {
    _setState(
      state.copyWith(
        audioTracks: state.audioTracks.where((t) => t.id != trackId).toList(),
      ),
      undoable: true,
    );
  }

  void toggleAudioTrackMute(String trackId) {
    _setState(
      state.copyWith(
        audioTracks: state.audioTracks
            .map((t) => t.id == trackId ? t.copyWith(muted: !t.muted) : t)
            .toList(),
      ),
      undoable: true,
    );
  }

  void updateAudioTrackTiming(String trackId, Duration start, Duration end) {
    _setState(
      state.copyWith(
        audioTracks: state.audioTracks
            .map(
              (t) => t.id == trackId
                  ? t.copyWith(startTime: start, endTime: end)
                  : t,
            )
            .toList(),
      ),
      undoable: true,
    );
  }

  // ── Legacy audio (backward compat) ─────────────────────────────────

  void setMusicPath(String? path) {
    _setState(
      state.copyWith(musicPath: path, clearMusicPath: path == null),
      undoable: true,
    );
  }

  void setVoiceoverPath(String? path) {
    _setState(
      state.copyWith(voiceoverPath: path, clearVoiceoverPath: path == null),
      undoable: true,
    );
  }

  // ── Adjustments ────────────────────────────────────────────────────

  void setAdj({double? brightness, double? contrast}) {
    commitAdj(brightness: brightness, contrast: contrast);
  }

  void previewAdj({double? brightness, double? contrast}) {
    _beginPreviewMutation();
    _setState(
      state.copyWith(
        brightness: brightness ?? state.brightness,
        contrast: contrast ?? state.contrast,
      ),
      undoable: false,
    );
  }

  void commitAdj({double? brightness, double? contrast}) {
    _commitPreviewMutation(
      state.copyWith(
        brightness: brightness ?? state.brightness,
        contrast: contrast ?? state.contrast,
      ),
    );
  }

  void setFilterId(String? filterId) {
    commitFilterId(filterId);
  }

  void previewFilterId(String? filterId) {
    _beginPreviewMutation();
    _setState(
      state.copyWith(filterId: filterId, clearFilterId: filterId == null),
      undoable: false,
    );
  }

  void commitFilterId(String? filterId) {
    _commitPreviewMutation(
      state.copyWith(filterId: filterId, clearFilterId: filterId == null),
    );
  }

  void setMuteOriginal(bool mute) {
    _setState(state.copyWith(muteOriginal: mute), undoable: true);
  }

  void setMuteMusic(bool mute) {
    _setState(state.copyWith(muteMusic: mute), undoable: true);
  }

  void setMuteVoiceover(bool mute) {
    _setState(state.copyWith(muteVoiceover: mute), undoable: true);
  }

  // ── Undo / Redo ────────────────────────────────────────────────────

  void undo() {
    if (_undoStack.isEmpty) return;
    _previewBaseState = null;
    _redoStack.add(state);
    state = _undoStack.removeLast();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _previewBaseState = null;
    _undoStack.add(state);
    state = _redoStack.removeLast();
  }

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void reset() {
    _previewBaseState = null;
    _undoStack.clear();
    _redoStack.clear();
    state = const VideoEditorComposition();
  }

  /// Restores editor state from a persisted draft (e.g. after app restart or re-open).
  /// Clears undo/redo so this is treated as a fresh load. For save: read [state] from the provider and persist elsewhere.
  void restoreState(VideoEditorComposition composition) {
    _previewBaseState = null;
    _undoStack.clear();
    _redoStack.clear();
    state = composition;
  }
}

final videoEditorProvider =
    NotifierProvider<VideoEditorNotifier, VideoEditorComposition>(
      VideoEditorNotifier.new,
    );
