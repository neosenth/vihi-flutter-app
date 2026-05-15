const neosenthOtpDomain = 'neosenth.com';
const neosenthOtpLength = 6;

final RegExp _domainBoundOtpRegex = RegExp(
  r'^\s*@neosenth\.com\s+#(\d{6})\s*$',
  caseSensitive: false,
  multiLine: true,
);

final RegExp _sixDigitOtpRegex = RegExp(r'(?<!\d)\d{6}(?!\d)');

String? extractNeosenthOtpCode(String? message) {
  if (message == null || message.trim().isEmpty) return null;

  final domainMatch = _domainBoundOtpRegex.firstMatch(message);
  final domainCode = domainMatch?.group(1);
  if (domainCode != null) return domainCode;

  final fallbackCodes = _sixDigitOtpRegex
      .allMatches(message)
      .map((match) => match.group(0))
      .whereType<String>()
      .toSet();

  return fallbackCodes.length == 1 ? fallbackCodes.single : null;
}
