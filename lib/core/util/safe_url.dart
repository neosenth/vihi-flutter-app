import '../network/media_cdn_config.dart';

/// Utilities for validating URLs before using them in Image.network, CachedNetworkImage, etc.
/// Only allows https URLs whose host is in the allowlist (prevents javascript:, data:, open redirects).
class SafeUrl {
  SafeUrl._();

  /// Allowed host suffixes (host must equal or end with one of these, e.g. "neosenth.com" allows api.vihi.neosenth.com).
  static const List<String> _allowedHostSuffixes = [
    'neosenth.com',
    // ViHi brand domain — share/preview links + assets on vihi.now / dev.vihi.now.
    'vihi.now',
    // Legacy profile photos can be served from lh*.googleusercontent.com.
    'googleusercontent.com',
  ];

  /// Returns true if [url] is safe to use for network image/link: https and host in allowlist.
  static bool isSafeNetworkUrl(String? url) {
    return sanitizeNetworkUrl(url) != null;
  }

  /// Returns [url] if it is safe for network image/link, otherwise null.
  /// Use the result in Image.network / CachedNetworkImage; if null, show placeholder.
  ///
  /// Hosts in [getAllowedMediaCdnHosts] (e.g. from `MEDIA_CDN_ALLOWED_HOSTS`) are allowed so
  /// thumbnails and avatars resolve the same way as [VihiImage] / [AuthenticatedFileService].
  static String? sanitizeNetworkUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final trimmed = url.trim();
    Uri? uri;
    try {
      uri = Uri.parse(trimmed);
    } catch (_) {
      return null;
    }
    if (!uri.hasScheme || uri.scheme.toLowerCase() != 'https') return null;
    final host = uri.host.toLowerCase();
    if (host.isEmpty) return null;
    if (isAllowedMediaCdnHost(host)) return trimmed;
    for (final suffix in _allowedHostSuffixes) {
      if (host == suffix || host.endsWith('.$suffix')) return trimmed;
    }
    return null;
  }
}
