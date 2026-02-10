# FCM Token Registration and Lifecycle – End-to-End Audit

## Executive summary

| Area | Status | Risk |
|------|--------|------|
| Token sent to backend when permission granted | **Not implemented** | Push notifications never received |
| Token sent on app start when already permitted | **Broken** (callback not set yet) | Token from cold start is dropped |
| Firebase token refresh → re-register | **Missing** | Stale token after refresh |
| Unregister device on logout | **Not implemented** | Next user can receive previous user’s pushes |
| Stored device ID for unregister | **Not present** | Cannot unregister even if we wanted to |

**Conclusion:** Token is never registered with the backend, and device is never unregistered on logout. Lifecycle is not properly managed.

---

## 1. Current flow (what exists today)

### 1.1 App startup and notification init

- **main.dart:** `await NotificationService().initialize()` runs before `runApp`.
- **NotificationService.initialize():**
  - Creates local notification channel, sets foreground options, background handler.
  - If permission already granted: calls `_messaging.getToken()` and then `onTokenRefresh?.call(token)`.
- **Problem:** When `initialize()` runs, `onTokenRefresh` is still **null** (it is set later in `VihiApp.initState()`). So any token obtained at cold start is **never** sent to the backend.

### 1.2 When user grants notification permission

- Permission flow (onboarding or settings) calls `NotificationService().requestPermissionAndRefreshToken()`.
- That method gets FCM token and calls `onTokenRefresh?.call(token)`.
- **app.dart:** `onTokenRefresh` is set to `(token) => ref.read(authRepositoryProvider).updateFcmToken(token)`.
- **auth_repository.updateFcmToken():** Contains a **TODO** and does **not** call any API. It just returns `AuthResult.success(null)`. So the token is **never** sent to the notification service.

### 1.3 Backend (notification service)

- **RegisterDevice:** Accepts `fcm_token`, `device_type`, `device_name`, `app_version`; uses auth (user ID from gateway). Upserts by `fcm_token` (ON CONFLICT), returns `device_id`.
- **UnregisterDevice:** Accepts `device_id` and uses auth; deletes that device for the current user.
- The Flutter app **never** calls `RegisterDevice` or `UnregisterDevice` (no notification client usage found).

### 1.4 Logout

- **Settings:** User taps Logout → `authRepository.logout()` then `authStateProvider.notifier.logout()`.
- **auth_repository.logout():** Calls user-service logout API, then `_storage.clearAll()`. Does **not** call notification service.
- **auth_state_provider.logout():** Clears storage and inbox cache. Does **not** call UnregisterDevice.
- **Result:** FCM token (if it had been registered) would remain in `user_devices` for that user. On a shared device, the next user could receive the previous user’s push notifications.

### 1.5 Token refresh (Firebase)

- Firebase can refresh the FCM token (e.g. after app reinstall or token expiry).
- The app does **not** listen to `FirebaseMessaging.instance.onTokenRefresh` (or equivalent). So when the token changes, we do not re-register with the backend.

---

## 2. Gaps (what’s missing)

1. **RegisterDevice not called**
   - `updateFcmToken` is a stub. It must call notification service `RegisterDevice` with:
     - `fcm_token`, `device_type` (e.g. Android/iOS), `device_name`, `app_version`.
   - Only call when user is **logged in** (backend will 401 otherwise).

2. **Cold-start token dropped**
   - Token obtained in `initialize()` is sent to `onTokenRefresh` before the app sets the callback. Need a **pending token**: store token in NotificationService when received in `initialize()` if callback is null; when app sets the callback (e.g. via a dedicated setter), call callback with pending token and clear it.

3. **No device ID stored**
   - Backend returns `device_id` from `RegisterDevice`. We need to **store** it (e.g. in secure storage) so that on logout we can call `UnregisterDevice(device_id)`.

4. **UnregisterDevice not called on logout**
   - Before clearing auth storage, we must:
     - Read `user_id` and stored `device_id`.
     - Call notification service `UnregisterDevice(device_id)` (with current auth so the request is authorized).
     - Then proceed with user-service logout and `clearAll()`.
   - `clearAll()` will remove the stored `device_id` as well (if stored in the same storage).

5. **No listener for Firebase token refresh**
   - In `NotificationService.initialize()`, add a listener for token refresh (e.g. `onTokenRefresh` stream if available in firebase_messaging) and call the same callback so the new token is re-registered.

6. **Register only when logged in**
   - In the token callback (or in `updateFcmToken`): if there is no `userId` / access token, skip calling `RegisterDevice` (or backend will reject). So token is only sent when the user is authenticated.

---

## 3. Recommended implementation outline

### 3.1 Notification service client in Flutter

- Use generated client from `vihi_api` (e.g. `NotificationServiceClient` from notification/v1) with the same `Transport` used for other authenticated calls (so gateway sets X-User-ID).
- If the Dart package does not yet export notification client, add notification service to the codegen and use the same pattern as `ChatServiceClient` / `UserServiceClient`.

### 3.2 Auth storage

- Add a key for **notification device ID** (e.g. `notification_device_id`).
- `clearAll()` already wipes all keys, so device ID will be cleared on logout.

### 3.3 Token registration (auth_repository or dedicated service)

- **updateFcmToken(token):**
  - Read `userId` from storage; if null, return (not logged in).
  - Build `RegisterDeviceRequest` (fcm_token, device_type from Platform, device_name, app_version).
  - Call `NotificationServiceClient(_transport).registerDevice(...)`.
  - On success, store returned `device_id` in auth storage.

### 3.4 Pending token in NotificationService

- Add `_pendingToken` (nullable String).
- In `initialize()`: when we get a token and `onTokenRefresh == null`, set `_pendingToken = token`.
- Expose a method e.g. `setTokenRefreshCallback(void Function(String) callback)`:
  - Set the callback.
  - If `_pendingToken != null`, call `callback(_pendingToken)` and set `_pendingToken = null`.
- In **app.dart**, call `setTokenRefreshCallback` instead of assigning `onTokenRefresh` directly, so the cold-start token is sent once the app is ready.

### 3.5 Logout

- In **auth_repository.logout()** (before clearing storage):
  - Read `userId` and `notification_device_id` from storage.
  - If both are present, call `NotificationServiceClient(_transport).unregisterDevice(UnregisterDeviceRequest(deviceId: device_id))`. Ignore errors (e.g. 404) to avoid blocking logout.
  - Then call user-service logout and `clearAll()` as today.

### 3.6 Firebase token refresh

- In **NotificationService.initialize()**, after setting up other listeners, add:
  - `FirebaseMessaging.instance.onTokenRefresh.listen((token) => onTokenRefresh?.call(token));` (or the equivalent API in the current firebase_messaging version).
- So whenever Firebase issues a new token, we re-register (and store the new device_id if the backend returns it for the same logical device).

### 3.7 When to register

- **On token callback** (from permission grant, cold-start pending, or Firebase refresh): call `updateFcmToken(token)` which checks logged-in and then calls `RegisterDevice` and stores `device_id`.
- **After login:** Optionally, after successful login (and if notification permission is already granted), call `requestPermissionAndRefreshToken()` or trigger a token refresh so we register the device for the newly logged-in user. (Alternatively, the next time the token callback runs we will register.)

---

## 4. Flow diagram (target state)

```
┌─────────────────────────────────────────────────────────────────────────┐
│ App start (main)                                                         │
│   NotificationService.initialize()                                       │
│   - getToken() → if permission granted, token T1                         │
│   - onTokenRefresh null → _pendingToken = T1                             │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ VihiApp.initState()                                                      │
│   setTokenRefreshCallback(cb)                                            │
│   - cb(_pendingToken) if _pendingToken != null  → updateFcmToken(T1)     │
│   - _pendingToken = null                                                 │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ updateFcmToken(T1)                                                       │
│   if userId == null return                                               │
│   NotificationServiceClient.RegisterDevice(T1, deviceType, ...)         │
│   storage.setNotificationDeviceId(response.deviceId)                      │
└─────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────┐
│ User grants notification (later)                                          │
│   requestPermissionAndRefreshToken() → getToken() → onTokenRefresh(T2)    │
│   updateFcmToken(T2) → RegisterDevice (upsert by token) → new device_id   │
└─────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────┐
│ User taps Logout                                                         │
│   auth_repository.logout()                                               │
│     1. deviceId = storage.getNotificationDeviceId()                      │
│     2. userId = storage.getUserId()                                      │
│     3. if both: UnregisterDevice(deviceId)  [then clearAll]               │
│     4. userService.logout(); storage.clearAll()                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Security and privacy

- **Token in logs:** Ensure FCM token and device_id are never logged (already avoided in auth_repository TODO comment).
- **Unregister on logout:** Prevents the next user on the same device from receiving the previous user’s notifications.
- **Register only when logged in:** Avoids associating tokens with “no user”; backend can reject unauthenticated RegisterDevice anyway.

---

## 6. Files to touch (implementation)

| File | Change |
|------|--------|
| `lib/core/storage/auth_storage.dart` | Add `notification_device_id` key, getter, setter. |
| `lib/features/auth/data/repositories/auth_repository.dart` | Implement `updateFcmToken` with NotificationServiceClient.RegisterDevice; store device_id. In `logout()`, call UnregisterDevice before clearAll. |
| `lib/core/services/notification_service.dart` | Add `_pendingToken`; in `initialize()` set it when token received and callback is null; add `setTokenRefreshCallback` and call callback with pending token. Add Firebase token-refresh listener. |
| `lib/app.dart` | Use `setTokenRefreshCallback` instead of assigning `onTokenRefresh` directly. |
| `pubspec.yaml` / vihi_api | Ensure notification client is available (notification/v1 in vihi-gen-dart). |

If the Dart API package does not yet include the notification client, the notification service must be added to the codegen so the app can call RegisterDevice and UnregisterDevice.
