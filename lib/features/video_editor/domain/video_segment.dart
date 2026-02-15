/// A single clip segment in the editor timeline.
///
/// [trimStart]/[trimEnd] are local to [videoPath] and represent the kept range.
class VideoSegment {
  final String id;
  final String videoPath;
  final Duration trimStart;
  final Duration trimEnd;

  const VideoSegment({
    required this.id,
    required this.videoPath,
    this.trimStart = Duration.zero,
    this.trimEnd = Duration.zero,
  });

  Duration get duration =>
      trimEnd > trimStart ? trimEnd - trimStart : Duration.zero;

  VideoSegment copyWith({
    String? id,
    String? videoPath,
    Duration? trimStart,
    Duration? trimEnd,
  }) {
    return VideoSegment(
      id: id ?? this.id,
      videoPath: videoPath ?? this.videoPath,
      trimStart: trimStart ?? this.trimStart,
      trimEnd: trimEnd ?? this.trimEnd,
    );
  }
}

