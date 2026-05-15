# Firebase setup guide for ViHi

Firebase is used in this app **only** for:

1. **Sign in with Google** (Android + iOS)  
2. **Push notifications** via Firebase Cloud Messaging (FCM) (Android + iOS)

**Phone-based login** uses your own backend APIs — Firebase Authentication is not used for phone sign-in.

---

## How Sign in with Google works (native, no web redirect)

On Android and iOS, **Sign in with Google** uses the **native account picker** — the user chooses from **Google accounts already on their device** (device accounts). There is **no redirect to a web browser**. The app uses `GoogleSignIn.authenticate()`, which shows the platform’s native account chooser. The **Web client ID** (from Firebase “Web app”) is only used so the backend can verify the ID token; it does **not** open a browser.

---

## 1. Create a Firebase project

1. Go to **[Firebase Console](https://console.firebase.google.com/)** and sign in.
2. Click **Create a project** and enter a **project name** (e.g. `vihi`).
3. **Google Analytics:** optional. You can disable it; FCM and Google Sign-In work without it. If you enable it, choose or create an Analytics account.
4. Click **Create project** → **Continue**.

---

## 2. Register the Android app

1. In the project overview, click the **Android** icon.
2. Fill in:
   - **Android package name:** `com.neosenth.vihi`  
     (must match `applicationId` in `android/app/build.gradle.kts`)
   - **App nickname (optional):** e.g. `ViHi Android`
   - **Debug signing certificate SHA-1:** add it now so Google Sign-In works (see step 5 for how to get it).
3. Click **Register app**.
4. **Download `google-services.json`** and place it at:
   ```
   vihi-flutter-app/android/app/google-services.json
   ```
5. Click **Next** → **Next** → **Continue to console**.

---

## 3. Register the iOS app

1. In the project overview, click the **iOS** icon.
2. Fill in:
   - **iOS bundle ID:** `com.neosenth.vihi`  
     (must match `PRODUCT_BUNDLE_IDENTIFIER` in the Xcode project)
   - **App nickname (optional):** e.g. `ViHi iOS`
3. Click **Register app**.
4. **Download `GoogleService-Info.plist`** and place it at:
   ```
   vihi-flutter-app/ios/Runner/GoogleService-Info.plist
   ```
   If the Xcode project doesn’t already reference it: right‑click **Runner** → **Add Files to "Runner"** → select the file and ensure the **Runner** target is checked.
5. Click **Next** → **Next** → **Continue to console**.

---

## 4. Enable only what you need

### 4.1 Google Sign-In (Authentication)

1. In the left sidebar: **Build** → **Authentication**.
2. Click **Get started** if prompted.
3. Open the **Sign-in method** tab.
4. Enable **Google** only. Leave **Phone** and other providers disabled (phone login uses your backend).
5. Set a **Project support email** and save.

### 4.2 Push notifications (Cloud Messaging)

1. **Build** → **Cloud Messaging**.
2. No extra setup in the console for basic FCM; the Flutter app uses `firebase_messaging` and will receive FCM tokens.
3. **iOS:** To receive push on real devices, you need **APNs** configured:
   - In **Project settings** (gear) → **Cloud Messaging** tab → **Apple app configuration**, upload your APNs authentication key (`.p8`) or certificate.  
   - Create the key in [Apple Developer](https://developer.apple.com/account/resources/authkeys/list) (Key → Apple Push Notifications service).

Do **not** enable Firebase Phone Authentication; phone login is handled by your backend.

---

## 5. Google Sign-In – required configuration

### 5.1 Web app (for `serverClientId` — native sign-in only, no browser)

The app uses the **native account picker** (existing accounts on the device); it does **not** redirect to the web. You still add a **Web** app in Firebase so the ID token’s audience matches what the backend expects.

1. **Project settings** (gear) → **Your apps**.
2. Click **Add app** → choose **Web** (</>).
3. Register a nickname (e.g. `ViHi Web`) and click **Register app**.
4. Copy the **Web client ID** (and optionally Web client secret if your backend verifies Google ID tokens).
5. In your Flutter app, `GoogleSignIn.instance.initialize(serverClientId: '<WEB_CLIENT_ID>')` in `main.dart` must use this Web client ID. This is **only for backend token verification**; on mobile it does **not** open a browser — the user signs in via the native account picker.

### 5.2 Android: SHA-1 fingerprint

1. Get your **debug** SHA-1:
   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```
   Copy the **SHA1** line.
2. In Firebase: **Project settings** → **Your apps** → select the **Android** app → **Add fingerprint** → paste the SHA-1 and save.
3. For **release** builds, add the release keystore’s SHA-1 the same way.

### 5.3 iOS: URL scheme

1. **Project settings** → **Your apps** → select the **iOS** app.
2. Copy the **URL scheme** (e.g. `com.googleusercontent.apps.123456789-xxxx`).
3. In Xcode: open `ios/Runner.xcworkspace` → select **Runner** → **Info** tab → **URL Types** → **+** → set **URL Schemes** to that value (e.g. `com.googleusercontent.apps.123456789-xxxx`), **Identifier** e.g. `Google Sign-In`.

Or add the same in `ios/Runner/Info.plist` under a `CFBundleURLTypes` entry.

---

## 6. Push notifications (FCM) – summary

- **Android:** FCM works once `google-services.json` is in place and the app is registered. The app gets an FCM token; send it to your backend to target this device.
- **iOS:** FCM delivers via APNs. Upload an APNs key (or certificate) in **Project settings** → **Cloud Messaging** → **Apple app configuration**. Enable Push Notifications capability for the Runner target in Xcode.

Phone login stays on your backend; only Google Sign-In and push use Firebase.

---

## 7. Verify setup

1. **Android:** `vihi-flutter-app/android/app/google-services.json` exists and `package_name` is `com.neosenth.vihi`.
2. **iOS:** `vihi-flutter-app/ios/Runner/GoogleService-Info.plist` exists and is in the Runner target; URL scheme for Google Sign-In is in Info.plist.
3. Run the app:
   ```bash
   cd vihi-flutter-app
   flutter run
   ```
4. Test **Sign in with Google** and **push notifications** (send a test from Firebase Console → Cloud Messaging → **Send your first message** or use your backend).

---

## Security notes

- Do **not** commit `google-services.json` or `GoogleService-Info.plist` to a public repo; they are in `.gitignore`.
- Use the **Web client ID** (and secret if needed) only in the app and backend for Google token verification; do not expose the secret in the client.
- For production, add **release** SHA-1 (Android) and use production APNs credentials (iOS). Restrict API keys in **Google Cloud Console** (APIs & Services → Credentials) by package name / bundle ID.

---

## Quick reference

| Purpose              | What to use in Firebase |
|----------------------|--------------------------|
| Google Sign-In       | Authentication → Google only; Web app for `serverClientId`; Android SHA-1; iOS URL scheme |
| Push notifications   | Cloud Messaging (FCM); iOS: APNs key in Project settings → Cloud Messaging |
| Phone login          | **Not** in Firebase — use your own backend only |

| Platform         | App ID / package      |
|------------------|------------------------|
| Android package  | `com.neosenth.vihi`   |
| iOS bundle ID    | `com.neosenth.vihi`   |
