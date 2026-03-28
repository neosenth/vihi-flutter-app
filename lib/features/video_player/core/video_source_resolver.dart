import 'package:path/path.dart' as p;

import '../../../core/cache/app_media_cache.dart';
import '../../feed/domain/feed_content.dart';

/// Resolves the best playable source for a [FeedContent].
///
/// Priority:
/// 1) validated (and optionally proxied) HLS URL
/// 2) local file URI fallback
String? resolveVideoPlaybackSource(FeedContent video) {
  final hls = video.hlsUrl;
  if (hls != null && hls.isNotEmpty) {
    final validated = resolveHlsPlaybackUrl(hls);
    if (validated != null && validated.isNotEmpty) return validated;
  }
  final localPath = video.localFilePath;
  if (localPath != null && localPath.isNotEmpty) {
    final safePath = _sanitizeLocalPlaybackPath(localPath);
    if (safePath != null) {
      return Uri.file(safePath).toString();
    }
  }
  return null;
}

String? _sanitizeLocalPlaybackPath(String rawPath) {
  final trimmed = rawPath.trim();
  if (trimmed.isEmpty || trimmed.contains('\u0000')) return null;
  if (!p.isAbsolute(trimmed)) return null;
  final normalized = p.normalize(trimmed);
  if (p.split(normalized).contains('..')) return null;
  final ext = p.extension(normalized).toLowerCase();
  const allowedExt = {'.mp4', '.mov', '.m4v', '.webm', '.mkv'};
  if (!allowedExt.contains(ext)) return null;
  return normalized;
}
