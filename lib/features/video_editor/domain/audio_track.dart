/// Type of audio track in the composition.
enum AudioTrackType {
  /// Background music track.
  music,

  /// Voiceover / narration track.
  voiceover,

  /// Sound effect track.
  sfx,
}

/// Represents a single audio track on the composition timeline.
///
/// Each audio track has a time range ([startTime]..[endTime]) that determines
/// when the audio is audible on the timeline, an optional display [label],
/// and a [muted] flag.
class AudioTrack {
  final String id;
  final String path;
  final String label;
  final Duration startTime;
  final Duration endTime;
  final bool muted;
  final AudioTrackType type;

  const AudioTrack({
    required this.id,
    required this.path,
    this.label = '',
    this.startTime = Duration.zero,
    required this.endTime,
    this.muted = false,
    this.type = AudioTrackType.music,
  });

  /// Duration of this audio track on the timeline.
  Duration get duration => endTime - startTime;

  AudioTrack copyWith({
    String? path,
    String? label,
    Duration? startTime,
    Duration? endTime,
    bool? muted,
    AudioTrackType? type,
  }) {
    return AudioTrack(
      id: id,
      path: path ?? this.path,
      label: label ?? this.label,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      muted: muted ?? this.muted,
      type: type ?? this.type,
    );
  }
}
