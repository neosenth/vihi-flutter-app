import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/auth/data/services/otp_sms_parser.dart';

void main() {
  group('extractNeosenthOtpCode', () {
    test('parses the fixed Neosenth SMS template', () {
      const message = '''
Use 121212 as one-time password to verify your mobile number with Neosenth.
FA+9qCX9VSu
@neosenth.com #121212''';

      expect(extractNeosenthOtpCode(message), '121212');
    });

    test('prefers the domain-bound OTP line', () {
      const message = '''
Use 111111 as one-time password to verify your mobile number with Neosenth.
FA+9qCX9VSu
@neosenth.com #222222''';

      expect(extractNeosenthOtpCode(message), '222222');
    });

    test('falls back when the domain line is missing', () {
      const message = '''
Use 121212 as one-time password to verify your mobile number with Neosenth.
FA+9qCX9VSu''';

      expect(extractNeosenthOtpCode(message), '121212');
    });

    test('still parses when the app hash line is missing', () {
      const message = '''
Use 121212 as one-time password to verify your mobile number with Neosenth.
@neosenth.com #121212''';

      expect(extractNeosenthOtpCode(message), '121212');
    });

    test('rejects non-6-digit and ambiguous fallback codes', () {
      expect(
        extractNeosenthOtpCode(
          'Use 12121 as one-time password to verify your mobile number with Neosenth.',
        ),
        isNull,
      );
      expect(
        extractNeosenthOtpCode(
          'Use 121212 as one-time password to verify your mobile number with Neosenth. Ref 343434.',
        ),
        isNull,
      );
      expect(
        extractNeosenthOtpCode(
          'Use 1212127 as one-time password to verify your mobile number with Neosenth.',
        ),
        isNull,
      );
    });
  });
}
