import 'audio_track.dart';
import 'overlay_layer.dart';
import 'video_segment.dart';

/// Composition state for the video editor: video, trim, overlay layers, audio tracks.
class VideoEditorComposition {
  final List<VideoSegment> segments;
  final List<OverlayLayer> layers;
  final List<AudioTrack> audioTracks;
  final String? musicPath;
  final String? voiceoverPath;
  final double brightness;
  final double contrast;

  /// Optional filter identifier (e.g. 'none', 'vintage', 'bw'). Applied in preview and export.
  final String? filterId;
  final bool muteOriginal;
  final bool muteMusic;
  final bool muteVoiceover;

  const VideoEditorComposition({
    this.segments = const [],
    this.layers = const [],
    this.audioTracks = const [],
    this.musicPath,
    this.voiceoverPath,
    this.brightness = 0.0,
    this.contrast = 0.0,
    this.filterId,
    this.muteOriginal = false,
    this.muteMusic = false,
    this.muteVoiceover = false,
  });

  bool get hasSegments => segments.isNotEmpty;

  VideoSegment? get primarySegment => hasSegments ? segments.first : null;

  Duration get totalDuration => segments.fold(
        Duration.zero,
        (sum, seg) => sum + seg.duration,
      );

  /// Kept as an alias while callers transition to [totalDuration].
  Duration get trimDuration => totalDuration;

  /// Returns only [TextLayer] layers for timeline display.
  List<TextLayer> get textLayers =>
      layers.whereType<TextLayer>().toList();

  /// Returns the segment that contains [absoluteTime] on the composition timeline.
  VideoSegment? segmentAtAbsoluteTime(Duration absoluteTime) {
    if (!hasSegments) return null;
    if (absoluteTime <= Duration.zero) return segments.first;
    var cursor = Duration.zero;
    for (final seg in segments) {
      final next = cursor + seg.duration;
      if (absoluteTime < next) return seg;
      cursor = next;
    }
    return segments.last;
  }

  /// Maps composition absolute time to local segment time.
  ({VideoSegment segment, Duration localTime})? mapAbsoluteToSegmentTime(
    Duration absoluteTime,
  ) {
    if (!hasSegments) return null;
    if (absoluteTime <= Duration.zero) {
      return (segment: segments.first, localTime: segments.first.trimStart);
    }
    var cursor = Duration.zero;
    for (final seg in segments) {
      final segDuration = seg.duration;
      final next = cursor + segDuration;
      if (absoluteTime < next) {
        return (
          segment: seg,
          localTime: seg.trimStart + (absoluteTime - cursor),
        );
      }
      cursor = next;
    }
    final last = segments.last;
    return (segment: last, localTime: last.trimEnd);
  }

  /// Find an audio track by its id.
  AudioTrack? audioTrackById(String id) {
    for (final t in audioTracks) {
      if (t.id == id) return t;
    }
    return null;
  }

  VideoEditorComposition copyWith({
    List<VideoSegment>? segments,
    bool clearSegments = false,
    List<OverlayLayer>? layers,
    List<AudioTrack>? audioTracks,
    String? musicPath,
    bool clearMusicPath = false,
    String? voiceoverPath,
    bool clearVoiceoverPath = false,
    double? brightness,
    double? contrast,
    String? filterId,
    bool clearFilterId = false,
    bool? muteOriginal,
    bool? muteMusic,
    bool? muteVoiceover,
  }) {
    return VideoEditorComposition(
      segments: clearSegments ? const [] : (segments ?? this.segments),
      layers: layers ?? this.layers,
      audioTracks: audioTracks ?? this.audioTracks,
      musicPath: clearMusicPath ? null : (musicPath ?? this.musicPath),
      voiceoverPath: clearVoiceoverPath
          ? null
          : (voiceoverPath ?? this.voiceoverPath),
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      filterId: clearFilterId ? null : (filterId ?? this.filterId),
      muteOriginal: muteOriginal ?? this.muteOriginal,
      muteMusic: muteMusic ?? this.muteMusic,
      muteVoiceover: muteVoiceover ?? this.muteVoiceover,
    );
  }
}
