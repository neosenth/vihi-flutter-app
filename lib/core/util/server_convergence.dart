import 'dart:async';

class ServerConvergenceResult<T> {
  const ServerConvergenceResult({
    required this.value,
    required this.converged,
    required this.attempts,
  });

  final T? value;
  final bool converged;
  final int attempts;
}

Future<ServerConvergenceResult<T>> waitForServerConvergence<T>({
  required Future<T?> Function() fetch,
  required bool Function(T value) isConverged,
  Duration timeout = const Duration(seconds: 6),
  Duration pollInterval = const Duration(milliseconds: 700),
}) async {
  final deadline = DateTime.now().add(timeout);
  T? lastValue;
  var attempts = 0;

  while (true) {
    attempts++;
    lastValue = await fetch();
    if (lastValue != null && isConverged(lastValue)) {
      return ServerConvergenceResult<T>(
        value: lastValue,
        converged: true,
        attempts: attempts,
      );
    }

    final remaining = deadline.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      return ServerConvergenceResult<T>(
        value: lastValue,
        converged: false,
        attempts: attempts,
      );
    }

    await Future<void>.delayed(
      remaining < pollInterval ? remaining : pollInterval,
    );
  }
}
