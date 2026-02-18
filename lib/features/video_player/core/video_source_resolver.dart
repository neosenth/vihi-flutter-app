import '../../../core/cache/app_media_cache.dart';
import '../../feed/domain/feed_video.dart';

/// Resolves the best playable source for a [FeedVideo].
///
/// Priority:
/// 1) validated (and optionally proxied) HLS URL
/// 2) local file URI fallback
String? resolveVideoPlaybackSource(FeedVideo video) {
  final hls = video.hlsUrl;
  if (hls != null && hls.isNotEmpty) {
    final validated = resolveHlsPlaybackUrl(hls);
    if (validated != null && validated.isNotEmpty) return validated;
  }
  final localPath = video.localFilePath;
  if (localPath != null && localPath.isNotEmpty) {
    return Uri.file(localPath).toString();
  }
  return null;
}
