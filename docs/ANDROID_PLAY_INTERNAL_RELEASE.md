# Android Play Internal Release Guide

This guide is the repeatable release path for Android internal testing.

## 1) Prepare secrets and signing

- Ensure `android/key.properties` is present locally for manual release builds, or CI secrets are configured:
  - `ANDROID_KEYSTORE_BASE64`
  - `ANDROID_KEYSTORE_PASSWORD`
  - `ANDROID_KEY_PASSWORD`
  - `ANDROID_KEY_ALIAS`
  - `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`
- Never commit keystore files, key properties, or service account JSON.

## 2) Build release candidate

From `vihi-flutter-app`:

```bash
flutter pub get
flutter analyze
flutter test

flutter build appbundle --release \
  --dart-define=APP_ENV=production \
  --dart-define=ENFORCE_RELEASE_CHECKS=true

flutter build apk --release \
  --dart-define=APP_ENV=production \
  --dart-define=ENFORCE_RELEASE_CHECKS=true
```

## 3) Execute smoke validation

- Run the full checklist in `docs/ANDROID_RELEASE_SMOKE_CHECKLIST.md`.
- Record failures with severity and owner.
- Fix blockers before rollout.

## 4) Deploy to Play Internal

CI path (recommended):
- Push release tag (`vX.Y.Z`) or trigger manual workflow:
  - `.gitea/workflows/build-release.yml`

Local Fastlane path:

```bash
cd android
bundle install
bundle exec fastlane deploy
```

## 5) Release metadata and tester communication

Capture and share:
- Version/build number
- Commit SHA
- Tester audience
- Validation summary and known issues
- Rollback owner/contact

## 6) Rollback guidance

If critical regression is found:
- Stop promotion to production.
- Keep internal release in draft/unpublished state when possible.
- Revert to last known good tag and produce a new internal build.
- Re-run smoke checklist on the rollback build before redistributing.

## 7) Promotion exit criteria

Promote beyond internal only when:
- No critical/high issues in smoke coverage.
- Notification flows pass (foreground/background/terminated tap routes).
- Analytics and crash reporting are receiving release data.
