import 'package:flutter/widgets.dart';

/// Page scroll physics that snap to the next page quickly (stiff spring)
/// instead of the default ease-in deceleration.
class SnappyPageScrollPhysics extends PageScrollPhysics {
  const SnappyPageScrollPhysics({super.parent});

  @override
  SnappyPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SnappyPageScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring =>
      SpringDescription.withDampingRatio(mass: 0.5, stiffness: 280, ratio: 1.0);
}
