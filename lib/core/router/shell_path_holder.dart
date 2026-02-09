/// Holds the current shell route path, updated by [StatefulShellRoute] builder
/// so the back button dispatcher can reliably know which tab root is visible.
class ShellPathHolder {
  ShellPathHolder._();

  static String? currentPath;
}
