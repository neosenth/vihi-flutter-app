# Feed video pause on overlay – centralized auto-detect plan

## Goal
Pause feed video when **any** overlay is pushed (Inbox, Settings, etc.) and resume from start when returning to feed, **without** adding pause logic at every overlay call site.

## Why call-site is brittle
- Every `context.push(AppRoutes.inbox)`, `context.push(AppRoutes.settings)`, etc. would need `ref.read(globalVideoPlayerPoolProvider).pauseAll()` before push.
- New overlay routes would be easy to forget.
- Logic is scattered across many files.

## Why root NavigatorObserver didn’t see Inbox push
- Logs showed **no** `didPush` when opening Inbox; only when closing we got `didPop`.
- With `StatefulShellRoute`, the overlay push may happen on the **shell** navigator (or a different stack), so the **root** navigator’s observer never sees that push.
- So we cannot rely only on the root observer for “any overlay opened”.

## Centralized approach: delegate listener + “top” path

### Idea
- **Single place**: In the router provider (where the shell is created), listen to `GoRouterDelegate` for route changes.
- Use the **leaf** route’s path from the delegate’s `currentConfiguration`, not just `uri.path`:
  - `currentConfiguration` is a `RouteMatchList` with a tree of matches (shell, then possibly imperative/overlay matches).
  - `config.lastOrNull` returns the **leaf** `RouteMatch` (drilling into `ShellRouteMatch`).
  - `leaf.matchedLocation` is the path of the **top** route (e.g. `/inbox` when Inbox is on top), even if the shell is still in the stack.
- When the **top path** changes:
  - to something **other than** `/feed` → `pauseAll()`.
  - **back to** `/feed` → `seekTo(0)` + `playCurrent()`.

### Why this auto-detects all overlays
- Any `context.push(...)` that changes the visible route will eventually update the delegate’s `currentConfiguration` and trigger `notifyListeners()`.
- We react in one listener and derive “top path” from the configuration; no need to touch overlay call sites.
- Overlay routes (Inbox, Settings, ViewProfile, Chat, etc.) are all covered by “top path ≠ /feed”.

### Caveat
- If go_router keeps the root delegate’s configuration to only the shell (and the shell’s stack is internal and not reflected in that configuration), then the “top path” might still be `/feed` when Inbox is open. In that case we need a fallback (see below).

### Implementation steps
1. **Top-path helper**  
   In `app_router.dart`, add a function or inline logic:
   - `final config = router.routerDelegate.currentConfiguration;`
   - `final top = config.lastOrNull;`
   - `final topPath = top?.matchedLocation ?? config.uri.path;`
   - Use `topPath` (normalized if needed, e.g. first segment) for “is feed visible” and pause/play.

2. **Delegate listener**  
   In the same router provider, keep the existing delegate listener but **drive it from the top path**:
   - On notify: compute `topPath` as above.
   - If `topPath != AppRoutes.feed` → `pauseAll()`.
   - If transition from non-feed to `AppRoutes.feed` → `seekTo(0)` + `playCurrent()`.
   - Track previous path to detect transitions.

3. **Revert call-site pause**  
   Remove `pauseAll()` (and any pool ref) from:
   - `InboxIconBadge`
   - `ProfileScreen` / `_ProfileContent` (settings button).

4. **Keep observer as backup**  
   Keep the root `NavigatorObserver` for `didPop` (seek+play when returning to feed) in case the delegate path updates on pop before the listener runs. No need to rely on observer for push.

5. **Fallback if top path never becomes /inbox**  
   If in practice the delegate’s configuration does not reflect the shell’s pushed overlay:
   - Option A: Rely on a **shell-scoped** observer if go_router ever exposes one for the shell navigator.
   - Option B: Introduce a single **overlay push helper** (e.g. `ref.read(overlayPushProvider)(context, route)`) used only for known overlay routes; implement pause once there and keep using it from Inbox, Settings, etc. (still one central place, but each overlay call site uses the helper instead of raw `context.push`).

## Files to change
- `lib/core/router/app_router.dart`: top-path from config, delegate listener uses it; remove call-site pause if moved here only.
- `lib/features/feed/presentation/widgets/inbox_icon_badge.dart`: remove pause + pool import.
- `lib/features/profile/presentation/screens/profile_screen.dart`: remove `onSettingsTap` pause and restore direct `context.push(AppRoutes.settings)` (and pool import if added).

## Summary
- **Primary**: Delegate listener + “top path” from `currentConfiguration.lastOrNull?.matchedLocation` so all overlay pushes are detected in one place.
- **Revert**: Call-site pause in Inbox and Settings.
- **Fallback**: If top path doesn’t update for shell pushes, use a single overlay-push helper or wait for shell observer support.
