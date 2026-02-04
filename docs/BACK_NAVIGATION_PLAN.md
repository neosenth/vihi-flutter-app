# Back Navigation Behavior – Plan

## Goal

1. **On non-feed tabs (search, alerts, profile)** when the user is on the **root** of that tab: back action should navigate to **feed/home** (not pop or exit).
2. **On feed** when the user is on the **root** (FeedScreen): first back shows a toast **"Tap again to Exit"**; if the user taps back again within a **short timeout** (e.g. **2 seconds**), the app exits. Otherwise the "tap again" state resets.
3. **On any pushed screen** (e.g. viewProfile, inbox, settings, chat): back behaves **normally** (pops the current route).

---

## Current Structure

- **StatefulShellRoute.indexedStack** with 4 branches: feed (0), search (1), alerts (2), profile (3).
- Each branch has a **root** route (e.g. `/feed` → FeedScreen, `/search` → UserSearchScreen, `/alerts` → AlertsScreen, `/profile` → ProfileScreenOwn) and **nested** routes (e.g. `/viewProfile/:userId`, `/inbox`, `/settings`).
- When the user is on a nested route, the **top** of that branch’s stack is the pushed screen; back should pop it.

So we only intercept back when the **current route is exactly** the branch root: `/feed`, `/search`, `/alerts`, `/profile`.

---

## Approach

Use **PopScope** to intercept back only on the **root** screens of each branch:

| Screen (root of branch) | Back behavior |
|-------------------------|---------------|
| FeedScreen (`/feed`)   | Intercept: show toast "Tap again to Exit"; if second back within timeout → exit app. |
| UserSearchScreen (`/search`) | Intercept: `context.go(AppRoutes.feed)` (and shell switches to feed). |
| AlertsScreen (`/alerts`)    | Intercept: `context.go(AppRoutes.feed)`. |
| ProfileScreenOwn (`/profile`) | Intercept: `context.go(AppRoutes.feed)`. |
| Any pushed screen (viewProfile, inbox, settings, etc.) | No intercept: default pop. |

- **Feed**: Wrap FeedScreen in a widget that uses `PopScope(canPop: false, onPopInvokedWithResult: ...)` and holds state: last back time. First back → show toast (e.g. `AppSnackbar.show(context, message: context.l10n.tapAgainToExit)`), set last back time. Second back within timeout → call `SystemNavigator.pop()` (or equivalent) to exit. After timeout, clear last back time so the next back is again "first back".
- **Other roots**: Wrap UserSearchScreen, AlertsScreen, ProfileScreenOwn in a widget that uses `PopScope(canPop: false, onPopInvokedWithResult: ...)` and calls `context.go(AppRoutes.feed)`.

No change to pushed screens: they are not wrapped, so back pops as usual.

---

## Implementation Steps

1. **L10n**  
   Add a key for the exit toast, e.g. `tapAgainToExit`: "Tap again to Exit" (and Hindi in `app_hi.arb`). Run `flutter gen-l10n`.

2. **Shared wrappers**  
   Create two widgets (e.g. under `lib/shared/widgets/` or `lib/core/router/`):
   - **BackToExitWrapper**  
     - Takes `child` (the root screen widget).  
     - State: `DateTime? _lastBackTime`.  
     - Uses `PopScope(canPop: false, onPopInvokedWithResult: (didPop, result) { ... })`.  
     - On back: if `_lastBackTime == null` or `now - _lastBackTime > 2 seconds` → set `_lastBackTime = now`, show `AppSnackbar.show(context, message: context.l10n.tapAgainToExit)` (or similar).  
     - Else (second back within 2s) → `SystemNavigator.pop()` (from `package:flutter/services.dart`).  
     - Optionally start a timer to clear `_lastBackTime` after 2s so the next back is again "first back".
   - **BackToFeedWrapper**  
     - Takes `child`.  
     - Uses `PopScope(canPop: false, onPopInvokedWithResult: ...)` and calls `context.go(AppRoutes.feed)`.

3. **Router**  
   In `app_router.dart`, wrap only the **root** route builders:
   - Feed branch root: `BackToExitWrapper(child: const FeedScreen())`.
   - Search branch root: `BackToFeedWrapper(child: const UserSearchScreen())`.
   - Alerts branch root: `BackToFeedWrapper(child: const AlertsScreen())`.
   - Profile branch root: `BackToFeedWrapper(child: const ProfileScreenOwn())`.  
   Do **not** wrap nested routes (InboxScreen, ProfileScreenViewer, ProfileScreen, etc.); they keep default pop.

4. **Timeout**  
   Use a **2 second** window for "tap again to exit" (configurable constant if desired). Clear "pending exit" after 2s so the next back shows the toast again.

5. **Exit**  
   Use `import 'package:flutter/services.dart'; SystemNavigator.pop();` so the app closes in a platform-appropriate way.

---

## Edge Cases

- **Feed + nested route**: When user is on e.g. InboxScreen (nested under feed), the top widget is InboxScreen; it is not wrapped, so back pops InboxScreen. Correct.
- **Search + viewProfile**: Top is ProfileScreenViewer; back pops to UserSearchScreen. Correct.
- **Timer**: Clearing `_lastBackTime` after 2s avoids the user having to wait forever for "first back" again; use a `Timer` or similar in BackToExitWrapper and cancel it in `dispose`.

---

## Files to Touch

| File | Change |
|------|--------|
| `lib/l10n/app_en.arb`, `lib/l10n/app_hi.arb` | Add `tapAgainToExit`. |
| New: `lib/shared/widgets/back_to_exit_wrapper.dart` (or under `core/router/`) | BackToExitWrapper (PopScope + state + toast + SystemNavigator.pop). |
| New: `lib/shared/widgets/back_to_feed_wrapper.dart` | BackToFeedWrapper (PopScope + context.go(AppRoutes.feed)). |
| `lib/core/router/app_router.dart` | Wrap FeedScreen in BackToExitWrapper; UserSearchScreen, AlertsScreen, ProfileScreenOwn in BackToFeedWrapper. |

After implementation, run `flutter gen-l10n` and `flutter analyze`.
