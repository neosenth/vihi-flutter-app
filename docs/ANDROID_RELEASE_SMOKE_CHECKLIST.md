# Android Release Smoke Checklist

Use this checklist on a release build (`--release`) before Play Internal rollout.

## Build under test

- App version:
- Build number:
- Git commit:
- Environment (`APP_ENV`): production
- Device(s) + Android version:

## Pre-checks

- [ ] App launches and reaches splash/auth without crash.
- [ ] `flutter analyze` passes.
- [ ] `flutter test` passes.
- [ ] Notification permission prompt appears as expected (first-time install).
- [ ] Remote Config defaults are published or verified for app update policy keys.

## Core functionality

- [ ] Phone OTP login works.
- [ ] Google Sign-In works with configured `SERVER_CLIENT_ID`.
- [ ] Feed loads videos and scroll playback behaves correctly.
- [ ] Create post flow works (camera/gallery permissions, upload completion).
- [ ] Profile screen loads and edits persist.

## Update system

- [ ] Play Store release takes priority over Shorebird patching for the installed build.
- [ ] If Play reports a newer build, the app never offers a Shorebird patch for the older build.
- [ ] Required Play Store updates use the mandatory flow and cannot be deferred via "remind me later".
- [ ] If a Shorebird patch is downloaded on Android, tapping apply closes and relaunches the app automatically.
- [ ] If Android auto-relaunch scheduling fails, the app shows manual reopen copy instead of promising a restart.
- [ ] Once a newer mandatory Play build exists, Shorebird patching for the older release train is frozen.

## Chat and realtime

- [ ] Inbox loads and chat list updates.
- [ ] Open chat and send/receive message in real-time.
- [ ] App background/resume keeps chat stream healthy.

## Maps and location integrations

- [ ] Location permission request works.
- [ ] Map screen opens without API key errors.
- [ ] Share/send location in chat works.

## Push notifications (critical)

- [ ] FCM token gets registered after granting notification permission.
- [ ] Foreground notification shows local banner/notification.
- [ ] Background notification tap navigates to expected route.
- [ ] Terminated notification tap opens app and navigates correctly.
- [ ] Supported payloads route correctly:
  - [ ] `type=chat` with `userId`
  - [ ] `type=message` with `userId` or `sender_id`
  - [ ] `type=viewProfile|view_profile|profile` with `userId`

## Auth/logout edge checks

- [ ] Logout succeeds and returns to unauthenticated flow.
- [ ] Re-login works after logout.
- [ ] Notification behavior remains correct after re-login.

## Telemetry and diagnostics

- [ ] Analytics events visible in Firebase Analytics DebugView / near real-time stream.
- [ ] Crash reporting is enabled for release and non-fatal errors are visible.

## Go/No-Go

- [ ] No critical/high severity issues remain.
- [ ] Any medium issues have documented mitigation/owner.
- [ ] Build approved for Play Internal rollout.
