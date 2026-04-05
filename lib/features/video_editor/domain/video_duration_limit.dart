import 'video_editor_composition.dart';

class VideoDurationLimit {
  const VideoDurationLimit({
    required this.currentDuration,
    required this.maxDuration,
  });

  factory VideoDurationLimit.fromComposition(
    VideoEditorComposition composition, {
    required Duration maxDuration,
  }) {
    return VideoDurationLimit(
      currentDuration: composition.totalDuration,
      maxDuration: maxDuration,
    );
  }

  factory VideoDurationLimit.fromDuration(
    Duration currentDuration, {
    required Duration maxDuration,
  }) {
    return VideoDurationLimit(
      currentDuration: currentDuration,
      maxDuration: maxDuration,
    );
  }

  final Duration currentDuration;
  final Duration maxDuration;

  bool get isWithinLimit => currentDuration <= maxDuration;
  bool get isOverLimit => currentDuration > maxDuration;

  Duration get remainingDuration =>
      isWithinLimit ? maxDuration - currentDuration : Duration.zero;

  Duration get overflowDuration =>
      isOverLimit ? currentDuration - maxDuration : Duration.zero;
}
