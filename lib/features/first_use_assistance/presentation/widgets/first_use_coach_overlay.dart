import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

typedef FirstUseCoachStepLabelBuilder =
    String Function(int currentStep, int totalSteps);

class FirstUseCoachStep {
  const FirstUseCoachStep({
    required this.targetKey,
    required this.title,
    required this.body,
  });

  final GlobalKey targetKey;
  final String title;
  final String body;
}

class FirstUseCoachOverlay extends StatefulWidget {
  const FirstUseCoachOverlay({
    super.key,
    required this.steps,
    required this.stepLabelBuilder,
    required this.nextLabel,
    required this.gotItLabel,
    required this.skipLabel,
    required this.onFinished,
    required this.onSkipped,
  }) : assert(steps.length > 0);

  final List<FirstUseCoachStep> steps;
  final FirstUseCoachStepLabelBuilder stepLabelBuilder;
  final String nextLabel;
  final String gotItLabel;
  final String skipLabel;
  final VoidCallback onFinished;
  final VoidCallback onSkipped;

  @override
  State<FirstUseCoachOverlay> createState() => _FirstUseCoachOverlayState();
}

class _FirstUseCoachOverlayState extends State<FirstUseCoachOverlay> {
  final GlobalKey _cardKey = GlobalKey(debugLabel: 'coach.card');
  int _index = 0;
  Rect? _cardRect;

  @override
  void didUpdateWidget(covariant FirstUseCoachOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.steps.length) {
      _index = widget.steps.length - 1;
      _cardRect = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_index];
    final targetRect = _targetRectFor(step.targetKey, context);
    final mediaQuery = MediaQuery.of(context);
    final reduceMotion = mediaQuery.disableAnimations;
    final showArrow =
        targetRect != null &&
        _cardRect != null &&
        mediaQuery.size.width >= 330 &&
        mediaQuery.size.height >= 620;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureCard(context);
    });

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: CustomPaint(
                painter: _CoachScrimPainter(targetRect: targetRect),
              ),
            ),
            if (targetRect != null)
              _CoachTargetRing(
                targetRect: targetRect,
                reduceMotion: reduceMotion,
              ),
            if (showArrow)
              IgnorePointer(
                child: CustomPaint(
                  painter: _CoachArrowPainter(
                    cardRect: _cardRect!,
                    targetRect: targetRect,
                  ),
                ),
              ),
            Positioned(
              top: mediaQuery.viewPadding.top + 8,
              right: 12,
              child: SafeArea(
                child: TextButton(
                  onPressed: widget.onSkipped,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: Text(widget.skipLabel),
                ),
              ),
            ),
            CustomSingleChildLayout(
              delegate: _CoachCardLayoutDelegate(
                targetRect:
                    targetRect ??
                    Rect.fromCenter(
                      center: Offset(
                        mediaQuery.size.width / 2,
                        mediaQuery.size.height / 2,
                      ),
                      width: 1,
                      height: 1,
                    ),
                safeInsets: mediaQuery.viewPadding,
              ),
              child: KeyedSubtree(
                key: _cardKey,
                child: _CoachCard(
                  title: step.title,
                  body: step.body,
                  stepLabel: widget.stepLabelBuilder(
                    _index + 1,
                    widget.steps.length,
                  ),
                  currentIndex: _index,
                  totalCount: widget.steps.length,
                  actionLabel: _index == widget.steps.length - 1
                      ? widget.gotItLabel
                      : widget.nextLabel,
                  onAction: _advance,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _advance() {
    if (_index >= widget.steps.length - 1) {
      widget.onFinished();
      return;
    }

    setState(() {
      _index += 1;
      _cardRect = null;
    });
  }

  void _measureCard(BuildContext context) {
    if (!mounted) return;
    final rootBox = context.findRenderObject();
    final cardBox = _cardKey.currentContext?.findRenderObject();
    if (rootBox is! RenderBox ||
        cardBox is! RenderBox ||
        !rootBox.attached ||
        !cardBox.attached ||
        !cardBox.hasSize) {
      return;
    }

    final nextRect =
        cardBox.localToGlobal(Offset.zero, ancestor: rootBox) & cardBox.size;
    if (_cardRect == nextRect) return;
    setState(() {
      _cardRect = nextRect;
    });
  }

  Rect? _targetRectFor(GlobalKey key, BuildContext context) {
    final targetBox = key.currentContext?.findRenderObject();
    final rootBox = context.findRenderObject();
    if (targetBox is! RenderBox ||
        !targetBox.attached ||
        !targetBox.hasSize ||
        targetBox.size.width <= 0 ||
        targetBox.size.height <= 0) {
      return null;
    }

    if (rootBox is RenderBox && rootBox.attached) {
      return targetBox.localToGlobal(Offset.zero, ancestor: rootBox) &
          targetBox.size;
    }

    return targetBox.localToGlobal(Offset.zero) & targetBox.size;
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    required this.title,
    required this.body,
    required this.stepLabel,
    required this.currentIndex,
    required this.totalCount,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String body;
  final String stepLabel;
  final int currentIndex;
  final int totalCount;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stepLabel,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF151A22),
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.18,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF3B4048),
                    fontSize: 17,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _CoachDots(
                      currentIndex: currentIndex,
                      totalCount: totalCount,
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: onAction,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(96, 46),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        actionLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CoachDots extends StatelessWidget {
  const _CoachDots({required this.currentIndex, required this.totalCount});

  final int currentIndex;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalCount, (index) {
        final isActive = index == currentIndex;
        return Container(
          width: 9,
          height: 9,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : const Color(0xFFE1E3E6),
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }
}

class _CoachTargetRing extends StatelessWidget {
  const _CoachTargetRing({
    required this.targetRect,
    required this.reduceMotion,
  });

  final Rect targetRect;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final ringRect = targetRect.inflate(10);
    final borderRadius = BorderRadius.circular(
      math.min(28, math.max(14, ringRect.shortestSide / 2)),
    );
    final ringChild = IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: AppColors.primary, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.44),
              blurRadius: 18,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );

    if (reduceMotion) {
      return Positioned.fromRect(rect: ringRect, child: ringChild);
    }

    return Positioned.fromRect(
      rect: ringRect,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.96, end: 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: ringChild,
      ),
    );
  }
}

class _CoachCardLayoutDelegate extends SingleChildLayoutDelegate {
  const _CoachCardLayoutDelegate({
    required this.targetRect,
    required this.safeInsets,
  });

  final Rect targetRect;
  final EdgeInsets safeInsets;

  static const double _margin = 16;
  static const double _gap = 22;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final usableWidth = math.max(120.0, constraints.maxWidth - (_margin * 2));
    final maxWidth = math.min(360.0, usableWidth);
    final maxHeight =
        constraints.maxHeight -
        safeInsets.top -
        safeInsets.bottom -
        (_margin * 2);
    return BoxConstraints(
      minWidth: math.min(280, maxWidth),
      maxWidth: math.max(220, maxWidth),
      maxHeight: math.max(180, maxHeight),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final safeRect = Rect.fromLTRB(
      _margin + safeInsets.left,
      _margin + safeInsets.top,
      size.width - _margin - safeInsets.right,
      size.height - _margin - safeInsets.bottom,
    );

    final targetCenter = targetRect.center;
    final spaceLeft = targetRect.left - safeRect.left;
    final spaceRight = safeRect.right - targetRect.right;
    final spaceAbove = targetRect.top - safeRect.top;
    final spaceBelow = safeRect.bottom - targetRect.bottom;

    late double left;
    late double top;

    if (targetCenter.dx > size.width * 0.68 &&
        spaceLeft >= childSize.width + _gap) {
      left = targetRect.left - childSize.width - _gap;
      top = targetCenter.dy - childSize.height / 2;
    } else if (targetCenter.dx < size.width * 0.32 &&
        spaceRight >= childSize.width + _gap) {
      left = targetRect.right + _gap;
      top = targetCenter.dy - childSize.height / 2;
    } else if (spaceBelow >= childSize.height + _gap) {
      left = targetCenter.dx - childSize.width / 2;
      top = targetRect.bottom + _gap;
    } else if (spaceAbove >= childSize.height + _gap) {
      left = targetCenter.dx - childSize.width / 2;
      top = targetRect.top - childSize.height - _gap;
    } else {
      left = targetCenter.dx - childSize.width / 2;
      top = safeRect.top + (safeRect.height - childSize.height) / 2;
    }

    return Offset(
      left.clamp(safeRect.left, safeRect.right - childSize.width),
      top.clamp(safeRect.top, safeRect.bottom - childSize.height),
    );
  }

  @override
  bool shouldRelayout(covariant _CoachCardLayoutDelegate oldDelegate) {
    return targetRect != oldDelegate.targetRect ||
        safeInsets != oldDelegate.safeInsets;
  }
}

class _CoachScrimPainter extends CustomPainter {
  const _CoachScrimPainter({required this.targetRect});

  final Rect? targetRect;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.black.withValues(alpha: 0.72),
    );

    final target = targetRect;
    if (target != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(target.inflate(12), const Radius.circular(22)),
        Paint()..blendMode = BlendMode.clear,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CoachScrimPainter oldDelegate) {
    return targetRect != oldDelegate.targetRect;
  }
}

class _CoachArrowPainter extends CustomPainter {
  const _CoachArrowPainter({required this.cardRect, required this.targetRect});

  final Rect cardRect;
  final Rect targetRect;

  @override
  void paint(Canvas canvas, Size size) {
    final targetCenter = targetRect.center;
    final start = _nearestCardEdgePoint(cardRect, targetCenter);
    final end = _nearestTargetEdgePoint(targetRect.inflate(12), start);
    final controlOffset = Offset((end.dx - start.dx) * 0.45, 0);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        start.dx + controlOffset.dx,
        start.dy,
        end.dx - controlOffset.dx,
        end.dy,
        end.dx,
        end.dy,
      );
    final paint = Paint()
      ..color = AppColors.primaryLight
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    _drawDashedPath(canvas, path, paint);
    _drawArrowHead(canvas, start, end, paint.color);
  }

  Offset _nearestCardEdgePoint(Rect rect, Offset targetCenter) {
    if (targetCenter.dx > rect.right) {
      return Offset(rect.right, targetCenter.dy.clamp(rect.top, rect.bottom));
    }
    if (targetCenter.dx < rect.left) {
      return Offset(rect.left, targetCenter.dy.clamp(rect.top, rect.bottom));
    }
    if (targetCenter.dy < rect.top) {
      return Offset(targetCenter.dx.clamp(rect.left, rect.right), rect.top);
    }
    return Offset(targetCenter.dx.clamp(rect.left, rect.right), rect.bottom);
  }

  Offset _nearestTargetEdgePoint(Rect rect, Offset start) {
    final center = rect.center;
    final dx = start.dx - center.dx;
    final dy = start.dy - center.dy;
    if (dx.abs() > dy.abs()) {
      return Offset(dx > 0 ? rect.right : rect.left, center.dy);
    }
    return Offset(center.dx, dy > 0 ? rect.bottom : rect.top);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashLength = 8.0;
    const gapLength = 7.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gapLength;
      }
    }
  }

  void _drawArrowHead(Canvas canvas, Offset start, Offset end, Color color) {
    final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
    const arrowLength = 13.0;
    const arrowAngle = math.pi / 7;
    final path = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(
        end.dx - arrowLength * math.cos(angle - arrowAngle),
        end.dy - arrowLength * math.sin(angle - arrowAngle),
      )
      ..lineTo(
        end.dx - arrowLength * math.cos(angle + arrowAngle),
        end.dy - arrowLength * math.sin(angle + arrowAngle),
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CoachArrowPainter oldDelegate) {
    return cardRect != oldDelegate.cardRect ||
        targetRect != oldDelegate.targetRect;
  }
}
