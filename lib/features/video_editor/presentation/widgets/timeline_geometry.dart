import 'dart:math' as math;

const double timelineTrackHeight = 44.0;
const double timelineSecondaryTrackHeight = 32.0;
const double timelineMuteIconWidth = 28.0;
const double timelineTrimHandleWidth = 14.0;
const double timelinePixelsPerSecond = 40.0;
const Duration timelineMinTrimDuration = Duration(milliseconds: 500);

enum TimelineTrimHandleSide { start, end }

double timelinePixelsForDuration(
  Duration duration, {
  double pixelsPerSecond = timelinePixelsPerSecond,
}) {
  if (duration <= Duration.zero || pixelsPerSecond <= 0) return 0;
  return duration.inMilliseconds * pixelsPerSecond / 1000.0;
}

double timelineSignedPixelsForDuration(
  Duration duration, {
  double pixelsPerSecond = timelinePixelsPerSecond,
}) {
  if (pixelsPerSecond <= 0) return 0;
  return duration.inMilliseconds * pixelsPerSecond / 1000.0;
}

Duration timelinePixelsToDuration(
  double pixels, {
  double pixelsPerSecond = timelinePixelsPerSecond,
}) {
  if (!pixels.isFinite || pixelsPerSecond <= 0) return Duration.zero;
  return Duration(milliseconds: (pixels / pixelsPerSecond * 1000).round());
}

double timelineDurationToPixels(
  Duration position,
  Duration totalDuration,
  double stripWidth,
) {
  final totalMs = totalDuration.inMilliseconds;
  if (totalMs <= 0 || stripWidth <= 0) return 0;
  final clampedMs = position.inMilliseconds.clamp(0, totalMs);
  return (clampedMs / totalMs * stripWidth).clamp(0.0, stripWidth);
}

Duration timelinePixelsToPosition(
  double pixels,
  Duration totalDuration,
  double stripWidth,
) {
  final totalMs = totalDuration.inMilliseconds;
  if (totalMs <= 0 || stripWidth <= 0 || !pixels.isFinite) {
    return Duration.zero;
  }
  final clampedPixels = pixels.clamp(0.0, stripWidth);
  final ms = (clampedPixels / stripWidth * totalMs).round().clamp(0, totalMs);
  return Duration(milliseconds: ms);
}

double timelineTrailingPadForEndControls(
  double viewportWidth,
  double endControlsWidth,
) {
  if (!viewportWidth.isFinite || viewportWidth <= 0) return 0;
  return math.max(0, viewportWidth / 2 - endControlsWidth);
}

double timelineSeekScrollExtent(double stripWidth) {
  if (!stripWidth.isFinite || stripWidth <= 0) return 0;
  return stripWidth;
}

Duration clampTimelinePosition(Duration position, Duration totalDuration) {
  if (position <= Duration.zero) return Duration.zero;
  if (totalDuration <= Duration.zero || position >= totalDuration) {
    return totalDuration <= Duration.zero ? Duration.zero : totalDuration;
  }
  return position;
}

Duration clampTimelineTrimStart({
  required Duration start,
  required Duration end,
  required Duration originalDuration,
  Duration minDuration = timelineMinTrimDuration,
}) {
  final maxEnd = originalDuration > Duration.zero ? originalDuration : end;
  final safeEnd = end > maxEnd
      ? maxEnd
      : (end < Duration.zero ? Duration.zero : end);
  final maxStart = safeEnd - minDuration;
  if (maxStart <= Duration.zero) return Duration.zero;
  if (start < Duration.zero) return Duration.zero;
  if (start > maxStart) return maxStart;
  return start;
}

Duration clampTimelineTrimEnd({
  required Duration start,
  required Duration end,
  required Duration originalDuration,
  Duration minDuration = timelineMinTrimDuration,
}) {
  final maxEnd = originalDuration > Duration.zero
      ? originalDuration
      : (end > start ? end : start + minDuration);
  final safeStart = start < Duration.zero
      ? Duration.zero
      : (start > maxEnd ? maxEnd : start);
  final minEnd = safeStart + minDuration;
  if (maxEnd <= minEnd) return maxEnd;
  if (end < minEnd) return minEnd;
  if (end > maxEnd) return maxEnd;
  return end;
}

({Duration start, Duration end}) clampTimelineTrimRange({
  required Duration start,
  required Duration end,
  required Duration originalDuration,
  Duration minDuration = timelineMinTrimDuration,
}) {
  final safeStart = clampTimelineTrimStart(
    start: start,
    end: end,
    originalDuration: originalDuration,
    minDuration: minDuration,
  );
  final safeEnd = clampTimelineTrimEnd(
    start: safeStart,
    end: end,
    originalDuration: originalDuration,
    minDuration: minDuration,
  );
  return (start: safeStart, end: safeEnd);
}

class TimelineTrimDragSession {
  const TimelineTrimDragSession({
    required this.side,
    required this.segmentId,
    required this.pointerId,
    required this.startGlobalX,
    required this.segmentTimelineStart,
    required this.baseTrimStart,
    required this.baseTrimEnd,
    required this.originalDuration,
  });

  final TimelineTrimHandleSide side;
  final String segmentId;
  final int pointerId;
  final double startGlobalX;
  final Duration segmentTimelineStart;
  final Duration baseTrimStart;
  final Duration baseTrimEnd;
  final Duration originalDuration;

  ({Duration start, Duration end, Duration seekTarget}) update(double globalX) {
    final deltaDuration = timelinePixelsToDuration(globalX - startGlobalX);
    var nextStart = baseTrimStart;
    var nextEnd = baseTrimEnd;

    if (side == TimelineTrimHandleSide.start) {
      nextStart = clampTimelineTrimStart(
        start: baseTrimStart + deltaDuration,
        end: baseTrimEnd,
        originalDuration: originalDuration,
      );
    } else {
      nextEnd = clampTimelineTrimEnd(
        start: baseTrimStart,
        end: baseTrimEnd + deltaDuration,
        originalDuration: originalDuration,
      );
    }

    final seekTarget = side == TimelineTrimHandleSide.start
        ? segmentTimelineStart
        : segmentTimelineStart + (nextEnd - nextStart);
    return (start: nextStart, end: nextEnd, seekTarget: seekTarget);
  }

  bool changed(Duration start, Duration end) {
    return start != baseTrimStart || end != baseTrimEnd;
  }
}
