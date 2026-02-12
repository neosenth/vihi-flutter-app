# Profile Video Playback – Why Reopening Is Slow

## Summary

Reopening the profile full-screen video player felt slow because **the entire playback stack was recreated every time**: a new `VideoPlayerPool` (11 media_kit `Player` + 11 `VideoOutput` surfaces) was created, then media was opened and buffered from scratch. **Pool reuse is now the standard**: pass `reusePool` from a scoped provider so the same pool is reused when reopening.

---

## What the logs show

### When you **close** the player (back to profile)

- **11× `VideoOutputManager.dispose`** – all 11 players/surfaces are torn down.
- **11× `onSurfaceCleanup`** – native surfaces released.
- **`PlayerBase::stop()`** – audio tracks stopped (e.g. “320064 frames delivered” = had been playing).
- Then: `[Shell] builder: currentPath=/profile` – back on profile.

### When you **open** the player again

- **11× `VideoOutputManager.create`** – 11 new native video outputs (new handles).
- **Relayout** – full-screen player layout.
- **Multiple `PlayerBase::PlayerBase()` / `TrackPlayerBase::TrackPlayerBase()`** – new Android `PlayerBase`/audio pipeline per media_kit `Player`.
- **`AudioTrack(27356): createTrack_l(0): AUDIO_OUTPUT_FLAG_FAST successful`** – new `AudioTrack` per player.
- **`VideoOutputManager.setSurfaceSize` / `onSurfaceAvailable`** – surfaces attached; then playback can start after **`player.open(Media(url))`** and buffering.

So on every open we:

1. Create 11 new `Player` + 11 new `VideoController` (and 11 `Video` widgets).
2. Create 11 new native `VideoOutput` + 11 new `PlayerBase`/`AudioTrack`.
3. Call `player.open(Media(url))` for the current slot and wait for open + buffer.

That full path is what makes reopening slow, not the URL resolution (which we already fixed with cache prefill).

---

## Root cause (code, before pool reuse)

- **`FullScreenVideoPlayer`** (in `lib/features/video_player/`) used to create **`VideoPlayerPool`** in `initState()` and dispose it in `dispose()`.
- The player screen is a **new route**; when you pop, the widget was disposed and the pool (and all 11 players) were disposed.
- When you pushed the player again, a **new** pool was created → 11 new players → **new** `player.open()` and buffer.

The bottleneck was **media_kit**: creating 11 players and opening media on the current one.

---

## What is already fast

- **Playback URL** – First emission is prefilled from `FeedPlaybackCache`, so the list with `hlsUrl` is available quickly; no extra delay from a second stream emission.
- **Data** – `userFeedVideosProvider` and list/resolved providers are not the main cost once cache prefill is in place.

---

## What would make reopening “instant”

1. **Reuse the same `FeedPlayerPool` (and its players) when reopening**
   - Keep the pool in a **provider** keyed by `userId`, so it survives when the player route is popped.
   - When entering the player again, use this **existing** pool instead of creating a new one.
   - The current slot may still have the same media open → only **resume (e.g. `play()`)** instead of creating 11 players and calling `open()` again.
   - **Requires**: a `profileVideoPlayerPoolProvider(userId)` (or similar), and `FullScreenVideoPlayer` (or profile screen) to accept/use an optional “reuse” pool and not dispose it when the route pops. The profile grid (or parent) should keep the provider alive so the pool is not disposed when the player is closed.

2. **Lazy pool (fewer players up front)**
   - Create only 1–3 players initially and create more on scroll. Reduces upfront cost but does not by itself make “reopen” instant; it helps first open.

3. **Pre-warm before navigation**
   - When the user taps a video in the grid, call `player.open(Media(url))` (or start loading) in a background player **before** pushing the player route. When the route opens, attach that already-loading player to the UI. Reopen would still need pool reuse to be instant.

---

## Implementation

- **Profile:** `profileVideoPlayerPoolProvider(userId)` holds one `VideoPlayerPool` per user. The profile grid watches it so the pool stays alive when the player is popped. The profile video player screen passes `reusePool: ref.watch(profileVideoPlayerPoolProvider(userId))`.
- **Feed:** `feedVideoPlayerPoolProvider` holds a single `VideoPlayerPool` for the feed; the feed screen passes `reusePool: ref.watch(feedVideoPlayerPoolProvider)`.

The video player lives in **`lib/features/video_player/`** (`VideoPlayerPool`, `FullScreenVideoPlayer`, `VideoPlayerPage`, `VideoActionsColumn`, `VideoScrubber`, `VideoCommentsBottomSheet`) and imports `FeedVideo` from the feed feature.
