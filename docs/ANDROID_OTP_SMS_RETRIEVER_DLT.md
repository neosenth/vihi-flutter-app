# Android OTP Autofill, SMS Retriever, and India DLT Notes

## Current Decision

This codebase keeps the existing Android OTP flow for now:

- Android continues to use SMS User Consent via `otp_autofill`
- iOS/keyboard autofill improvements can still work through `AutofillHints.oneTimeCode`
- true Android no-overlay OTP autofill is intentionally **not** implemented in this pass

The main reason is India DLT sensitivity around changing the fixed SMS body.

## Why No-Overlay Android Autofill Needs More Work

Android has two relevant SMS autofill paths:

1. SMS User Consent
   - does not require app hash in the SMS
   - shows the separate user consent overlay before the app can read the message

2. SMS Retriever
   - can autofill without the separate consent overlay
   - requires the SMS body to include the Android app hash
   - requires the OTP SMS text to follow Retriever-compatible formatting

The app currently uses User Consent. To remove the separate overlay, the app would need to move to SMS Retriever as the primary Android path.

## Why India DLT Is a Likely Blocker

For India-originated OTP/service SMS traffic, changing the fixed SMS text usually means changing the registered content template.

Adding the Android app hash is not just a runtime variable swap in the current flow. It typically changes the fixed body format, for example:

```text
<#> Your ViHi code is 123456.
ABCDefGhIJK
```

That makes DLT review/reapproval the safe assumption before rollout in India.

Because of that, this project is leaving the current Android OTP reading path unchanged until the DLT/template change is approved by the messaging/compliance side.

## Current App / Backend Shape

### Flutter app

- OTP screen: `lib/features/auth/presentation/screens/otp_screen.dart`
- Current Android listener: `OTPInteractor.startListenUserConsent()`
- OTP package: `otp_autofill`

### User service

- Send phone login OTP: `vihi-user-service/internal/service/user.go`
- NATS SMS publisher: `vihi-user-service/pkg/nats/publisher.go`

### Comms service

- SMS template config: `vihi-comms-service/src/config/templates.config.ts`
- SMS sending service: `vihi-comms-service/src/services/sms.service.ts`

The current SMS OTP flow uses the 2Factor OTP endpoint and only sends the OTP value plus the configured template name.

## Future Change Required for SMS Retriever

When DLT/template approval is ready, the Android no-overlay OTP project should include all of the following:

1. Flutter app changes
   - switch Android primary listener from `startListenUserConsent()` to `startListenRetriever()`
   - keep manual entry as fallback
   - keep `AutofillHints.oneTimeCode` on the OTP field

2. SMS template changes
   - create or update an India-approved DLT template whose fixed text includes the Retriever-compatible body format
   - ensure the SMS contains exactly one OTP code sequence
   - ensure the SMS includes the Android app hash on its own line or in the approved format used by the provider

3. Backend / comms changes
   - extend the SMS notification payload so the comms layer can inject the correct app hash per environment
   - or switch from the current provider OTP endpoint to a path that supports the exact Retriever-formatted final SMS body
   - keep separate hashes/templates for dev, staging, and production if app signatures differ

4. QA changes
   - verify autofill on a real Android device, not only emulator/manual entry
   - verify that resend still works
   - verify India DLT-approved content matches the actual delivered SMS exactly

## Example Retriever-Compatible SMS

Example format only:

```text
<#> Your ViHi code is 123456.
FA+9qCX9VSu
```

Notes:

- `123456` is the OTP
- `FA+9qCX9VSu` is the Android app hash example
- the exact body must match what is approved and delivered through the SMS provider

## How to Collect the Android App Hash Later

When this work is resumed:

1. Add a temporary debug path in the app or use the existing `OTPInteractor.getAppSignature()`
2. Capture the hash from a build signed the same way as the target environment
3. Store the environment mapping clearly, for example:
   - debug/dev hash
   - staging hash
   - production hash
4. Validate the delivered SMS includes the expected hash exactly

Do not assume the same hash works across all signing setups.

## QA Checklist for the Future Rollout

- Android OTP autofills without the consent overlay
- OTP still works when autofill fails and user enters the code manually
- resend flow still starts a fresh listener correctly
- India DLT-approved content matches the final delivered SMS body
- provider does not strip or rewrite the hash line
- iOS still offers keyboard one-time-code autofill

## Risks / Fallbacks

If DLT approval or provider template support is not ready:

- keep the current Android User Consent flow
- do not partially switch only the app-side listener
- keep manual entry and resend as the supported fallback

Switching Flutter to SMS Retriever without matching SMS-template delivery will make Android autofill fail silently.
