import 'package:flutter/material.dart';

import 'timeline_geometry.dart';

const Color _trimHandleYellow = Color(0xFFFFC107);
const Color _trimHandleGrip = Color(0xB3000000);

class TimelineTrimHandlesOverlay extends StatelessWidget {
  const TimelineTrimHandlesOverlay({
    super.key,
    required this.totalStripWidth,
    required this.leftPx,
    required this.rightPx,
    required this.onPointerDown,
  });

  final double totalStripWidth;
  final double leftPx;
  final double rightPx;
  final void Function(TimelineTrimHandleSide side, PointerDownEvent event)
  onPointerDown;

  @override
  Widget build(BuildContext context) {
    final railLeft = leftPx + timelineTrimHandleWidth;
    final railRight = rightPx - timelineTrimHandleWidth;
    final railWidth = (railRight - railLeft).clamp(0.0, double.infinity);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (leftPx > 0)
          Positioned(
            left: 0,
            top: 0,
            child: IgnorePointer(
              child: Container(
                width: leftPx.clamp(0.0, totalStripWidth),
                height: timelineTrackHeight,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
        if (rightPx < totalStripWidth)
          Positioned(
            left: rightPx,
            top: 0,
            child: IgnorePointer(
              child: Container(
                width: (totalStripWidth - rightPx).clamp(0.0, totalStripWidth),
                height: timelineTrackHeight,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
        Positioned(
          left: railLeft,
          top: -4,
          child: IgnorePointer(
            child: Container(
              width: railWidth,
              height: 4,
              color: _trimHandleYellow,
            ),
          ),
        ),
        Positioned(
          left: railLeft,
          bottom: -4,
          child: IgnorePointer(
            child: Container(
              width: railWidth,
              height: 4,
              color: _trimHandleYellow,
            ),
          ),
        ),
        Positioned(
          left: leftPx - 16,
          top: -4,
          child: _TimelineTrimHandle(
            side: TimelineTrimHandleSide.start,
            onPointerDown: onPointerDown,
          ),
        ),
        Positioned(
          left: rightPx - timelineTrimHandleWidth - 16,
          top: -4,
          child: _TimelineTrimHandle(
            side: TimelineTrimHandleSide.end,
            onPointerDown: onPointerDown,
          ),
        ),
      ],
    );
  }
}

class _TimelineTrimHandle extends StatelessWidget {
  const _TimelineTrimHandle({required this.side, required this.onPointerDown});

  final TimelineTrimHandleSide side;
  final void Function(TimelineTrimHandleSide side, PointerDownEvent event)
  onPointerDown;

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(10);
    final handleRadius = side == TimelineTrimHandleSide.start
        ? const BorderRadius.only(topLeft: radius, bottomLeft: radius)
        : const BorderRadius.only(topRight: radius, bottomRight: radius);

    return Listener(
      key: ValueKey('timeline_trim_handle_${side.name}'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) => onPointerDown(side, event),
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: timelineTrimHandleWidth,
          height: timelineTrackHeight + 8,
          decoration: BoxDecoration(
            color: _trimHandleYellow,
            borderRadius: handleRadius,
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Container(
            width: 2,
            height: 18,
            decoration: BoxDecoration(
              color: _trimHandleGrip,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
