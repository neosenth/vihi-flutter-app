import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/app_wake_lock.dart';

void main() {
  test('reference counts platform wake-lock calls', () async {
    var enableCalls = 0;
    var disableCalls = 0;
    final wakeLock = AppWakeLock(
      enablePlatformWakeLock: () async {
        enableCalls++;
      },
      disablePlatformWakeLock: () async {
        disableCalls++;
      },
    );

    final first = await wakeLock.acquire(reason: 'first');
    final second = await wakeLock.acquire(reason: 'second');

    expect(enableCalls, 1);
    expect(disableCalls, 0);
    expect(wakeLock.debugTokenCount, 2);
    expect(wakeLock.isHeld, isTrue);

    await first.release();
    await first.release();

    expect(enableCalls, 1);
    expect(disableCalls, 0);
    expect(wakeLock.debugTokenCount, 1);
    expect(first.isReleased, isTrue);

    await second.release();

    expect(enableCalls, 1);
    expect(disableCalls, 1);
    expect(wakeLock.debugTokenCount, 0);
    expect(wakeLock.isHeld, isFalse);
  });

  test('releaseAllForTest releases active tokens once', () async {
    var enableCalls = 0;
    var disableCalls = 0;
    final wakeLock = AppWakeLock(
      enablePlatformWakeLock: () async {
        enableCalls++;
      },
      disablePlatformWakeLock: () async {
        disableCalls++;
      },
    );

    final first = await wakeLock.acquire(reason: 'first');
    final second = await wakeLock.acquire(reason: 'second');

    await wakeLock.releaseAllForTest();
    await first.release();
    await second.release();

    expect(enableCalls, 1);
    expect(disableCalls, 1);
    expect(wakeLock.debugTokenCount, 0);
    expect(first.isReleased, isTrue);
    expect(second.isReleased, isTrue);
  });
}
