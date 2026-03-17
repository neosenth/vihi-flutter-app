# Video Preload Sliding Window – Centralized Plan (DRY)

## Design Principle

**Single module, applied everywhere.** All video playback surfaces (feed, profile, chat shared, etc.) use `FullScreenVideoPlayer` → `VideoPlayerPool`. Preload optimizations live in one place and apply automatically to every screen.

---

## Video Playback Surfaces (Current)

| Screen | Widget | Pool | Preload Today |
|--------|--------|------|---------------|
| **Feed** | FullScreenVideoPlayer | globalVideoPlayerPoolProvider | _preloadFeedWindow (first 6, static) |
| **Profile** (4 screens) | FullScreenVideoPlayer | profileVideoPlayerPoolProvider (= global) | preloadByVideoIds in grid itemBuilder |
| **Chat shared video** | FullScreenVideoPlayer | globalVideoPlayerPoolProvider | None |
| **Profile grids** (5) | Grid of thumbnails | — | preloadByVideoIds when cell visible |
| **Chat screen** | Message list | — | preloadResolvedUrls for shared videos |
| **Alerts screen** | Notification list | — | preloadByVideoIds for video notifications |

**Key insight:** All full-screen vertical playback uses the same `FullScreenVideoPlayer` and `VideoPlayerPool`. Any change to the pool or to `FullScreenVideoPlayer` applies to feed, profile, and chat shared automatically.

---

## Centralized Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    VideoPlaybackPreloadService                           │
│  (NEW – single module for all cache preload)                             │
│  • preloadAhead(videos, currentIndex, count)                             │
│  • preloadFromStart(videos, count)  // for grids / initial load          │
│  • preloadByVideoIds(ids, max)      // for chat, alerts                  │
│  • Uses HlsPreloadCoordinator internally                                │
└─────────────────────────────────────────────────────────────────────────┘
                                    ▲
                                    │ calls
┌───────────────────────────────────┴───────────────────────────────────────┐
│                     FullScreenVideoPlayer                                  │
│  • Calls pool.assign(videos, index)                                       │
│  • Calls VideoPlaybackPreloadService.preloadAhead(videos, index, 4)       │
│  • Single integration point – applies to feed, profile, chat shared       │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                        VideoPlayerPool                                    │
│  • Staggered opens (Phase 1)                                              │
│  • Preserve pending (Phase 4)                                             │
│  • Shared by all FullScreenVideoPlayer screens                            │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## New Module: VideoPlaybackPreloadService

**Location:** `lib/features/video_player/core/video_playback_preload_service.dart`

**Responsibilities:**
- Scroll-aware cache preload (manifest + first segment via proxy)
- Single API used by FullScreenVideoPlayer, grids, chat, alerts
- Wraps HlsPreloadCoordinator; extracts hlsUrl from FeedVideo

**API:**
```dart
class VideoPlaybackPreloadService {
  /// Preload next [count] videos ahead of [currentIndex].
  /// Call from FullScreenVideoPlayer when assign runs.
  void preloadAhead(List<FeedVideo> videos, int currentIndex, {int count = 4});

  /// Preload first [count] videos (for grids, initial load before player opens).
  void preloadFromStart(List<FeedVideo> videos, {int count = 4});

  /// Preload by video IDs (for chat, alerts – when only IDs available).
  Future<void> preloadByVideoIds(Iterable<String> videoIds, {int max = 4});
}
```

**Provider:** `videoPlaybackPreloadServiceProvider` – used by FullScreenVideoPlayer, grids, chat, alerts.

---

## Integration Points (DRY)

### 1. FullScreenVideoPlayer (primary – applies everywhere)

When `_pool.assign(videos, clampedIndex)` is called, also call:

```dart
ref.read(videoPlaybackPreloadServiceProvider).preloadAhead(videos, clampedIndex, count: 4);
```

**Screens affected automatically:** Feed, Profile (4), Chat shared video.

### 2. Profile grids (migrate to shared service)

Replace `videoHlsPreloadServiceProvider.preloadByVideoIds` with:

```dart
ref.read(videoPlaybackPreloadServiceProvider).preloadByVideoIds([video.videoId], max: 1);
```

Or use `preloadFromStart(listState.videos, count: 4)` when grid becomes visible.

### 3. Feed screen

**Remove** `_preloadFeedWindow` – FullScreenVideoPlayer handles it via `preloadAhead`.

### 4. Chat screen

Replace `videoHlsPreloadServiceProvider` with `videoPlaybackPreloadServiceProvider.preloadByVideoIds`.

### 5. Alerts screen

Replace `videoHlsPreloadServiceProvider` with `videoPlaybackPreloadServiceProvider.preloadByVideoIds`.

---

## Implementation Phases

### Phase 1: Stagger pool preload (VideoPlayerPool)

| Change | Location | Applies to |
|--------|----------|------------|
| Staggered delays | video_player_pool.dart | Feed, Profile, Chat shared |
| Reduce first delay | 600ms → 200ms for slot+1 | All |
| Per-slot stagger | +1 at 200ms, +2 at 400ms, -1 at 300ms, -2 at 500ms | All |

### Phase 2: VideoPlaybackPreloadService (new module)

| Change | Location | Applies to |
|--------|----------|------------|
| Create service | video_playback_preload_service.dart | — |
| Create provider | video_player/providers | — |
| Integrate in FullScreenVideoPlayer | full_screen_video_player.dart | Feed, Profile, Chat shared |
| Remove feed _preloadFeedWindow | feed_screen.dart | Feed |

### Phase 3: Migrate scattered preload to service

| Change | Location | Replaces |
|--------|----------|----------|
| Profile grids | profile_*_grid.dart (5 files) | videoHlsPreloadServiceProvider → videoPlaybackPreloadServiceProvider |
| Chat screen | chat_screen.dart | Same provider, same API |
| Alerts screen | alerts_screen.dart | Same provider, same API |

### Phase 4: Preserve pending opens (VideoPlayerPool)

| Change | Location | Applies to |
|--------|----------|------------|
| Filter _pendingOpens on assign | video_player_pool.dart | All |

### Phase 5 (optional): Asymmetric window

| Change | Location | Applies to |
|--------|----------|------------|
| _windowBehind=1, _windowAhead=3 | video_player_pool.dart | All |

---

## File Structure

```
lib/features/video_player/
├── core/
│   ├── video_playback_preload_service.dart   # NEW
│   ├── video_source_resolver.dart
│   └── ...
├── presentation/
│   ├── controllers/
│   │   └── video_player_pool.dart            # Phase 1, 4
│   ├── providers/
│   │   ├── global_video_player_pool_provider.dart
│   │   └── video_playback_preload_provider.dart  # NEW
│   └── widgets/
│       └── full_screen_video_player.dart     # Phase 2
```

---

## Dependencies

VideoPlaybackPreloadService depends on:
- `HlsPreloadCoordinator` (existing)
- `FeedVideo` / `resolveVideoPlaybackSource` for hlsUrl extraction
- `FeedPlaybackResolver` for preloadByVideoIds (resolve video ID → hlsUrl)

The existing `VideoHlsPreloadService` in feed_providers can be refactored: VideoPlaybackPreloadService wraps HlsPreloadCoordinator and FeedPlaybackResolver, providing a unified API. `VideoHlsPreloadService` can be deprecated or made to delegate to VideoPlaybackPreloadService for backward compatibility during migration.

---

## Success Criteria

- **DRY:** One preload service, one pool; all screens benefit automatically.
- **Feed, Profile, Chat shared:** Preload ahead on scroll; staggered pool opens.
- **Grids, Chat, Alerts:** Use same service for consistency.
- **No regression** in bandwidth or memory.
