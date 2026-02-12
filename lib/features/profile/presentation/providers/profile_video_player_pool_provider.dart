import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';

/// Alias for [globalVideoPlayerPoolProvider]. Profile uses the same global pool
/// as feed and (future) chat for bounded memory. No per-user pools.
final profileVideoPlayerPoolProvider = globalVideoPlayerPoolProvider;
