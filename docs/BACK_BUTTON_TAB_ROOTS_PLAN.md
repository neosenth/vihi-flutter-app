# Back Button on Tab Roots – Plan and Fix

## Problem
- **Expected:** From Discover / Alerts / Profile, back → go to Feed. From Feed, back → snackbar “tap again to exit”, second back within 2s → exit app.
- **Actual:** Back on tab roots was not following this behavior (path detection was wrong).

## Root cause (from research)

1. **`goBranch()` does not change the URI**  
   With `StatefulShellRoute.indexedStack`, tapping a tab calls `navigationShell.goBranch(index)`. That only changes which branch is visible; **`state.uri.path` is not updated** and can stay e.g. `/feed`. So any logic that reads “current path” from `router.routerDelegate.currentConfiguration.uri.path` or from `state.uri.path` in the shell builder will still see the initial path (e.g. `/feed`) after switching tabs.

2. **Shell builder is the right place, but path must come from `currentIndex`**  
   The shell builder runs when the shell is built/updated and has `navigationShell.currentIndex`. The correct “current tab path” is the path that corresponds to that index (e.g. index 0 → `/feed`, 1 → `/search`, 2 → `/notifications`, 3 → `/profile`).

3. **PopScope on root with go_router**  
   Community reports (e.g. Flutter issue #140869, #171345) say PopScope/WillPopScope do not reliably run for the **system** back button on root-level routes with go_router. So relying only on a PopScope in the shell can be flaky; the BackButtonDispatcher path must be correct.

4. **Android predictive back**  
   With `android:enableOnBackInvokedCallback="true"` (which you have), back goes through the framework; the custom `BackButtonDispatcher` is still used. The main fix is making the dispatcher use the correct path (from `currentIndex`), not from the URI.

## Fix applied in code

### 1. Path from `currentIndex` in shell builder (critical)
**File:** `lib/core/router/app_router.dart`  
**Change:** In `StatefulShellRoute.indexedStack` builder, stop using `state.uri.path` for `ShellPathHolder.currentPath`. Instead set it from the active branch index:

- Branch 0 → `/feed`
- Branch 1 → `/search`
- Branch 2 → `/notifications`
- Branch 3 → `/profile`

So whenever the shell is built, `ShellPathHolder.currentPath` reflects the **visible** tab, even when the user switched tabs via `goBranch()` (which does not update the URI).

### 2. Dispatcher uses `ShellPathHolder.currentPath`
**File:** `lib/core/router/app_back_button_dispatcher.dart`  
**Already in place:** When at root (`nav.canPop() == false`), the dispatcher uses `ShellPathHolder.currentPath` first, then falls back to config/URI. So it now gets the correct tab path from the shell builder (which uses `currentIndex`).

### 3. Shell path holder
**File:** `lib/core/router/shell_path_holder.dart`  
**Already in place:** Holds `currentPath` set by the shell builder and read by the back dispatcher.

## Android predictive back: dispatcher not called

With `android:enableOnBackInvokedCallback="true"`, Android 14+ uses `OnBackInvokedCallback`. In practice the **Activity** callback can run and the Flutter **BackButtonDispatcher.didPopRoute()** is never called (no `[Back] didPopRoute called` in logs). So custom logic in the dispatcher does not run on some devices.

**Fix applied:** Wrap the shell in **PopScope** (`_ShellBackHandler` in `app_router.dart`): `canPop: false` and `onPopInvokedWithResult` implement the same behavior (feed → double-tap exit, other tab roots → `context.go('/feed')`). When the framework receives the back event, PopScope’s callback runs even when the dispatcher does not. Debug logs: `[Shell PopScope] onPopInvokedWithResult ...` and `[Shell PopScope] feed: first tap -> snackbar` / `"$path" -> go(/feed)`.

If you see `[Shell PopScope]` logs but behavior is still wrong, the path (from `ShellPathHolder.currentPath`) may be wrong. If you never see `[Shell PopScope]` on back press, the back event is not reaching the shell route (e.g. another route is on top, or the engine is not giving the event to this navigator).

**Fix that works:** Set **`android:enableOnBackInvokedCallback="false"`** in `AndroidManifest.xml` (application tag). With this disabled, the system uses the legacy back path and delivers the back key to Flutter, so `BackButtonDispatcher.didPopRoute()` and/or the shell `PopScope` receive the event and tab-root behavior (go to feed / double-tap exit) works. Trade-off: you lose the Android 14 predictive back gesture animation.

## If it still fails – optional next steps

1. **Update path from each tab screen**  
   In `FeedScreen`, `DiscoverScreen`, `AlertsScreen`, `ProfileScreen` (e.g. in `build` or `initState`), set:
   - `ShellPathHolder.currentPath = AppRoutes.feed` (and `/search`, `/notifications`, `/profile` respectively).  
   This guarantees the path is correct even if the shell builder is not re-run on every tab switch.

2. **PopScope wrapper as secondary handler**  
   Wrap the shell’s Scaffold in a `PopScope(canPop: false, onPopInvokedWithResult: ...)` that:
   - Reads path from `ShellPathHolder.currentPath` or `GoRouter.of(context).routerDelegate.currentConfiguration.uri.path`.
   - If feed: show snackbar and set a “second back within 2s → exit” timer; if already within 2s, call `SystemNavigator.pop()`.
   - If search/notifications/profile: call `context.go(AppRoutes.feed)`.  
   This gives a second chance on devices where the dispatcher might not run first.

3. **Verify dispatcher is used**  
   Ensure `MaterialApp.router(..., backButtonDispatcher: _backDispatcher)` is still set and that no other code overrides back (e.g. another `BackButtonDispatcher` or Android-specific handling that bypasses it).

4. **Log path in dispatcher**  
   Temporarily `debugPrint` the path used when at root and when handling back. Confirm it shows `/search` when on Discover, etc., so you can see if the problem is path vs. dispatcher not being called.

## Summary
- **Cause:** Path was taken from URI/config, but `goBranch()` does not update the URI; only `currentIndex` changes.
- **Fix:** Set `ShellPathHolder.currentPath` from `navigationShell.currentIndex` in the shell builder (using a fixed list of tab paths). Dispatcher already uses `ShellPathHolder.currentPath` when at root.
- **Optional:** Have each tab screen set the path on build, and/or add a PopScope shell wrapper as a fallback.
