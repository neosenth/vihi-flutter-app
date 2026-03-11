import 'dart:async';
import 'package:flutter/foundation.dart';

class MediaExportTracker {
  static final Map<String, Future<void>> _pendingExports = {};
  static final Set<String> _processedPaths = {};

  static void register(String path, Future<void> future) {
    debugPrint('[MediaExportTracker] Registering path: $path');
    _pendingExports[path] = future;
    _processedPaths.add(path);
    future.whenComplete(() {
      debugPrint('[MediaExportTracker] Completed path: $path');
      _pendingExports.remove(path);
    });
  }

  static Future<void> waitFor(String path) async {
    if (_pendingExports.containsKey(path)) {
      debugPrint('[MediaExportTracker] Waiting for path: $path');
      await _pendingExports[path];
      debugPrint('[MediaExportTracker] Finished waiting for path: $path');
    } else {
      debugPrint('[MediaExportTracker] No pending export for path: $path');
    }
  }

  /// Returns true if the file at [path] was previously registered for export
  /// processing (e.g., through the video editor). Used to skip redundant
  /// re-compression on already-processed media.
  static bool wasProcessed(String path) => _processedPaths.contains(path);
}
