# Notification → Deep Linking Design

## Goal
When the user taps a notification (e.g. "Someone messaged you"), the app should open directly to the relevant screen (e.g. chat with that user).

## Current state
- **Chat route:** `/chat` with `state.extra` (userName, userAvatar). Not deep-linkable by URL alone.
- **NotificationService:** Has `onMessageOpenedApp` and `getInitialMessage()` with TODOs; no navigation yet. No access to GoRouter at init time.

## Design

### 1. Deep-linkable routes (path or query params)

| Screen   | Current      | Deep-linkable pattern     | Params / usage                    |
|----------|-------------|----------------------------|-----------------------------------|
| Chat     | `/chat` + extra | `/chat/:userId` or `/chat?userId=xyz` | `userId` (required); optional `userName`, `userAvatar` in query for display |
| View profile | `/viewProfile` + extra | `/viewProfile/:userId` or `?userId=xyz` | Same idea for "view this user" |
| (Future) Post / gig / alert | - | `/feed`, `/feed/post/:id`, etc. | As you add more notification types |

**Recommendation:** Use **path params** for primary identifier so URLs are clean and shareable, e.g.:
- `/chat/:userId` → open chat with user
- `/viewProfile/:userId` → view user profile

Backend FCM **data** payload should include at least:
- `type`: `"chat"` | `"viewProfile"` | `"post"` | etc.
- `userId` (and/or `chatId` for chat)
- Optionally `userName`, `userAvatar` for chat so the app can show the screen before fetching full user details.

### 2. Notification payload contract (backend)

Backend should send FCM **data** (not only notification title/body) so the app can route without opening the notification body. Example for chat:

```json
{
  "data": {
    "type": "chat",
    "userId": "user-uuid-here",
    "userName": "John",
    "userAvatar": "https://..."
  }
}
```

- **type** – determines which screen to open.
- **userId** – required for chat and viewProfile.
- **userName**, **userAvatar** – optional; if present, app can open chat immediately without an extra API call.

### 3. App-side: route definitions

- Add a **path pattern** that accepts params, e.g. `/chat/:userId`.
- In the route’s `pageBuilder`, read `state.pathParameters['userId']` (and optionally `state.uri.queryParameters` for display names).
- Resolve user (and avatar/name) from API/cache if not in query; then build `ChatScreen(userId: ..., userName: ..., userAvatar: ...)`.

Keep existing `/chat` with `extra` for in-app navigation (e.g. from inbox) so both “navigate with extra” and “open via URL” work.

### 4. App-side: notification → navigation

- **NotificationService** cannot use `BuildContext` or Riverpod `ref` during `initialize()`. So:
  1. **Store** the initial message (from `getInitialMessage()`) and any “tap” from `onMessageOpenedApp` in the service.
  2. **Register a handler** once the app has a GoRouter (e.g. in `VihiApp` or a wrapper that has `ref`): e.g. `NotificationService.setNavigationHandler(router, (RemoteMessage message) => _navigateFromNotification(router, message))`.
  3. In that handler:
     - Read `message.data` (`type`, `userId`, etc.).
     - Build path (and optional `extra`) for GoRouter, e.g. `/chat/${message.data['userId']}` and optionally pass name/avatar via `extra` or query.
     - Call `router.go(uri)` or `router.go(path, extra: ...)` (depending on how you integrate path params with `extra`).
  4. For **initial message** (app opened from terminated state): when you call `setNavigationHandler`, also check a “pending initial message” in the service and, if present, run the same navigation logic once, then clear it (e.g. in a post-frame callback so the shell is ready).

### 5. Implementation checklist

- [x] **Routes:** `/chat/:userId` and `/chat` (with extra) both exist. `/viewProfile/:userId` and `/viewProfile` both exist.
- [x] **AppRoutes:** `chatWithUser(userId)`, `viewProfileWithUser(userId)` and path constants added.
- [x] **NotificationService:** Stores `_pendingInitialMessage` from `getInitialMessage()`, exposes `setNavigationHandler(void Function(RemoteMessage) onTap)`, handles initial + `FirebaseMessaging.onMessageOpenedApp.listen`.
- [x] **VihiApp:** Registers handler in post-frame callback; `_navigateFromNotification()` builds path from `message.data` (type, userId, userName, userAvatar) and calls `router.go(path)` for `chat` and `viewProfile`.
- [ ] **Backend:** Send FCM **data** payload with `type` (`"chat"` | `"viewProfile"`), `userId`, and for chat optionally `userName`, `userAvatar`.
- [ ] **Optional:** When showing local notifications (foreground), pass `message.data` as payload and handle tap via Flutter local notifications `onSelectNotification` to run the same navigation.

### 6. Optional: same for viewProfile and others

- `/viewProfile/:userId` for “view this user’s profile” from a notification.
- Use the same `message.data` contract and a `type` like `"viewProfile"` so the handler can build `/viewProfile/$userId` and call `router.go(...)`.

### 7. Video share links (App Links / Universal Links)

**Domain:** `vihi.neosenth.com`. Canonical share URL: `https://vihi.neosenth.com/v/{videoId}`.

- **In-app route:** `/v/:videoId` → [SharedVideoScreen](lib/features/feed/presentation/screens/shared_video_screen.dart) (single-video full-screen player). Use `AppRoutes.videoShareWith(videoId)` to build the path.
- **App Links (open in app when installed):** Configure the same host and path so that when the user taps `https://vihi.neosenth.com/v/{videoId}` in a browser or another app, the OS opens the ViHi app to that video.
  - **Android:** Add an intent filter in `AndroidManifest.xml` for `https://vihi.neosenth.com/v/*` (pathPrefix `/v/`).
  - **iOS:** Add Associated Domains entitlement for `applinks:vihi.neosenth.com` and host the `apple-app-site-association` file on `vihi.neosenth.com/.well-known/apple-app-site-association` (or `apple-app-site-association` at root) with a path like `"/v/*"` for the app’s team ID and bundle ID.
- **Unauthenticated users:** Currently the app redirects unauthenticated users to splash. To allow opening shared videos without login (for public videos), add an exception in the router redirect for paths matching `/v/:videoId` so unauthenticated users can land on SharedVideoScreen; the backend already enforces visibility (public vs private) for playback.

---

Summary: make chat (and later viewProfile, post, etc.) deep-linkable via path params, define a small FCM data contract, and connect NotificationService to GoRouter with a handler registered once the app has the router. Video share links use `vihi.neosenth.com/v/:videoId` and require App Links configuration on Android and iOS to open the app from the share URL.
