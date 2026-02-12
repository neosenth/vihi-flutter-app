import '../network/media_url.dart';

/// Central place for cache key generation for app-wide media.
///
/// Use [mediaCacheKey] for any URL that should be cached (CDN media, avatars, etc.).
/// For our CDN URLs this strips ephemeral query params (e.g. token) so cache
/// survives token rotation.
String mediaCacheKey(String url) {
  if (isMediaCdnUrl(url)) {
    return stableMediaCacheKey(url);
  }
  // Non-CDN URLs: use as-is to avoid collisions; consider hashing if URLs are long.
  return url;
}
