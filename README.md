# ViHi - Short Video Social App

A Flutter-based short video social application with ConnectRPC backend integration.

## Prerequisites

- **Flutter SDK** `^3.10.1` - [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Xcode** (for iOS development) - Install from Mac App Store
- **Android Studio** (for Android development) - [Download](https://developer.android.com/studio)
- **CocoaPods** (for iOS dependencies):
  ```bash
  brew install cocoapods
  ```

## Project Setup

### 1. Clone and Navigate
```bash
cd vihi-flutter-app
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Generate Code (Riverpod)
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Generate Localization (l10n)
```bash
flutter gen-l10n
```
Generates Dart localization from `lib/l10n/*.arb` files. Run after adding or editing translation strings.

### 5. Google Maps setup (required for location sharing)

The chat location picker uses `google_maps_flutter` and requires a **native Google Maps API key**.

#### Android

Set **either** of these (recommended: `android/local.properties`, which is typically gitignored):

- `android/local.properties`:

```properties
MAPS_API_KEY=AIza...
```

- Or `vihi-flutter-app/.env`:

```env
GOOGLE_MAPS_API_KEY=AIza...
```

This is injected into `AndroidManifest.xml` as `com.google.android.geo.API_KEY`.

#### iOS

Set the key in `ios/Flutter/Secrets.xcconfig`:

```xcconfig
GOOGLE_MAPS_API_KEY=AIza...
```

This is injected into `ios/Runner/Info.plist` as `GMSApiKey` and provided at startup in `AppDelegate.swift`.

#### Important

Native config changes require a **full rebuild** (hot reload is not enough):

```bash
flutter clean
flutter pub get
flutter run
```

### 6. Configure Git Authentication (for private packages)
Create a `.netrc` file for the private `vihi_api` package:
```bash
echo "machine github.com login <username> password <github-pat>" > ~/.netrc
chmod 600 ~/.netrc
```

## Running the App

### List Available Devices
```bash
flutter devices
```

### List Available Emulators
```bash
flutter emulators
```

### Launch an Emulator
```bash
# iOS Simulator
flutter emulators --launch apple_ios_simulator

# Android Emulator
flutter emulators --launch <emulator_id>
```

### Run on iOS Simulator
```bash
flutter run -d "iPhone 16e"
# Or use device ID
flutter run -d <device_id>
```

### Run on Android Emulator
```bash
flutter run -d "sdk gphone64 arm64"
# Or use device ID
flutter run -d emulator-5554
```

### Run on Both Platforms (separate terminals)
```bash
# Terminal 1 - iOS
flutter run -d "iPhone 16e"

# Terminal 2 - Android
flutter run -d "sdk gphone64 arm64"
```

## Development Commands

### Hot Reload / Restart
While the app is running:
- `r` - Hot reload 🔥
- `R` - Hot restart
- `q` - Quit
- `d` - Detach (leave app running)

### Build APK (Android)
```bash
flutter build apk --release \
  --dart-define=APP_ENV=production \
  --dart-define=ENFORCE_RELEASE_CHECKS=true
```

### Build App Bundle (Android)
```bash
flutter build appbundle --release \
  --dart-define=APP_ENV=production \
  --dart-define=ENFORCE_RELEASE_CHECKS=true
```

### Local Android release signing (required once)

Before local `--release` Android builds, configure signing files:

```bash
cd vihi-flutter-app/android
cp key.properties.example key.properties
```

Then ensure:
- Keystore exists at `android/app/release-keystore.jks`
- `android/key.properties` has valid values for:
  - `storePassword`
  - `keyPassword`
  - `keyAlias`
  - `storeFile=release-keystore.jks`

Important:
- `android/key.properties` and `android/app/release-keystore.jks` are secrets and must never be committed.
- Back up both files securely. Losing the keystore prevents signing updates for the same app key.

### Build IPA (iOS)
```bash
flutter build ipa --release \
  --dart-define=APP_ENV=production \
  --dart-define=ENFORCE_RELEASE_CHECKS=true
```

### Run Tests
```bash
flutter test
```

### Analyze Code
```bash
flutter analyze
```

## App Icon & Branding

### Regenerate Launcher Icons

The app uses [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) to generate Android and iOS launcher icons from a single source image.

**Source image:** `assets/images/vihi-logo-1024px.png` (1024×1024 px recommended)

**Regenerate icons after changing the logo:**

```bash
flutter pub get
dart run flutter_launcher_icons
```

**To see the new icon on a device:** Uninstall the app and reinstall, or do a full rebuild. Launcher icons are not updated by hot reload.

**iOS App Store:** If the generator warns about alpha channel, add this under `flutter_launcher_icons` in `pubspec.yaml` and run the command again:

```yaml
remove_alpha_ios: true
```

## Project Structure

```
lib/
├── core/               # Core functionality
│   ├── config/         # App configuration
│   ├── constants/      # Colors, spacing, etc.
│   ├── l10n/           # Localization
│   ├── network/        # API client, interceptors
│   ├── router/         # Go Router configuration
│   └── storage/        # Secure storage
├── features/           # Feature modules
│   └── auth/           # Authentication feature
│       ├── data/       # Repositories
│       └── presentation/
│           ├── providers/  # Riverpod providers
│           └── screens/    # UI screens
└── shared/             # Shared widgets & providers
```

## Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `go_router` | Navigation |
| `connectrpc` | API client (ConnectRPC) |
| `vihi_api` | Generated API client |
| `flutter_secure_storage` | Secure token storage |
| `video_player` | Native video playback (ExoPlayer / AVPlayer) |

## Troubleshooting

### CocoaPods Issues
```bash
cd ios && pod install --repo-update && cd ..
```

### Clean Build
```bash
flutter clean
flutter pub get
```

### Regenerate Code
```bash
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

## Release Validation

- Android smoke checklist: `docs/ANDROID_RELEASE_SMOKE_CHECKLIST.md`
- Play Internal release guide: `docs/ANDROID_PLAY_INTERNAL_RELEASE.md`
