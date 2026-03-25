import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'background_media_queue.dart';

abstract class ServerProcessingHoldCoordinator {
  Future<ServerProcessingHoldLease?> acquire({required String phase});
}

class ServerProcessingHoldLease {
  ServerProcessingHoldLease(this._release);

  final VoidCallback _release;
  bool _released = false;

  void release() {
    if (_released) return;
    _released = true;
    _release();
  }
}

class BackgroundMediaServerProcessingHoldCoordinator
    implements ServerProcessingHoldCoordinator {
  @override
  Future<ServerProcessingHoldLease?> acquire({required String phase}) async {
    try {
      await BackgroundMediaQueue.instance.acquireServerProcessingHold(
        phase: phase,
      );
      return ServerProcessingHoldLease(
        BackgroundMediaQueue.instance.releaseServerProcessingHold,
      );
    } catch (error, stackTrace) {
      debugPrint(
        'ServerProcessingHoldCoordinator.acquire failed: $error\n$stackTrace',
      );
      return null;
    }
  }
}

final serverProcessingHoldCoordinatorProvider =
    Provider<ServerProcessingHoldCoordinator>((ref) {
      return BackgroundMediaServerProcessingHoldCoordinator();
    });
