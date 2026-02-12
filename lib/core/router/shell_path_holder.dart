import 'package:flutter/foundation.dart';

/// Holds the current shell route path and branch index, updated by the shell
/// builder and [onTabTap] so feed can pause when tab or overlay changes.
class ShellPathHolder {
  ShellPathHolder._();

  static String? currentPath;

  /// Current shell tab index (0=feed, 1=search, 2=alerts, 3=profile).
  /// Updated in shell builder and in onTabTap so it changes immediately when user taps a tab.
  static final ValueNotifier<int> currentBranchIndex = ValueNotifier(0);
}
