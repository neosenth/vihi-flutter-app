# Video Player – Security and Performance Audit Report

**Scope:** Video player feature (feed/profile/shared-video playback), related caches, HLS resolution, comments UI, scrubber/VTT, and global pool.  
**Date:** 2025-02-13.

---

## 1. Executive Summary

| Area | Summary |
|------|--------|
| **Security** | HLS/VTT URLs are not validated before use; playback and VTT images can load arbitrary URLs. Comment text length is not enforced. Error messages can expose internal details. One extra `Player` on FeedScreen may outlive the route. |
| **Performance** | Pool design (11 players, reuse by video id) is sound. Hardware acceleration is disabled. Position polling and cache persistence are tunable. VTT scrubber image listener is not removed on dispose (leak risk). |

---

## 2. Security Findings

### 2.1 HLS / playback URL handling (Medium)

**Location:**  
- [video_player_pool.dart](lib/features/video_player/presentation/controllers/video_player_pool.dart) – `resolveHlsPlaybackUrl(video.hlsUrl!)` then `player.open(Media(playbackUrl))`.  
- [feed_screen.dart](lib/features/feed/presentation/screens/feed_screen.dart) – `resolveHlsPlaybackUrl(nextPlayableUrl)` then `_player.open(Media(url))`.  
- [hls_url_resolver.dart](lib/core/cache/hls_url_resolver.dart) – currently returns the URL as-is.

**Issue:**  
`hlsUrl` comes from the backend (GetPlaybackURLs / feed API) and is passed to media_kit without validation. If the API or cache is compromised, or if the backend returns a malicious URL, the app could:

- Stream from an arbitrary origin (SSRF-style risk if backend is tricked).  
- Follow redirects to non-HTTPS or unintended hosts.

**Recommendation:**  
- Restrict allowed schemes to `https` (and optionally `http` only in debug).  
- Validate host (e.g. allowlist: `media.vihi.neosenth.com` and any CDN you control).  
- Optionally enforce path/query patterns for HLS (e.g. `.m3u8` or known API paths).  
Implement this in `resolveHlsPlaybackUrl` (or a validator called by it) so all playback paths use the same rule.

---

### 2.2 VTT and scrubber image URLs (Medium)

**Location:**  
- [vtt_thumbnail_index.dart](lib/features/feed/presentation/vtt/vtt_thumbnail_index.dart) – parses VTT from `vttUrl`, resolves image URLs via `_resolveUrl(base, imageUrl)`.  
- [video_scrubber.dart](lib/features/video_player/presentation/widgets/video_scrubber.dart) – `_VttThumbnailImage` uses `widget.cue.imageUrl` in `NetworkImage` and `Image.network`.

**Issue:**  
VTT content is fetched from the backend (`vttUrl`); image URLs in the VTT can be absolute (`http://` / `https://`) and are used as-is. A compromised or malicious VTT could:

- Load images from arbitrary origins (tracking, SSRF, or inappropriate content).  
- Expose user presence (e.g. when scrubber is used) to third-party servers.

**Recommendation:**  
- Restrict image URLs to your CDN/media domain (e.g. same allowlist as HLS).  
- In `VttThumbnailIndex._parseVtt`, reject or rewrite non-allowlisted image URLs before creating `VttCue`.  
- Optionally use a single image cache/loader that enforces the same policy (e.g. via `AppMediaCacheManager` or a custom `ImageProvider`).

---

### 2.3 Comment input and API identifiers (Low)

**Location:**  
- [video_comments_bottom_sheet.dart](lib/features/video_player/presentation/widgets/video_comments_bottom_sheet.dart) – `_sendComment` uses `_controller.text.trim()`, `_editComment` uses `textController.text.trim()`; `videoId` and `commentId` are passed to callbacks.

**Issue:**  
- No client-side limit on comment length (only `maxLines: 3` in the edit dialog). Very long text could be sent to the API.  
- `videoId` / `commentId` are passed through to API callbacks; if any caller trusted these as safe for logging or downstream use, injection would matter. Current code uses them as opaque IDs; risk is low if backend always validates.

**Recommendation:**  
- Enforce a maximum comment length (e.g. 500–2000 chars) before calling `postComment` / `updateComment` and show an error.  
- Ensure backend validates and bounds comment length and that IDs are never interpolated into raw queries or logs.

---

### 2.4 Error and exception exposure (Low)

**Location:**  
- [shared_video_screen.dart](lib/features/feed/presentation/screens/shared_video_screen.dart) – `e.toString()` in error placeholder.  
- [video_comments_bottom_sheet.dart](lib/features/video_player/presentation/widgets/video_comments_bottom_sheet.dart) – `_error = e.toString()` from `fetchComments`.  
- [full_screen_video_player.dart](lib/features/video_player/presentation/widgets/full_screen_video_player.dart) – `_defaultErrorPlaceholder(context, error.toString(), ...)`.

**Issue:**  
Exceptions are shown to the user as-is. In debug or with verbose errors, this can expose stack traces, paths, or backend details.

**Recommendation:**  
- In release, show a generic message (e.g. “Couldn’t load video” / “Something went wrong”) and log the full error internally.  
- Use a small error-sanitizer or environment check so `e.toString()` is only shown in debug.

---

### 2.5 FeedScreen dedicated player lifecycle (Low)

**Location:**  
- [feed_screen.dart](lib/features/feed/presentation/screens/feed_screen.dart) – `late final Player _player` used when `videoPostProvider` supplies a new `hlsUrl` (e.g. after upload). `_player` is disposed in `dispose()`.

**Issue:**  
If the user navigates away before `dispose()` runs (e.g. rare race or custom navigation), the `Player` could outlive the screen. Unlikely with normal push/pop.

**Recommendation:**  
- Prefer using the global pool for the “just uploaded” video as well (e.g. inject the upload video into the feed list and let the pool play it), so you don’t maintain a second player.  
- If you keep the dedicated player, ensure no route can leave FeedScreen mounted without calling dispose (e.g. avoid keeping FeedScreen in the tree with a different route on top without proper lifecycle).

---

## 3. Performance Findings

### 3.1 VideoPlayerPool design (Good)

**Location:**  
- [video_player_pool.dart](lib/features/video_player/presentation/controllers/video_player_pool.dart)  
- [global_video_player_pool_provider.dart](lib/features/video_player/presentation/providers/global_video_player_pool_provider.dart)

**Observations:**  
- Fixed window of 11 players, reuse by `videoId`, eviction prefers slots outside the current window.  
- Single global pool for feed/profile (and future chat) keeps memory bounded.  
- `assign()` avoids opening the same video twice and defers `notifyListeners()` with `addPostFrameCallback` when in build to prevent setState-during-build.

**Recommendation:**  
- Keep the current design. If you add more surfaces (e.g. chat), continue sharing the same pool; only consider a second pool if you have a clear need (e.g. two full-screen feeds visible at once).

---

### 3.2 Hardware acceleration (Tunable)

**Location:**  
- [video_player_pool.dart](lib/features/video_player/presentation/controllers/video_player_pool.dart) – `VideoControllerConfiguration(enableHardwareAcceleration: false)`.

**Issue:**  
Disabling hardware acceleration can reduce battery/GPU load but may increase CPU and frame drops on complex feeds.

**Recommendation:**  
- Try `enableHardwareAcceleration: true` on a range of devices and measure frame rate and battery.  
- If you see decoder or rendering issues (e.g. on older Android), make this configurable (e.g. by OS version or device tier) or keep it off only where necessary.

---

### 3.3 Position polling (Tunable)

**Location:**  
- [video_player_pool.dart](lib/features/video_player/presentation/controllers/video_player_pool.dart) – `_positionPollInterval = Duration(milliseconds: 100)` and a `Timer.periodic` for the current player’s position/duration.

**Issue:**  
100 ms polling is reasonable for scrubber/progress UI; higher frequency increases CPU use with little benefit.

**Recommendation:**  
- Keep 100 ms unless you need finer progress (e.g. for precise sync). If you add more listeners, consider a single stream that others subscribe to instead of duplicating timers.

---

### 3.4 VTT scrubber – ImageStreamListener leak (Medium)

**Location:**  
- [video_scrubber.dart](lib/features/video_player/presentation/widgets/video_scrubber.dart) – `_VttThumbnailImageState._loadImage()` calls `stream.addListener(ImageStreamListener(...))` and never removes it. No `dispose()` in `_VttThumbnailImageState`.

**Issue:**  
When the scrubber is disposed or the cue changes, the `ImageStreamListener` remains attached to the `ImageStreamCompleter`. This can keep image data and the stream in memory (minor leak per scrub, more noticeable if the user opens/closes the player or changes videos often).

**Recommendation:**  
- Keep a reference to the `ImageStreamCompleter` and the listener.  
- In `dispose()`, call `completer.removeListener(listener)`.  
- If the stream has a `removeListener`-style API, use it when the widget is disposed or when the cue changes and a new load is started.

---

### 3.5 Playback cache (Good)

**Location:**  
- [feed_playback_cache.dart](lib/features/feed/data/feed_playback_cache.dart) – in-memory map + SharedPreferences, TTL 24h, max 300 entries, LRU eviction.

**Observations:**  
- Bounded size and TTL limit memory and stale data.  
- JSON decode wrapped in try/catch to avoid crashes on corrupt prefs.  
- `_saveToDisk()` is called after each `put`; for very frequent updates, consider debouncing writes.

**Recommendation:**  
- Optional: debounce `_saveToDisk()` (e.g. 1–2 seconds after last `put`) to reduce I/O on rapid resolution.  
- Keep calling `clearHlsCache()` (and clear this cache) on logout so no user-specific URLs persist.

---

### 3.6 Feed playback resolver concurrency (Good)

**Location:**  
- [feed_playback_resolver.dart](lib/features/feed/data/feed_playback_resolver.dart) – `maxConcurrent = 4` for resolving playback URLs.

**Observation:**  
Concurrency is capped, which avoids thundering herd and respects the backend.

**Recommendation:**  
- No change needed unless you observe timeouts; then consider a slight increase (e.g. 6) or retries with backoff.

---

### 3.7 FullScreenVideoPlayer initialIndex (Minor)

**Location:**  
- [full_screen_video_player.dart](lib/features/video_player/presentation/widgets/full_screen_video_player.dart) – `initialPage: widget.initialIndex.clamp(0, 999999)` and `_currentPageIndex = widget.initialIndex.clamp(0, 999999)`.

**Issue:**  
If the list has only a few items, clamping to 999999 can still create a large initial page index; PageController may behave oddly. In practice, callers pass 0 or a small index.

**Recommendation:**  
- Clamp to the actual list length when available (e.g. `min(widget.initialIndex, videos.length - 1)` after you have `videos`), or pass the list length into the widget and clamp `initialIndex` to `min(initialIndex, max(0, length - 1))` so the initial page is always valid.

---

## 4. Summary Table

| ID | Area | Severity | Recommendation |
|----|------|----------|----------------|
| S1 | HLS URL validation | Medium | Allowlist scheme (https) and host in `resolveHlsPlaybackUrl`. |
| S2 | VTT image URL validation | Medium | Restrict VTT image URLs to CDN/media domain in `VttThumbnailIndex`. |
| S3 | Comment length | Low | Enforce max length before post/update; validate on backend. |
| S4 | Error message exposure | Low | Sanitize or generic messages in release; log full error internally. |
| S5 | FeedScreen Player lifecycle | Low | Prefer pool for upload playback; ensure dispose on route exit. |
| P1 | VTT ImageStreamListener | Medium | Remove listener in `_VttThumbnailImageState.dispose()`. |
| P2 | Hardware acceleration | Low | Test with `true`; make configurable if needed. |
| P3 | Position poll interval | Low | Keep 100 ms; consider single source of truth for position. |
| P4 | Playback cache disk writes | Low | Optional debounce of `_saveToDisk()`. |
| P5 | initialIndex clamping | Low | Clamp to actual list length when available. |

---

## 5. References (file paths)

- `vihi-flutter-app/lib/features/video_player/` – pool, full-screen player, page, scrubber, comments, actions.  
- `vihi-flutter-app/lib/features/feed/` – feed_video, playback cache, playback resolver, feed_screen, VTT index.  
- `vihi-flutter-app/lib/core/cache/hls_url_resolver.dart` – HLS URL resolution.  
- `vihi-flutter-app/lib/core/network/media_url.dart` – CDN token and URL helpers.
