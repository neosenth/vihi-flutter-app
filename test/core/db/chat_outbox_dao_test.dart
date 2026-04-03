import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/db/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ChatOutboxDao', () {
    late AppDatabase database;

    setUp(() {
      database = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await database.close();
    });

    test('stores entries and surfaces due retries in created order', () async {
      final now = DateTime.now();

      await database.chatOutboxDao.insertEntry(
        ChatOutboxEntriesCompanion.insert(
          ownerUserId: 'viewer-1',
          localMessageId: 'msg-queued',
          messageType: 'text',
          content: const Value('hello'),
          createdAt: Value(now.subtract(const Duration(seconds: 2))),
          updatedAt: Value(now.subtract(const Duration(seconds: 2))),
        ),
      );

      await database.chatOutboxDao.insertEntry(
        ChatOutboxEntriesCompanion.insert(
          ownerUserId: 'viewer-1',
          localMessageId: 'msg-retry',
          messageType: 'text',
          content: const Value('retry me'),
          status: const Value('retry_waiting'),
          nextRetryAt: Value(now.subtract(const Duration(seconds: 1))),
          createdAt: Value(now.subtract(const Duration(seconds: 1))),
          updatedAt: Value(now.subtract(const Duration(seconds: 1))),
        ),
      );

      await database.chatOutboxDao.insertEntry(
        ChatOutboxEntriesCompanion.insert(
          ownerUserId: 'viewer-1',
          localMessageId: 'msg-later',
          messageType: 'text',
          content: const Value('later'),
          status: const Value('retry_waiting'),
          nextRetryAt: Value(now.add(const Duration(minutes: 1))),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );

      final due = await database.chatOutboxDao.getDueEntriesForOwner(
        'viewer-1',
        now,
      );
      expect(due.map((entry) => entry.localMessageId), [
        'msg-queued',
        'msg-retry',
      ]);

      final fetched = await database.chatOutboxDao.findByLocalMessageId(
        'viewer-1',
        'msg-retry',
      );
      expect(fetched?.status, 'retry_waiting');

      await database.chatOutboxDao.recoverInterruptedEntries('viewer-1');
      final nextRetryAt = await database.chatOutboxDao.getNextRetryAtForOwner(
        'viewer-1',
      );
      expect(nextRetryAt, isA<DateTime>());
    });
  });
}
