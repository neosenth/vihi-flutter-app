/// On-device detection of contact/payment-detail exchange in pre-hire chat.
///
/// Privacy: these checks run locally on the composed text only; nothing is
/// sent anywhere. They power a one-time safety nudge, never blocking a send.
library;

/// Indian mobile numbers: optional +91/0 prefix, 10 digits starting 6-9,
/// tolerating spaces, dashes, and dots between digit groups.
final RegExp _indianPhonePattern = RegExp(
  r'(?:\+?91[\s.-]?|0)?[6-9]\d{4}[\s.-]?\d{5}\b',
);

/// UPI virtual payment addresses (handle@psp). The PSP allowlist keeps this
/// from matching e-mail addresses.
final RegExp _upiHandlePattern = RegExp(
  r'\b[\w.\-]{2,}@(?:upi|ybl|ibl|axl|apl|yapl|paytm|okaxis|oksbi|okhdfcbank|okicici|airtel|fbl|jupiteraxis|pingpay|superyes|axisb|barodampay|freecharge)\b',
  caseSensitive: false,
);

/// Mentions of payment apps next to a request-style context word, e.g.
/// "send on gpay", "phonepe kar do", "paytm number".
final RegExp _paymentAppPattern = RegExp(
  r'\b(?:gpay|google\s*pay|phonepe|phone\s*pe|paytm)\b',
  caseSensitive: false,
);

/// Returns true when [text] looks like the sender is moving contact or
/// payment details off-platform (phone number, UPI handle, payment app).
bool looksLikeContactExchange(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) {
    return false;
  }
  if (_indianPhonePattern.hasMatch(trimmed)) {
    return true;
  }
  if (_upiHandlePattern.hasMatch(trimmed)) {
    return true;
  }
  return _paymentAppPattern.hasMatch(trimmed);
}
