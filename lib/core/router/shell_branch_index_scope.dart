import 'package:flutter/material.dart';

/// Exposes the current [StatefulShellRoute.indexedStack] branch index to
/// descendants so they can react to tab visibility (e.g. pause video when feed tab is not visible).
class ShellBranchIndexScope extends InheritedWidget {
  const ShellBranchIndexScope({
    super.key,
    required this.currentIndex,
    required super.child,
  });

  final int currentIndex;

  static ShellBranchIndexScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShellBranchIndexScope>();
  }

  @override
  bool updateShouldNotify(ShellBranchIndexScope oldWidget) {
    return currentIndex != oldWidget.currentIndex;
  }
}
