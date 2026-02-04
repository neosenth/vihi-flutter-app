import 'package:flutter/material.dart';

/// Central animation durations and curves for consistent, native-feeling transitions.
class AppAnimations {
  AppAnimations._();

  // Durations
  static const Duration pageTransition = Duration(milliseconds: 300);
  static const Duration dialogTransition = Duration(milliseconds: 250);
  static const Duration sheetTransition = Duration(milliseconds: 350);
  static const Duration microInteraction = Duration(milliseconds: 150);
  static const Duration barrierFade = Duration(milliseconds: 150);

  // Curves
  static const Curve pageCurve = Curves.easeOutCubic;
  static const Curve pageReverseCurve = Curves.easeInCubic;
  static const Curve dialogCurve = Curves.easeOutCubic;
  static const Curve sheetCurve = Curves.easeOutCubic;
}
