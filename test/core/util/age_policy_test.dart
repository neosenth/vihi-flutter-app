import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/util/age_policy.dart';

void main() {
  group('AgePolicy', () {
    test('accepts exactly 18 years old', () {
      final now = DateTime(2026, 5, 23);

      expect(
        AgePolicy.isEligibleDateOfBirth(DateTime(2008, 5, 23), now: now),
        isTrue,
      );
    });

    test('rejects under 18 and future dates', () {
      final now = DateTime(2026, 5, 23);

      expect(
        AgePolicy.isEligibleDateOfBirth(DateTime(2008, 5, 24), now: now),
        isFalse,
      );
      expect(
        AgePolicy.isEligibleDateOfBirth(DateTime(2027, 1, 1), now: now),
        isFalse,
      );
    });
  });
}
