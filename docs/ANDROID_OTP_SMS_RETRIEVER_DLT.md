# Cross-Platform OTP SMS Autofill and DLT Notes

## Current Decision

The app now uses this OTP autofill order:

1. Android SMS Retriever, for zero-click autofill when the SMS contains the correct app hash.
2. Android SMS User Consent, as fallback if Retriever fails or times out.
3. iOS system OTP AutoFill through `AutofillHints.oneTimeCode` and domain-bound SMS.
4. Manual OTP entry on both platforms.

The Flutter app sends its Android SMS Retriever app hash with `SendPhoneLoginOTP` when Android can provide it. `vihi-user-service` forwards that hash in the NATS SMS OTP payload, and `vihi-comms-service` validates it against its allowlist before sending the SMS. iOS ignores the hash line.

## One SMS Format for Android and iOS

Do not send separate Android and iOS messages. Use one environment-specific SMS body that satisfies both platforms:

```text
Use {OTP} as one-time password to verify your mobile number with Neosenth.
{APP_HASH}
@neosenth.com #{OTP}
```

Production example:

```text
Use 123456 as one-time password to verify your mobile number with Neosenth.
FA+9qCX9VSu
@neosenth.com #123456
```

Dev/staging example:

```text
Use 123456 as one-time password to verify your mobile number with Neosenth.
DEV_OR_STAGING_ANDROID_APP_HASH
@neosenth.com #123456
```

Notes:

- `{OTP}` is the 6-digit OTP code.
- `{APP_HASH}` is signing-specific and must be captured from the target build/signing certificate.
- Production must use the Google Play app signing certificate hash, not a local debug hash.
- The final SMS must be under 140 bytes for SMS Retriever.
- Keep the first and third lines using the same 6-digit OTP.
- The last line must keep Apple's domain-bound format: `@domain #code`.

## 2Factor and India DLT Requirements

Register or update the 2Factor/DLT template so the delivered SMS body exactly matches the format above. The comms service sends through 2Factor `API/R1/` with `module=TRANS_SMS`, sender `NEOSNT`, PE ID `1201176501431605595`, and CT ID `1207177740894917588`.

Checklist for provider approval:

- Do not include `<#>` or any angle-bracket markup in Jio DLT templates; SMS Retriever still works from the Android app hash line.
- Preserve the Android hash as its own line.
- Preserve the final `@neosenth.com #{OTP}` line.
- Verify the provider does not append extra OTP text, signatures, or branding.
- Verify the approved DLT body and the actually delivered SMS are identical except for `{OTP}` and `{APP_HASH}`.
- If Jio rejects another special character, check whether it is the literal Android app hash, `@`, or `#`; do not alter the hash value because Android requires an exact match.

If provider approval requires a new template name, update the environment variables that point to SMS OTP templates, such as `SMS_OTP_VERIFICATION_TEMPLATE`, `SMS_OTP_SET_PHONE_TEMPLATE`, and `SMS_OTP_PASSWORD_CHANGE_TEMPLATE`.

## App and Service Touchpoints

Flutter app:

- OTP screen: `lib/features/auth/presentation/screens/otp_screen.dart`
- Android primary listener: `OTPInteractor.startListenRetriever()`
- Android fallback listener: `OTPInteractor.startListenUserConsent()`
- iOS keyboard autofill: `AutofillHints.oneTimeCode`

Domain association:

- iOS entitlements include `webcredentials:neosenth.com` for OTP AutoFill. Share links still use `applinks:` for `vihi.neosenth.com` and `dev.vihi.neosenth.com`.
- The `neosenth.com` web codebase must serve AASA with `webcredentials.apps` for the iOS app ID so OTP AutoFill can trust `@neosenth.com`.

Backend/comms:

- User service publisher: `vihi-user-service/pkg/nats/publisher.go`
- Comms SMS sender: `vihi-comms-service/src/services/sms.service.ts`
- SMS template config: `vihi-comms-service/src/config/templates.config.ts`
- GitOps env wiring for SMS hash allowlist: `C-vihi-gitops/apps/services-workloads/deployments.yaml`

## Android App Hash Collection

For each environment:

1. Build/sign the app exactly as that environment will be distributed.
2. Use `OTPInteractor.getAppSignature()` from the installed app or compute the hash from the package name and signing certificate.
3. Record the mapping:
   - package: `com.neosenth.vihi`
   - signing source: debug, internal, Play app signing, etc.
   - hash value
   - SMS domain: `neosenth.com`
4. Add the matching hash to `SMS_RETRIEVER_ALLOWED_APP_HASHES` for that environment, and set the environment default in `SMS_RETRIEVER_APP_HASH`.

Do not assume one hash works across debug, internal testing, and Play production builds.

## QA Checklist

- Android real device receives the SMS and fills the OTP without the consent overlay.
- Android logs show `OTP SMS: starting Retriever listener on OTP screen` and `OTP SMS: received code via Retriever`.
- If Retriever fails or times out, logs show `OTP SMS: starting User Consent fallback listener`.
- Manual OTP entry still verifies successfully.
- Resend stops the old listener and starts a fresh Retriever listener before requesting the new OTP.
- iOS real device shows the OTP suggestion above the keyboard for `@neosenth.com #123456`.
- The delivered SMS body matches the approved provider/DLT template exactly.
