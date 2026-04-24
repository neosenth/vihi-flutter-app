import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vihi/core/util/compact_time_formatter.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en_IN');
  });

  group('formatCompactRelativeOrDate', () {
    final now = DateTime(2026, 4, 3, 12, 0, 0);

    test('returns now for null or future timestamps', () {
      expect(formatCompactRelativeOrDate(null, now: now), 'now');
      expect(
        formatCompactRelativeOrDate(
          now.add(const Duration(seconds: 10)),
          now: now,
        ),
        'now',
      );
    });

    test('formats seconds, minutes, hours, and days compactly', () {
      expect(
        formatCompactRelativeOrDate(
          now.subtract(const Duration(seconds: 45)),
          now: now,
        ),
        '45s',
      );
      expect(
        formatCompactRelativeOrDate(
          now.subtract(const Duration(minutes: 5)),
          now: now,
        ),
        '5m',
      );
      expect(
        formatCompactRelativeOrDate(
          now.subtract(const Duration(hours: 5)),
          now: now,
        ),
        '5h',
      );
      expect(
        formatCompactRelativeOrDate(
          now.subtract(const Duration(days: 6)),
          now: now,
        ),
        '6d',
      );
    });

    test('switches to date at seven days', () {
      expect(
        formatCompactRelativeOrDate(
          now.subtract(const Duration(days: 7)),
          now: now,
          locale: 'en-IN',
        ),
        'Mar 27',
      );
    });

    test('formats same-year and cross-year dates correctly', () {
      expect(
        formatCompactRelativeOrDate(
          DateTime(2026, 1, 12, 8),
          now: now,
          locale: 'en-IN',
        ),
        'Jan 12',
      );
      expect(
        formatCompactRelativeOrDate(
          DateTime(2025, 12, 31, 8),
          now: now,
          locale: 'en-IN',
        ),
        'Dec 31, 2025',
      );
    });
  });
}
