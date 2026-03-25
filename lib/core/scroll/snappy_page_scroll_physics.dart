import 'package:flutter/widgets.dart';

const double kSnappyPageVelocityThresholdFactor = 0.35;

double computeSnappyTargetPage({
  required double page,
  required double velocity,
  required double baseVelocityThreshold,
}) {
  final effectiveVelocityThreshold =
      baseVelocityThreshold * kSnappyPageVelocityThresholdFactor;
  if (velocity < -effectiveVelocityThreshold) {
    return page.floorToDouble();
  }
  if (velocity > effectiveVelocityThreshold) {
    return page.ceilToDouble();
  }
  return page.roundToDouble();
}

/// Page scroll physics tuned for short-video feeds:
/// a light fling should commit to the next page, and the snap animation should
/// settle quickly once the user lifts their finger.
class SnappyPageScrollPhysics extends PageScrollPhysics {
  const SnappyPageScrollPhysics({super.parent});

  @override
  SnappyPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SnappyPageScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  double get minFlingDistance => 8.0;

  @override
  double get minFlingVelocity => 35.0;

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 0.45,
    stiffness: 360,
    ratio: 0.95,
  );

  double _getPage(ScrollMetrics position) {
    return position.pixels / position.viewportDimension;
  }

  double _getPixels(ScrollMetrics position, double page) {
    return page * position.viewportDimension;
  }

  double _getTargetPixels(
    ScrollMetrics position,
    Tolerance tolerance,
    double velocity,
  ) {
    final page = _getPage(position);
    final targetPage = computeSnappyTargetPage(
      page: page,
      velocity: velocity,
      baseVelocityThreshold: tolerance.velocity,
    );
    return _getPixels(position, targetPage);
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }

    final tolerance = toleranceFor(position);
    final target = _getTargetPixels(position, tolerance, velocity);
    if (target != position.pixels) {
      return ScrollSpringSimulation(
        spring,
        position.pixels,
        target,
        velocity,
        tolerance: tolerance,
      );
    }
    return null;
  }
}
