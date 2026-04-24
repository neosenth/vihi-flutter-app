# ViHi Flutter App – Developer Guide

This guide helps developers onboard, understand the codebase, and follow existing patterns when adding or changing features.

---

## 1. Overview

- **App**: ViHi – short video social app with ConnectRPC backend.
- **Stack**: Flutter 3.10+, Riverpod 3 (state), GoRouter (navigation), ConnectRPC + generated `vihi_api` (API).
- **Locales**: Region-aware India locales such as English (`app_en_IN.arb`) and Hindi (`app_hi_IN.arb`); all user-facing text uses l10n.

---

## 2. Project structure

```
lib/
├── app.dart                 # Root widget, theme, router, l10n delegates, notification handler
├── main.dart                # Entry, ProviderScope, dotenv
├── core/                    # App-wide config, constants, network, router, theme
│   ├── config/              # Environment (dev/staging/prod), API base URL
│   ├── constants/           # app_animations, app_colors, app_spacing, app_typography
│   ├── l10n/                # locale_provider (locale selection)
│   ├── network/             # api_client (Transport), auth_interceptor, token_refresh_service
│   ├── router/              # app_router.dart (GoRouter), app_routes.dart (path constants)
│   ├── services/            # notification_service, google_maps_location_service
│   ├── storage/             # auth_storage (secure tokens, user profile)
│   └── theme/               # app_theme.dart (light theme)
├── features/                # Feature modules (feature-first)
│   ├── auth/                # Splash, language, phone, OTP
│   ├── onboarding/          # Name, DOB, profile picture, permissions
│   ├── feed/                # Feed screen
│   ├── search/              # User search
│   ├── alerts/              # Alerts screen
│   ├── profile/             # Own profile, viewer, settings, edit, gig/quote history, blocked
│   ├── chat/                # Inbox, chat, confirm hiring, dialogs
│   └── create_post/         # Add/edit post, new gig post, video/audio pickers
├── l10n/                    # app_en_IN.arb, app_hi_IN.arb, generated app_localizations*.dart
└── shared/                  # Cross-feature widgets and providers
    ├── providers/           # auth_state_provider
    └── widgets/            # bottom_nav_bar, app_snackbar, dialogs/, permission/
```

**Conventions:**

- **Feature-first**: Each feature can have `data/` (repositories), `domain/` (entities), `presentation/` (screens, widgets, providers). Not every feature has all layers.
- **Core**: No feature-specific logic; only config, constants, network, router, theme, services, storage.
- **Shared**: Reusable UI (dialogs, bottom sheet, permission flow, snackbar, bottom nav) and app-wide providers (e.g. auth state).

---

## 3. Getting started

### Prerequisites

- Flutter SDK `^3.10.1`
- Xcode (iOS), Android Studio (Android), CocoaPods (`brew install cocoapods`)
- Access to private Git repo for `vihi_api` (see README for `.netrc`)

### Setup

```bash
cd vihi-flutter-app
flutter pub get
# Optional: dart run build_runner build --delete-conflicting-outputs
```

### Environment

- Copy `.env.example` to `.env` and set variables.
- `APP_ENV`: `development` | `staging` | `production` (release defaults to production if not provided).
- Optional: `API_BASE_URL`, `SHARE_LINK_BASE_URL` (must be `https` for release).
- `ENFORCE_RELEASE_CHECKS=true` enables fail-fast validation for critical integrations (maps key, auth client id).

### Run

```bash
flutter run -d <device_id>
flutter devices
flutter analyze
flutter test
```

### Generate l10n

After editing region-aware ARB files such as `lib/l10n/app_en_IN.arb` or `app_hi_IN.arb`:

```bash
flutter gen-l10n
```

---

## 4. Routing and navigation

- **Router**: GoRouter in `lib/core/router/app_router.dart`; routes are defined there and path constants live in `lib/core/router/app_routes.dart`.
- **Usage**: Prefer `context.go(...)` for replacing the stack and `context.push(...)` for stacking. Use `AppRoutes` so paths stay consistent.

**Path constants (`AppRoutes`):**

- Auth: `splash`, `language`, `phone`, `otp`
- Onboarding: `onboardingName`, `onboardingDob`, `onboardingProfile`, `onboardingPermissions`
- Main tabs: `feed`, `search`, `alerts`, `profile` (shell uses `StatefulShellRoute.indexedStack`)
- Profile: `settings`, `viewProfile`, `viewProfilePath` (`/viewProfile/:userId`), `viewProfileWithUser(userId)`, `editProfile`, `gigHistory`, `quoteHistory`, `blockedAccounts`
- Chat: `chat`, `chatPath` (`/chat/:userId`), `chatWithUser(userId)`, `inbox`, `confirmHiring`
- Create post: `addPost`, `editPost`, `newGigPost`

**Adding a new route:**

1. Add the path constant (and optional helper like `viewProfileWithUser`) in `app_routes.dart`.
2. In `app_router.dart`, add a `GoRoute` (or nest under an existing branch). Use `buildSlideTransition` for full-screen routes that should slide in from the right.
3. Navigate with `context.push(AppRoutes.yourRoute)` or `context.go(AppRoutes.yourRoute)`.

---

## 5. State management (Riverpod)

- **Riverpod 3** is used; no code generation (no `riverpod_generator`).
- **Providers**: Defined in feature `presentation/providers/` or in `shared/providers/` when app-wide (e.g. `authStateProvider`).
- **Reading state**: `ref.watch(provider)` in `build` for reactive UI; `ref.read(provider)` for one-off or in callbacks.
- **Auth**: `authStateProvider` (AsyncValue<AuthState>) and `authStateProvider.notifier` for login/logout/update profile. Router listens to auth and redirects (e.g. unauthenticated → splash).

When adding a new feature that needs server state, consider an `AsyncNotifier` or `Notifier` plus a repository injected via `Provider`.

---

## 6. Localization (l10n)

- **Template**: `lib/l10n/app_en_IN.arb`; Hindi: `lib/l10n/app_hi_IN.arb`. Generated code in `lib/l10n/` (do not edit by hand). Base-language ARB files such as `app_en.arb` are kept only as Flutter fallback mirrors; app storage/API locale values must use canonical tags like `en-IN` and `hi-IN`.
- **Usage**: Use the `context.l10n` extension from `app.dart`: `context.l10n.someKey`. Ensures all user-facing strings are localized.

**Adding a new string:**

1. Add the key to `app_en_IN.arb` (and every supported `*_IN` ARB).
2. Run `flutter gen-l10n`.
3. Use `context.l10n.yourKey` in the UI. If the widget is `const`, remove `const` where `context.l10n` is used.

---

## 7. Shared UI components

Use these so dialogs, sheets, and feedback stay consistent and animated.

| Component | Purpose | Usage |
|-----------|--------|--------|
| **AppAlertDialog** | Confirm/cancel or destructive alerts | `AppAlertDialog.show(context, title: ..., message: ..., confirmLabel: ..., cancelLabel: ..., onConfirm: ..., isDestructive: false)` |
| **AppModalBottomSheet** | Bottom sheet with drag handle and styling | `AppModalBottomSheet.show(context, child: YourContent(), isScrollControlled: true)` |
| **PermissionFlow** | In-app explanation → system permission → optional “Open Settings” | `PermissionFlow.show(context, kind: PermissionKind.camera \| photos \| cameraAndGallery \| notification \| location, onGranted: ..., onDenied: ...)` |
| **AppSnackbar** | Toasts with optional action | `AppSnackbar.show(context, message: '...', actionLabel: '...', onAction: ...)` |
| **BottomNavBar** | Main tab bar (feed, search, add, alerts, profile) | Used by shell; receives `currentIndex` and `onTabTap`. |

**Animations:** Central durations and curves are in `lib/core/constants/app_animations.dart` (e.g. `AppAnimations.pageTransition`, `dialogTransition`, `microInteraction`, `pageCurve`). The router uses them for slide transitions; dialogs use fade + scale.

---

## 8. Theme and constants

- **Theme**: `lib/core/theme/app_theme.dart` exposes `AppTheme.lightTheme` (used in `MaterialApp.router`).
- **Colors**: `lib/core/constants/app_colors.dart` (e.g. `AppColors.primary`, `textPrimary`, `error`).
- **Spacing**: `lib/core/constants/app_spacing.dart` (e.g. `AppSpacing.md`, `buttonHeight`, `radiusXl`).
- **Typography**: `lib/core/constants/app_typography.dart` if present; otherwise theme and inline styles.

Prefer these constants over hardcoded values so the app stays consistent and easy to tweak.

---

## 9. API and network

- **Client**: ConnectRPC `Transport` from `lib/core/network/api_client.dart` (`transportProvider`). Auth is applied via interceptors (tokens, refresh).
- **Generated API**: `vihi_api` (Git dependency) provides clients such as `UserServiceClient`, video client, etc. Use them with the same `Transport` (e.g. in repositories).
- **Repositories**: Feature-level repositories (e.g. `AuthRepository`, `ProfileRepository`, `OnboardingRepository`) use `Transport` or generated clients and expose simple methods (e.g. `getUserProfile(userId)`). Providers then call these repositories.

Keep API and token logic in core/network and in repositories; avoid calling raw HTTP or clients directly from widgets.

---

## 10. Adding a new feature or screen

1. **Feature folder**: Under `lib/features/<feature_name>/`, add `presentation/screens/` (and optionally `presentation/providers/`, `data/repositories/`, `domain/entities/`).
2. **Route**: Add path and optional helper in `app_routes.dart`; register `GoRoute` in `app_router.dart`. Use `buildSlideTransition` for full-screen push.
3. **Screen widget**: Prefer `ConsumerWidget` or `ConsumerStatefulWidget` so you can `ref.watch`/`ref.read` providers. Use `context.l10n` for all strings.
4. **Navigation**: From other screens, use `context.push(AppRoutes.yourNewRoute)` or `context.go(...)`.
5. **Dialogs/sheets**: Use `AppAlertDialog.show`, `AppModalBottomSheet.show`, or `AppSnackbar.show` instead of raw `showDialog`/`showModalBottomSheet`/`ScaffoldMessenger.showSnackBar` where it makes sense.

---

## 11. Permissions

For camera, photos, notification, or location:

1. Use **PermissionFlow.show** with the appropriate `PermissionKind` (camera, photos, cameraAndGallery, notification, location).
2. Optionally pass custom `title`/`message` or `deniedTitle`/`deniedMessage`; otherwise the flow uses l10n keys from the app.
3. Implement `onGranted` and optionally `onDenied`. The flow handles “Open Settings” when the permission is permanently denied.

Do not duplicate permission explanation UI; use the shared flow so copy and behavior stay consistent.

---

## 12. Notifications and deep links

- **FCM**: Handled in `lib/core/services/notification_service.dart`. Navigation on tap is wired in `app.dart` (post-frame callback) and uses the same logic as deep links.
- **Deep links**: Notification payloads with `type` and `userId` (and optionally `userName`, `userAvatar` for chat) open chat or profile. See `docs/NOTIFICATION_DEEP_LINKING.md` for the contract and routes (`/chat/:userId`, `/viewProfile/:userId`).

---

## 13. Testing and analysis

- **Analyze**: `flutter analyze`. Fix errors and consider addressing lints (e.g. `avoid_print`, `use_build_context_synchronously`).
- **Tests**: `flutter test`. Add unit/widget tests under `test/` as you add or change features.
- **Build**: `flutter build apk` (Android), `flutter build ipa` (iOS). See README for more commands.
- **Release smoke**: run `docs/ANDROID_RELEASE_SMOKE_CHECKLIST.md` before Play Internal rollout.

---

## 14. Other documentation

- **README.md** – Setup, run, build, project structure summary, troubleshooting.
- **docs/FIREBASE_SETUP.md** – Firebase configuration.
- **docs/NOTIFICATION_DEEP_LINKING.md** – Notification payload and deep-link routes.
- **docs/ANDROID_RELEASE_SMOKE_CHECKLIST.md** – Android release validation checklist.
- **docs/ANDROID_PLAY_INTERNAL_RELEASE.md** – Internal rollout and rollback process.

---

## 15. Quick reference

| Task | Where / How |
|------|-------------|
| Add a route | `app_routes.dart` + `app_router.dart` |
| Add a screen | `lib/features/<feature>/presentation/screens/` |
| Add a string | `lib/l10n/app_en_IN.arb` + supported `*_IN` ARBs → `flutter gen-l10n` → `context.l10n.key` |
| Show confirm dialog | `AppAlertDialog.show(context, ...)` |
| Show bottom sheet | `AppModalBottomSheet.show(context, child: ...)` |
| Request permission | `PermissionFlow.show(context, kind: ..., onGranted: ...)` |
| Show toast | `AppSnackbar.show(context, message: ...)` |
| Navigate | `context.push(AppRoutes.x)` or `context.go(AppRoutes.x)` |
| Read auth state | `ref.watch(authStateProvider)` or `ref.read(authStateProvider)` |
| Call API | Use a repository that uses `transportProvider` or generated clients from `vihi_api` |
