/// A single clip segment in the editor timeline.
///
/// [trimStart]/[trimEnd] are local to [videoPath] and represent the kept range.
class VideoSegment {
  final String id;
  final String? assetId;
  final String videoPath;
  final Duration trimStart;
  final Duration trimEnd;
  final Duration originalDuration;

  const VideoSegment({
    required this.id,
    this.assetId,
    required this.videoPath,
    this.trimStart = Duration.zero,
    this.trimEnd = Duration.zero,
    this.originalDuration = Duration.zero,
  });

  Duration get duration =>
      trimEnd > trimStart ? trimEnd - trimStart : Duration.zero;

  VideoSegment copyWith({
    String? id,
    String? assetId,
    String? videoPath,
    Duration? trimStart,
    Duration? trimEnd,
    Duration? originalDuration,
  }) {
    return VideoSegment(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      videoPath: videoPath ?? this.videoPath,
      trimStart: trimStart ?? this.trimStart,
      trimEnd: trimEnd ?? this.trimEnd,
      originalDuration: originalDuration ?? this.originalDuration,
    );
  }
}

