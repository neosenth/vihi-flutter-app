# Cross-Platform OTP SMS Autofill and DLT Notes

## Current Decision

The app now uses this OTP autofill order:

1. Android SMS Retriever, for zero-click autofill when the SMS contains the correct app hash.
2. Android SMS User Consent, as fallback if Retriever fails or times out.
3. iOS system OTP AutoFill through `AutofillHints.oneTimeCode` and domain-bound SMS.
4. Manual OTP entry on both platforms.

The backend, proto, and NATS payload stay unchanged. `vihi-user-service` still publishes the `NEOSENTH_OTP` template name plus the OTP code, and `vihi-comms-service` still sends through the 2Factor OTP template endpoint.

## One SMS Format for Android and iOS

Do not send separate Android and iOS messages. Use one environment-specific SMS body that satisfies both platforms:

```text
Use this ViHi verification code.
ANDROID_APP_HASH
@vihi.neosenth.com #OTP_CODE
```

Production example:

```text
Use this ViHi verification code.
FA+9qCX9VSu
@vihi.neosenth.com #123456
```

Dev/staging example:

```text
Use this ViHi verification code.
DEV_OR_STAGING_ANDROID_APP_HASH
@dev.vihi.neosenth.com #123456
```

Notes:

- `OTP_CODE` is the 6-digit OTP placeholder controlled by 2Factor.
- `ANDROID_APP_HASH` is signing-specific and must be captured from the target build/signing certificate.
- Production must use the Google Play app signing certificate hash, not a local debug hash.
- The final SMS must be under 140 bytes for SMS Retriever.
- Keep exactly one 6-digit OTP in the body; the first line intentionally does not repeat the OTP.
- The last line must keep Apple's domain-bound format: `@domain #code`.

## 2Factor and India DLT Requirements

Register or update the `NEOSENTH_OTP` 2Factor/DLT template so the delivered SMS body exactly matches the format above for the target environment.

Checklist for provider approval:

- Do not include `<#>` or any angle-bracket markup in Jio DLT templates; SMS Retriever still works from the Android app hash line.
- Preserve the Android hash as its own line.
- Preserve the final `@domain #OTP_CODE` line.
- Verify the provider does not append extra OTP text, signatures, or branding that adds another 6-digit code.
- Verify the approved DLT body and the actually delivered SMS are identical except for the OTP variable.
- If Jio rejects another special character, check whether it is the literal Android app hash, `@`, or `#`; do not alter the hash value because Android requires an exact match.

If provider approval requires a new template name, update the environment variables that point to SMS OTP templates, such as `SMS_OTP_VERIFICATION_TEMPLATE`, `SMS_OTP_SET_PHONE_TEMPLATE`, and `SMS_OTP_PASSWORD_CHANGE_TEMPLATE`.

## App and Service Touchpoints

Flutter app:

- OTP screen: `lib/features/auth/presentation/screens/otp_screen.dart`
- Android primary listener: `OTPInteractor.startListenRetriever()`
- Android fallback listener: `OTPInteractor.startListenUserConsent()`
- iOS keyboard autofill: `AutofillHints.oneTimeCode`

Domain association:

- iOS entitlements include `applinks:` and `webcredentials:` for `vihi.neosenth.com` and `dev.vihi.neosenth.com`.
- `vihi-share-link-service` serves AASA with both `applinks` and `webcredentials`.

Backend/comms:

- User service publisher: `vihi-user-service/pkg/nats/publisher.go`
- Comms SMS sender: `vihi-comms-service/src/services/sms.service.ts`
- SMS template config: `vihi-comms-service/src/config/templates.config.ts`

## Android App Hash Collection

For each environment:

1. Build/sign the app exactly as that environment will be distributed.
2. Use `OTPInteractor.getAppSignature()` in a temporary debug path or compute the hash from the package name and signing certificate.
3. Record the mapping:
   - package: `com.neosenth.vihi`
   - signing source: debug, internal, Play app signing, etc.
   - hash value
   - SMS domain: `vihi.neosenth.com` or `dev.vihi.neosenth.com`
4. Put the matching hash into the 2Factor/DLT template for that environment.

Do not assume one hash works across debug, internal testing, and Play production builds.

## QA Checklist

- Android real device receives the SMS and fills the OTP without the consent overlay.
- Android logs show `OTP SMS: starting Retriever listener on OTP screen` and `OTP SMS: received code via Retriever`.
- If Retriever fails or times out, logs show `OTP SMS: starting User Consent fallback listener`.
- Manual OTP entry still verifies successfully.
- Resend stops the old listener and starts a fresh Retriever listener before requesting the new OTP.
- iOS real device shows the OTP suggestion above the keyboard for the domain-bound SMS.
- The delivered SMS body matches the approved provider/DLT template exactly.
