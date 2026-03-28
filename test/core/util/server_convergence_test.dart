import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/util/server_convergence.dart';

void main() {
  test(
    'waitForServerConvergence returns converged value once predicate matches',
    () async {
      var attempts = 0;
      final result = await waitForServerConvergence<int>(
        timeout: const Duration(milliseconds: 200),
        pollInterval: const Duration(milliseconds: 1),
        fetch: () async => ++attempts,
        isConverged: (value) => value >= 3,
      );

      expect(result.converged, isTrue);
      expect(result.value, 3);
      expect(result.attempts, greaterThanOrEqualTo(3));
    },
  );

  test('waitForServerConvergence times out with last observed value', () async {
    var attempts = 0;
    final result = await waitForServerConvergence<int>(
      timeout: const Duration(milliseconds: 30),
      pollInterval: const Duration(milliseconds: 5),
      fetch: () async => ++attempts,
      isConverged: (value) => false,
    );

    expect(result.converged, isFalse);
    expect(result.value, isNotNull);
    expect(result.attempts, greaterThan(0));
  });
}
