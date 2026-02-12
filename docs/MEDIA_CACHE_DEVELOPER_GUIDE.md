# App-wide media cache – developer guide

This guide describes the unified media cache used across the ViHi app for images, thumbnails, and downloaded files (chat, profile, discover, feed, etc.).

## Overview

- **Single cache**: All cached media uses `AppMediaCacheManager` and shared limits.
- **Stable keys**: For our CDN URLs, cache keys strip ephemeral query params (e.g. `token`) so cached files survive token rotation.
- **Lifecycle**: Cache is cleared on logout and can be cleared manually from Settings.
- **Location**: Core APIs live under `lib/core/cache/` and are exported via `app_media_cache.dart`.

## When to use the cache

Use the app media cache whenever you:

- Display a **remote image** (avatar, thumbnail, chat image, etc.) with `CachedNetworkImage` or `CachedNetworkImageProvider`.
- **Download a file** for offline/open-in-external-app use (e.g. chat document/video).
- Want to **prefetch** a URL before the user navigates (e.g. next feed item).

Do **not** use it for:

- In-memory only data.
- Non-media HTTP responses (use your own caching if needed).

## Cache key strategy

Always use `mediaCacheKey(url)` from `lib/core/cache/app_media_cache.dart` when passing a `cacheKey` to `CachedNetworkImage` / `CachedNetworkImageProvider` or when calling `getSingleFile` / `getFileFromCache` with a key.

- For **our CDN** (`media.vihi.neosenth.com`), `mediaCacheKey(url)` returns a stable key with auth params stripped so the same asset is cached once and survives token refresh.
- For other URLs, the key is the URL as-is.

Use the **resolved URL** (with token if required) for the actual request, and the **stable key** for cache lookup:

```dart
final resolvedUrl = addMediaTokenToCdnUrl(url, mediaToken);
final key = mediaCacheKey(url);  // stable, no token
CachedNetworkImage(
  imageUrl: resolvedUrl,
  cacheKey: key,
  cacheManager: AppMediaCacheManager.instance,
  // ...
);
```

## Limits and TTL

- **Max objects**: 3000 entries (see `AppMediaCacheConfig.maxNrOfCacheObjects`). LRU eviction when exceeded.
- **Stale period**: 30 days (see `AppMediaCacheConfig.stalePeriod`). After that, entries are revalidated when used.
- **Byte limit**: Not enforced by the current store; eviction is by object count. Optional byte-based eviction can be added via a custom store if needed.

Configuration is in `lib/core/cache/app_media_cache_config.dart`.

## Lifecycle

- **Logout**: `AuthStateNotifier.logout()` clears auth storage, inbox cache prefs, **app media cache** (`AppMediaCacheManager.instance.emptyCache()`), and **HLS cache** (`clearHlsCache()`).
- **Settings**: The “Clear cache” row clears the app media cache and shows a “Cache cleared” snackbar. Cache size is shown next to the row when available.

## HLS playback URL resolver

Feed and profile video players resolve HLS URLs through `resolveHlsPlaybackUrl(hlsUrl)` (see `lib/core/cache/hls_url_resolver.dart`). By default this returns the raw URL. You can plug in an HLS cache proxy later by changing that implementation to return a proxy URL when available, with fallback to the raw URL. `clearHlsCache()` is called on logout and should clear any proxy state when implemented.

## Prefetch and cache stats

- **Prefetch**: Call `prefetchMedia(url, token: token)` to warm the cache in the background. Use for CDN URLs when you have a token; the cache key remains stable (no token in key).
- **Stats**: Use `getAppMediaCacheSizeBytes()` for approximate cache size, or `appMediaCacheSizeProvider` (Riverpod) to show “Cache: X MB” in the UI (e.g. Settings). Invalidate the provider after clearing the cache so the displayed size updates.

## Adding new media types or screens

1. **Images**: Use `CachedNetworkImage` (or `CachedNetworkImageProvider`) with `cacheManager: AppMediaCacheManager.instance` and `cacheKey: mediaCacheKey(yourUrl)`. For CDN URLs, resolve the request URL with `addMediaTokenToCdnUrl(url, token)` and keep the key from `mediaCacheKey(url)`.
2. **File download**: Use `AppMediaCacheManager.instance.getSingleFile(resolvedUrl, key: mediaCacheKey(url))` (and optionally `getFileFromCache(key)` first to avoid re-download).
3. **Prefetch**: Call `prefetchMedia(url, token: token)` when you know the user is likely to need the URL soon (e.g. next item in a list).

Do not introduce a new `CacheManager` or feature-specific cache for media; use the app-wide manager and `mediaCacheKey` so limits and eviction stay consistent and logout/settings clear one cache.

## File layout

| File | Purpose |
|------|--------|
| `lib/core/cache/app_media_cache.dart` | Barrel export for all cache APIs |
| `lib/core/cache/app_media_cache_config.dart` | Limits, TTL, cache key name |
| `lib/core/cache/app_media_cache_keys.dart` | `mediaCacheKey(url)` |
| `lib/core/cache/app_media_cache_manager.dart` | `AppMediaCacheManager.instance` |
| `lib/core/cache/app_media_cache_stats.dart` | `getAppMediaCacheSizeBytes()` |
| `lib/core/cache/app_media_cache_providers.dart` | `appMediaCacheSizeProvider` |
| `lib/core/cache/app_media_prefetch.dart` | `prefetchMedia(url, {token})` |
| `lib/core/cache/hls_url_resolver.dart` | `resolveHlsPlaybackUrl`, `clearHlsCache` |
| `lib/core/network/media_url.dart` | `addMediaTokenToCdnUrl`, `isMediaCdnUrl`, `stableMediaCacheKey` (used by cache keys) |
