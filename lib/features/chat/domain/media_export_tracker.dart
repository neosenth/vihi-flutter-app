import 'dart:async';
import 'package:flutter/foundation.dart';

class MediaExportTracker {
  static final Map<String, Future<void>> _pendingExports = {};

  static void register(String path, Future<void> future) {
    debugPrint('[MediaExportTracker] Registering path: $path');
    _pendingExports[path] = future;
    // Remove from map when done to free memory, though typically handled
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
}
