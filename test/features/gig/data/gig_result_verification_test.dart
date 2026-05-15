import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';

void main() {
  group('GigResult verification requirements', () {
    test('detects selfie requirement from error code', () {
      final result = GigResult<void>.failure(
        'Selfie verification is required before quoting.',
        errorCode: 'selfie_verification_required',
      );

      expect(result.isVerificationRequired, isTrue);
    });

    test(
      'detects government ID requirement from required verification metadata',
      () {
        final result = GigResult<void>.failure(
          'Aadhaar verification is required after three gigs.',
          requiredVerification: 'government_id',
        );

        expect(result.isVerificationRequired, isTrue);
      },
    );

    test('does not treat ordinary failures as verification requirements', () {
      final result = GigResult<void>.failure('Quote amount is invalid.');

      expect(result.isVerificationRequired, isFalse);
    });
  });
}
