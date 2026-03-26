# Video Preload Sliding Window — V2 Plan (Revised)

Centralized, scroll-aware preload system for all video playback surfaces.
Builds on the V1 plan with fixes for double-fetching, stale-queue accumulation,
rebuild-triggered over-preloading, and a missing API (`preloadResolvedUrls`).

---

## Current State

| Screen | Widget | Preload Today | Problems |
|---|---|---|---|
| **Feed** | FullScreenVideoPlayer + pool | `_preloadFeedWindow` — first 6, static | Not scroll-aware; always fires from index 0 |
| **Profile** (4 screens) | FullScreenVideoPlayer + pool | `preloadByVideoIds` in grid builder | Per-cell — fires on every build/rebuild |
| **Chat shared video** | FullScreenVideoPlayer + pool | None | No cache preload at all |
| **Profile grids** (5) | Grid thumbnails | `preloadByVideoIds` per cell | One call per visible cell, every rebuild |
| **Chat screen** | Message list | `preloadResolvedUrls` + `preloadByVideoIds` | Two code paths, different APIs |
| **Alerts screen** | Notification list | `preloadByVideoIds` | Works, but scattered |

**Pool:** `VideoPlayerPool` — 5 players (current ± 2), single delayed-open timer at 600ms for all non-current slots.

---

## Design Principles

1. **Single module, applied everywhere.** All cache preload goes through `VideoPlaybackPreloadService`.
2. **Pool opens ≠ cache preload.** The pool opens `Player` instances (expensive, limited to 5). The preload service does lightweight HTTP fetches (manifest + optional first segment) to warm the HTTP cache. They must not duplicate work.
3. **Scroll-aware, not rebuild-aware.** Preload fires on index changes, not on every widget rebuild.
4. **Stale work is cancellable.** Rapid scrolling doesn't fill queues with videos the user has already passed.

---

## Architecture

```
┌──────────────────────────────────────────────────────────────────────────┐
│                    VideoPlaybackPreloadService                           │
│  (NEW — single module for all cache preload)                             │
│  • preloadAhead(videos, currentIndex, poolWindowSize, count)             │
│  • preloadByVideoIds(ids, max)                                           │
│  • preloadResolvedUrls(hlsUrls, max)    // kept for chat HLS paths       │
│  • cancelStale(currentIndex, videos)    // drop queued work behind user   │
│  Uses HlsPreloadCoordinator + FeedPlaybackResolver internally           │
│  Generation counter to skip stale enqueues                               │
└──────────────────────────────────────────────────────────────────────────┘
                                    ▲
                                    │ calls
┌───────────────────────────────────┴───────────────────────────────────────┐
│                     FullScreenVideoPlayer                                  │
│  • Calls pool.assign(videos, index)        — opens 5 players              │
│  • Calls preloadService.preloadAhead(…)    — warms cache beyond pool      │
│  • Guard: only fires on index change, not on every rebuild                │
│  • Single integration point — applies to feed, profile, chat shared       │
└───────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌──────────────────────────────────────────────────────────────────────────┐
│                        VideoPlayerPool                                    │
│  • Per-slot staggered opens (Phase 1)                                     │
│  • Preserve pending opens on reassign (Phase 4)                           │
│  • Shared by all FullScreenVideoPlayer screens                            │
└──────────────────────────────────────────────────────────────────────────┘
```

---

## New Module: VideoPlaybackPreloadService

**File:** `lib/features/video_player/core/video_playback_preload_service.dart`

```dart
class VideoPlaybackPreloadService {
  VideoPlaybackPreloadService(this._coordinator, this._resolver);

  final HlsPreloadCoordinator _coordinator;
  final FeedPlaybackResolver _resolver;

  /// Incremented on each preloadAhead call. Items enqueued with an older
  /// generation are skipped in _coordinator._drain() (see Phase 2b).
  int _generation = 0;

  /// Last index that triggered preloadAhead — used for dedup guard.
  int _lastPreloadIndex = -1;

  /// Preload cache for [count] videos BEYOND the pool window.
  /// Skips indices already covered by the pool (currentIndex ± poolHalfWindow).
  ///
  /// Called from FullScreenVideoPlayer on index change only.
  void preloadAhead(
    List<FeedVideo> videos,
    int currentIndex, {
    int poolHalfWindow = 2,
    int count = 4,
  }) {
    if (currentIndex == _lastPreloadIndex) return; // rebuild guard
    _lastPreloadIndex = currentIndex;
    _generation++;
    final gen = _generation;

    // Start preloading AFTER pool window
    final preloadStart = currentIndex + poolHalfWindow + 1;
    final preloadEnd = (preloadStart + count).clamp(0, videos.length);

    for (int i = preloadStart; i < preloadEnd; i++) {
      final hls = videos[i].hlsUrl;
      if (hls == null || hls.isEmpty) continue;
      _coordinator.enqueueResolvedUrl(hls);
    }

    // Also cancel stale items behind the user
    _cancelBehind(videos, currentIndex, poolHalfWindow);
  }

  /// Preload by video IDs — for grids, chat, alerts (where only IDs are known).
  Future<void> preloadByVideoIds(Iterable<String> videoIds, {int max = 4}) async {
    // Delegates to FeedPlaybackResolver → HlsPreloadCoordinator
    // (Same implementation as existing VideoHlsPreloadService.preloadByVideoIds)
  }

  /// Preload already-resolved HLS URLs — for chat messages with direct paths.
  Future<void> preloadResolvedUrls(Iterable<String> hlsUrls, {int max = 6}) async {
    final subset = hlsUrls.where((url) => url.trim().isNotEmpty).take(max);
    await _coordinator.enqueueManyResolvedUrls(subset);
  }

  /// Remove queued preload tasks for videos the user has scrolled past.
  void _cancelBehind(List<FeedVideo> videos, int currentIndex, int poolHalfWindow) {
    final behindEnd = (currentIndex - poolHalfWindow - 1).clamp(0, videos.length);
    final staleUrls = <String>{};
    for (int i = 0; i < behindEnd; i++) {
      final hls = videos[i].hlsUrl;
      if (hls != null && hls.isNotEmpty) staleUrls.add(hls);
    }
    if (staleUrls.isNotEmpty) {
      _coordinator.removeFromQueue(staleUrls);
    }
  }

  /// Reset state when the service is no longer needed.
  void reset() {
    _lastPreloadIndex = -1;
    _generation++;
  }
}
```

**Provider:** `lib/features/video_player/presentation/providers/video_playback_preload_provider.dart`

```dart
final videoPlaybackPreloadServiceProvider = Provider<VideoPlaybackPreloadService>((ref) {
  final coordinator = ref.watch(hlsPreloadCoordinatorProvider);
  final resolver = ref.watch(feedPlaybackResolverProvider);
  return VideoPlaybackPreloadService(coordinator, resolver);
});
```

---

## Changes to HlsPreloadCoordinator

### New method: `removeFromQueue`

```dart
/// Remove queued tasks whose raw URL matches any in [urls].
/// Does not cancel in-flight tasks (they're almost done anyway).
void removeFromQueue(Set<String> urls) {
  _queue.removeWhere((task) => urls.contains(task.rawHlsUrl));
}
```

This is a lightweight addition (~3 lines) to support stale-queue cancellation without breaking the existing API.

---

## Changes to VideoPlayerPool (Phase 1: Per-Slot Stagger)

### Current behavior
Single `Timer(_delayedOpenDelay, …)` at 600ms fires once and bulk-opens all `_pendingOpens`.

### New behavior
Replace single timer with per-slot `Future.delayed` calls, each with a computed delay based on distance from current slot. The current video still opens immediately (no delay).

```dart
// In assign(), replace the single-timer block with:
final staggerMs = _slotStaggerDelay(slot, _currentSlot);
final pending = _PendingOpen(
  slot: slot,
  playerIndex: playerIndex,
  videoId: videoId,
  playbackKey: playbackKey,
  source: source,
  generation: _assignGeneration,
);
_pendingOpens.add(pending);

// Launch per-slot delayed open
_scheduleDelayedOpen(pending, Duration(milliseconds: staggerMs));

// --- helper ---
/// Returns ms delay for a slot relative to current.
/// +1: 200ms, -1: 300ms, +2: 400ms, -2: 500ms
/// Forward slots get priority over backward slots.
int _slotStaggerDelay(int slot, int currentSlot) {
  final delta = slot - currentSlot;
  if (delta == 0) return 0;
  if (delta == 1) return 200;
  if (delta == -1) return 300;
  if (delta == 2) return 400;
  if (delta == -2) return 500;
  return 600; // fallback
}

void _scheduleDelayedOpen(_PendingOpen p, Duration delay) {
  final gen = _assignGeneration;
  Future.delayed(delay, () {
    if (_assignGeneration != gen) return;           // stale
    if (p.slot == _currentSlot) return;             // became current
    if (p.playerIndex < 0 || p.playerIndex >= _players.length) return;
    if (_playerToVideoId[p.playerIndex] != p.videoId ||
        _playerToPlaybackKey[p.playerIndex] != p.playbackKey) return;
    final source = buildPlaybackSource(p.source);
    _players[p.playerIndex].open(source).then((_) {
      _failedOpenSlot = null;
      _playerToCompletedKey[p.playerIndex] = p.playbackKey;
    }).catchError((Object e) {
      if (kDebugMode) debugPrint('[VideoPool] staggered open failed slot=${p.slot}: $e');
      _failedOpenSlot = p.slot;
      _failedOpenSource = p.source;
    });
  });
}
```

> **Key change:** Remove `_delayedOpenTimer` field entirely. Generation counter handles cancellation.

---

## Changes to FullScreenVideoPlayer (Phase 2: Integration)

In `_buildPageView`, add a preload call gated to **index changes only**:

```dart
// After _pool.assign(videos, clampedIndex):
if (clampedIndex != _lastPreloadedIndex) {
  _lastPreloadedIndex = clampedIndex;
  ref.read(videoPlaybackPreloadServiceProvider).preloadAhead(
    videos,
    clampedIndex,
    poolHalfWindow: 2,
    count: 4,
  );
}
```

Add `int _lastPreloadedIndex = -1;` as an instance field.

> **This replaces the need for `_preloadFeedWindow` in feed_screen.dart and is automatically
> used by all screens that use `FullScreenVideoPlayer`.

---

## Phase 3: Migrate Scattered Preload Calls

All existing `videoHlsPreloadServiceProvider` call sites switch to `videoPlaybackPreloadServiceProvider`.

### Feed Screen
- **Remove:** `_preloadFeedWindow` method and `_feedPreloadSeen` set
- **Remove:** `videoHlsPreloadServiceProvider` import
- No replacement needed — `FullScreenVideoPlayer` handles it now

### Profile Grids (5 files)

| File | Current | Replacement |
|---|---|---|
| `profile_feed_grid.dart` | `videoHlsPreloadServiceProvider.preloadByVideoIds` | `videoPlaybackPreloadServiceProvider.preloadByVideoIds` |
| `profile_videos_grid.dart` | Same | Same replacement |
| `profile_jobs_posted_grid.dart` | Same | Same replacement |
| `profile_jobs_done_grid.dart` | Same | Same replacement |
| `profile_saved_grid.dart` | Same | Same replacement |

### Chat Screen
Replace both calls in `_preloadHlsForMessage`:
```dart
void _preloadHlsForMessage(ChatMessage msg) {
  final directPath = (msg.data?['path'] as String?)?.trim() ?? '';
  if (directPath.contains('.m3u8')) {
    unawaited(
      ref.read(videoPlaybackPreloadServiceProvider).preloadResolvedUrls([
        directPath,
      ], max: 1),
    );
  }
  final sharedId = (msg.data?['video_share_id'] as String?)?.trim() ?? '';
  if (sharedId.isEmpty || _preloadedVideoIds.contains(sharedId)) return;
  _preloadedVideoIds.add(sharedId);
  unawaited(
    ref.read(videoPlaybackPreloadServiceProvider).preloadByVideoIds([
      sharedId,
    ], max: 1),
  );
}
```

### Alerts Screen
```dart
// Replace:
ref.read(videoHlsPreloadServiceProvider).preloadByVideoIds([...])
// With:
ref.read(videoPlaybackPreloadServiceProvider).preloadByVideoIds([...])
```

---

## Phase 4: Preserve Pending Opens on Reassign

Currently `assign()` clears all `_pendingOpens` on every call. When the user scrolls one video, pending opens for still-valid adjacent slots are lost and must be re-scheduled.

### Change
Instead of `_pendingOpens.clear()`, filter to keep pending opens that are still within the new window:

```dart
// In assign(), replace:
_pendingOpens.clear();
// With:
_pendingOpens.removeWhere((p) {
  final newSlot = p.slot + (oldWindowStart - _windowStart);
  // Keep if still within window and still valid
  return newSlot < 0 || newSlot >= _windowSize;
});
```

---

## Phase 5 (Optional): Asymmetric Cache Preload Window

> [!NOTE]
> Pool window stays symmetric (current ± 2). Only the **cache preload** is asymmetric.
> This is much simpler and achieves the same UX benefit.

Change `preloadAhead` call from the `FullScreenVideoPlayer`:
```dart
ref.read(videoPlaybackPreloadServiceProvider).preloadAhead(
  videos,
  clampedIndex,
  poolHalfWindow: 2,
  count: 5,  // preload 5 beyond pool — effectively 3 more ahead
);
```

The pool still opens current ± 2 players. The preload service warms indices `current+3` through `current+7`.
No pool refactoring needed.

---

## Deprecated: VideoHlsPreloadService

After Phase 3 migration is complete:

1. Remove `VideoHlsPreloadService` class from `feed_providers.dart`
2. Remove `videoHlsPreloadServiceProvider` from `feed_providers.dart`
3. Remove unused imports from all migrated files

---

## Implementation Phases (ordered)

### Phase 1: Per-Slot Stagger (VideoPlayerPool)
| Change | File | Impact |
|---|---|---|
| Replace single timer with per-slot `Future.delayed` | `video_player_pool.dart` | All playback screens |
| Remove `_delayedOpenTimer` field, add `_scheduleDelayedOpen` | Same | Same |
| Forward slots (200ms, 400ms) open before backward (300ms, 500ms) | Same | Same |

### Phase 2a: VideoPlaybackPreloadService (new module)
| Change | File | Impact |
|---|---|---|
| Create service class | `video_playback_preload_service.dart` [NEW] | — |
| Create provider | `video_playback_preload_provider.dart` [NEW] | — |

### Phase 2b: HlsPreloadCoordinator addition
| Change | File | Impact |
|---|---|---|
| Add `removeFromQueue(Set<String>)` | `hls_preload_coordinator.dart` | All preload consumers |

### Phase 2c: FullScreenVideoPlayer integration
| Change | File | Impact |
|---|---|---|
| Add `_lastPreloadedIndex` field | `full_screen_video_player.dart` | All playback screens |
| Call `preloadAhead` on index change | Same | Same |

### Phase 3: Migrate call sites
| Change | File | Replaces |
|---|---|---|
| Remove `_preloadFeedWindow` | `feed_screen.dart` | Static first-6 preload |
| Profile grids × 5 | `profile_*_grid.dart` | `videoHlsPreloadServiceProvider` |
| Chat screen | `chat_screen.dart` | Both `preloadResolvedUrls` and `preloadByVideoIds` |
| Alerts screen | `alerts_screen.dart` | `videoHlsPreloadServiceProvider` |
| Delete `VideoHlsPreloadService` | `feed_providers.dart` | Old service + provider |

### Phase 4: Preserve pending opens
| Change | File | Impact |
|---|---|---|
| Filter `_pendingOpens` instead of clearing | `video_player_pool.dart` | All playback screens |

### Phase 5 (optional): Asymmetric cache window
| Change | File | Impact |
|---|---|---|
| Increase `count` in `preloadAhead` call | `full_screen_video_player.dart` | Cache warmth beyond pool |

---

## File Structure (after all phases)

```
lib/features/video_player/
├── core/
│   ├── video_playback_preload_service.dart   ← NEW
│   ├── video_source_resolver.dart
│   └── ...
├── presentation/
│   ├── controllers/
│   │   └── video_player_pool.dart            ← Phase 1, 4
│   ├── providers/
│   │   ├── global_video_player_pool_provider.dart
│   │   └── video_playback_preload_provider.dart  ← NEW
│   └── widgets/
│       └── full_screen_video_player.dart     ← Phase 2c

lib/core/cache/
│   └── hls_preload_coordinator.dart          ← Phase 2b (add removeFromQueue)

lib/features/feed/presentation/
│   ├── screens/feed_screen.dart              ← Phase 3 (remove _preloadFeedWindow)
│   └── providers/feed_providers.dart         ← Phase 3 (delete VideoHlsPreloadService)

lib/features/profile/presentation/widgets/   ← Phase 3 (migrate 5 grids)
lib/features/chat/presentation/screens/      ← Phase 3 (migrate chat_screen.dart)
lib/features/notifications/presentation/screens/    ← Phase 3 (migrate notifications_screen.dart)
```

---

## Dependencies

`VideoPlaybackPreloadService` depends on:
- `HlsPreloadCoordinator` (existing, + `removeFromQueue`)
- `FeedPlaybackResolver` (existing, for video ID → HLS URL resolution)
- `FeedVideo` model (existing)

---

## Success Criteria

- **DRY:** One preload service, one pool — all screens benefit automatically
- **No double-fetch:** Pool opens players for `current ± 2`; preload service warms cache for `current + 3` through `current + 6` (no overlap)
- **Rebuild-safe:** `preloadAhead` fires only on index changes, not on like/bookmark/comment rebuild cycles
- **Stale-safe:** Rapid scrolling drops preload tasks for videos behind the user
- **No regression** in bandwidth, memory, or playback smoothness
- **No `videoHlsPreloadServiceProvider` references remaining** after Phase 3

---

## Risk & Mitigation

| Risk | Mitigation |
|---|---|
| Per-slot `Future.delayed` not cancellable | `_assignGeneration` counter already handles this — stale futures are no-ops |
| `removeFromQueue` removes items that are actually in-flight | Method explicitly only touches `_queue`, not `_inFlight` |
| Profile grid preload per-cell fires on every rebuild | Same pattern retained but routed through new service; dedup in `HlsPreloadCoordinator` prevents duplicates |
| Chat `preloadResolvedUrls` removed | **Not removed** — kept in new service API |

---

## Verification Plan

### Unit Tests

> [!NOTE]
> There are currently **no existing tests** for `VideoPlayerPool` or `HlsPreloadCoordinator`.
> The following new test files should be created:

1. **`test/core/cache/hls_preload_coordinator_remove_queue_test.dart`**
   - Test `removeFromQueue` correctly removes matching URLs from `_queue`
   - Test `removeFromQueue` does not affect `_inFlight` tasks
   - Test empty set / no matches / partial matches
   - Run: `flutter test test/core/cache/hls_preload_coordinator_remove_queue_test.dart`

2. **`test/features/video_player/core/video_playback_preload_service_test.dart`**
   - Test `preloadAhead` skips indices within pool window
   - Test `preloadAhead` rebuild guard (same index → no-op)
   - Test `preloadByVideoIds` delegates correctly
   - Test `preloadResolvedUrls` delegates correctly
   - Test `_cancelBehind` removes correct URLs
   - Run: `flutter test test/features/video_player/core/video_playback_preload_service_test.dart`

### Manual Verification

> [!IMPORTANT]
> Manual testing should be done on a real device (or emulator with network throttling)
> to validate bandwidth and playback smoothness.

1. **Feed scroll test:**
   - Open the app → feed tab
   - Scroll through 10+ videos
   - Verify: no loading spinners on videos 3+ ahead (cache is warm)
   - Verify via debug logs: `[HlsPreloadCoordinator]` stats show `enqueued` increasing, `deduped` staying low
   - Verify: scrolling back to a previously-viewed video does not show a loading spinner (pool reuse)

2. **Rapid scroll test:**
   - On feed, rapidly fling-scroll through 20+ videos
   - Verify: app does not freeze or stutter
   - Verify via debug logs: `removeFromQueue` is trimming stale entries

3. **Profile grid test:**
   - Open a user profile with videos
   - Tap a video → full-screen player opens
   - Scroll through the profile videos
   - Verify: smooth playback, preload ahead is working

4. **Chat shared video test:**
   - Open a chat with shared videos
   - Tap a shared video → opens in full-screen
   - Verify: video plays without loading spinner
