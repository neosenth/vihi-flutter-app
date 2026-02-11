# OTP SMS autofill – troubleshooting (Android)

If the “Allow app to read this message?” dialog does not appear or the OTP is not auto-filled on Android, check the following.

## 1. SMS format (Google User Consent API)

The SMS must contain a **4–10 character alphanumeric string with at least one number**. Our production format (“Your Neosenth verification code is 149800…”) qualifies. Ensure the **exact** SMS body from your gateway is not altered (no extra formatting that could break detection).

## 2. Sender not in contacts

Many implementations only trigger when the SMS is **not from a number in the device’s contacts**. If the OTP sender (gateway/short code) is saved as a contact, the consent flow may never run.

**Action:** For testing, remove the OTP sender from contacts or use a test number that is not in contacts.

## 3. Google Play Services

Ensure **Google Play Services** is up to date on the device. The SMS User Consent API depends on it.

## 4. Listener timing

The app starts listening when the **OTP screen** is shown (after navigating from the phone screen). When the SMS arrives, Android shows “Allow app to read this message?”. If the SMS arrived before the OTP screen was visible, use **Resend** to request a new code and start listening again.

## 5. Debug logs

- **Dart:** In debug builds, look for `OTP SMS: starting User Consent listener on OTP screen` and `OTP SMS: received code via User Consent` in the console. Errors show as `OTP SMS: User Consent error (timeout or cancelled)`.
- **Android:** In logcat, filter by the plugin tag for User Consent / Retriever events.

## 6. Fallback

Manual OTP entry and keyboard autofill (when the system suggests the code) remain available. The app uses the **otp_autofill** package with the Android SMS User Consent API (no app hash required in the SMS).
