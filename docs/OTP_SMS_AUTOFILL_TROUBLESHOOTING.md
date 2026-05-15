# OTP SMS Autofill Troubleshooting

## Android Listener Order

The OTP screen starts Android listeners in this order:

1. SMS Retriever, which can fill the OTP without a consent overlay when the SMS has the correct Android app hash.
2. SMS User Consent, which asks the user to allow reading one SMS if Retriever fails or times out.
3. Manual entry, which must always remain usable.

Expected debug logs:

- `OTP SMS: starting Retriever listener on OTP screen`
- `OTP SMS: received code via Retriever`
- `OTP SMS: Retriever error (timeout or cancelled) ...`
- `OTP SMS: starting User Consent fallback listener`
- `OTP SMS: received code via User Consent`

## Cross-Platform SMS Format

Use one SMS format per environment:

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

For dev/staging, keep the same domain and use the hash for that build:

```text
Use 123456 as one-time password to verify your mobile number with Neosenth.
DEV_OR_STAGING_ANDROID_APP_HASH
@neosenth.com #123456
```

This single format works for both platforms:

- Android SMS Retriever uses the app hash.
- Android SMS User Consent can still detect the 6-digit code.
- iOS uses the final `@neosenth.com #code` line for domain-bound AutoFill.

## Android Checks

- The app hash must match the exact package/signing certificate of the installed build.
- The app hash sent by Android must exist in the comms service `SMS_RETRIEVER_ALLOWED_APP_HASHES` for the current environment.
- Production builds distributed by Google Play must use the Play app signing certificate hash.
- The SMS must be delivered after the OTP screen starts listening.
- The delivered SMS should contain the same 6-digit code in the first and final lines.
- Google Play Services must be installed and up to date.
- If User Consent is needed, the SMS sender should not be saved in the device contacts.

## iOS Checks

- The OTP field must keep `AutofillHints.oneTimeCode`.
- The app entitlements must include `webcredentials:neosenth.com`.
- The served AASA file must include `webcredentials.apps` with the app ID.
- The final SMS line must be `@neosenth.com #123456`.

## Provider and DLT Checks

- Confirm the approved 2Factor/DLT template preserves the three-line format.
- Do not register `<#>` or any other angle-bracket markup on Jio DLT; Android SMS Retriever uses the app hash line.
- Confirm 2Factor does not rewrite the Android hash line or append another numeric code.
- If Jio rejects another special character, check whether it is the literal Android app hash, `@`, or `#`; do not alter the hash value because Android requires an exact match.
- Confirm the delivered SMS is under 140 bytes.
- Keep using `NEOSENTH_OTP` unless provider approval requires a new template name and corresponding `SMS_OTP_*_TEMPLATE` env updates.

## Fallback Behavior

If Retriever cannot read the SMS, the app starts User Consent fallback after the Retriever failure/timeout callback. If no automatic path fills the OTP, the user can still type the code manually and continue.
