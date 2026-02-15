import 'dart:io';

import 'package:path/path.dart' as p;

/// Returns [path] only if it resolves to a location under [root] (no path traversal).
/// Returns null if path is empty, resolution fails, or path escapes [root].
/// Use for export/overlay inputs so untrusted paths cannot read/write outside app sandbox.
String? pathIfUnderRoot(String path, String root) {
  if (path.isEmpty || root.isEmpty) return null;
  try {
    final resolved = File(path).absolute.path;
    final rootResolved = Directory(root).absolute.path;
    final normPath = p.normalize(resolved);
    final normRoot = p.normalize(rootResolved);
    if (normPath == normRoot) return path;
    final prefix = '$normRoot${p.separator}';
    if (!normPath.startsWith(prefix)) return null;
    return path;
  } catch (_) {
    return null;
  }
}

/// Returns [path] if it is under any of [roots]; otherwise null.
String? pathIfUnderAnyRoot(String path, List<String> roots) {
  for (final root in roots) {
    final allowed = pathIfUnderRoot(path, root);
    if (allowed != null) return path;
  }
  return null;
}
