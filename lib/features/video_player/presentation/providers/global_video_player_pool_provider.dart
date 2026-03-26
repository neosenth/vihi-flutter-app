import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_recovery_notifier.dart';
import '../controllers/video_player_pool.dart';

/// Single [VideoPlayerPool] shared by feed, profile, and (future) chat.
/// Bounded memory: one pool of ~11 players regardless of how many profiles
/// or screens the user opens. The currently visible screen drives [assign].
final globalVideoPlayerPoolProvider = Provider<VideoPlayerPool>((ref) {
  final networkRecovery = ref.watch(networkRecoveryServiceProvider);
  final pool = VideoPlayerPool(
    onConnectivityRestored: networkRecovery.onConnectivityRestored,
  );
  ref.onDispose(pool.dispose);
  return pool;
});
