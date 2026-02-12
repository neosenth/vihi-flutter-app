import 'dart:async';

class MediaExportTracker {
  static final Map<String, Future<void>> _pendingExports = {};

  static void register(String path, Future<void> future) {
    _pendingExports[path] = future;
    // Remove from map when done to free memory, though typically handled
    future.whenComplete(() {
      _pendingExports.remove(path);
    });
  }

  static Future<void> waitFor(String path) async {
    if (_pendingExports.containsKey(path)) {
      await _pendingExports[path];
    }
  }
}
