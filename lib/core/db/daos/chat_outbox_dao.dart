import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/chat_outbox_entries.dart';

part 'chat_outbox_dao.g.dart';

@DriftAccessor(tables: [ChatOutboxEntries])
class ChatOutboxDao extends DatabaseAccessor<AppDatabase>
    with _$ChatOutboxDaoMixin {
  ChatOutboxDao(super.db);

  Future<int> insertEntry(ChatOutboxEntriesCompanion entry) =>
      into(chatOutboxEntries).insert(entry);

  Stream<List<ChatOutboxEntry>> watchEntriesForOwner(String ownerUserId) {
    final normalizedOwnerUserId = ownerUserId.trim();
    return (select(chatOutboxEntries)
          ..where((t) => t.ownerUserId.equals(normalizedOwnerUserId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt),
            (t) => OrderingTerm(expression: t.id),
          ]))
        .watch();
  }

  Future<List<ChatOutboxEntry>> getDueEntriesForOwner(
    String ownerUserId,
    DateTime now,
  ) {
    final normalizedOwnerUserId = ownerUserId.trim();
    return (select(chatOutboxEntries)
          ..where(
            (t) =>
                t.ownerUserId.equals(normalizedOwnerUserId) &
                (t.status.equals('queued') |
                    (t.status.equals('retry_waiting') &
                        t.nextRetryAt.isSmallerOrEqualValue(now))),
          )
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt),
            (t) => OrderingTerm(expression: t.id),
          ]))
        .get();
  }

  Future<ChatOutboxEntry?> findByLocalMessageId(
    String ownerUserId,
    String localMessageId,
  ) {
    final normalizedOwnerUserId = ownerUserId.trim();
    final normalizedLocalMessageId = localMessageId.trim();
    return (select(chatOutboxEntries)
          ..where(
            (t) =>
                t.ownerUserId.equals(normalizedOwnerUserId) &
                t.localMessageId.equals(normalizedLocalMessageId),
          ))
        .getSingleOrNull();
  }

  Future<ChatOutboxEntry?> getEntryById(int id) {
    return (select(chatOutboxEntries)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> updateEntryById(
    int id,
    ChatOutboxEntriesCompanion entry,
  ) async {
    await (update(chatOutboxEntries)..where((t) => t.id.equals(id))).write(
      entry,
    );
  }

  Future<void> deleteEntryById(int id) async {
    await (delete(chatOutboxEntries)..where((t) => t.id.equals(id))).go();
  }

  Future<void> recoverInterruptedEntries(String ownerUserId) async {
    final normalizedOwnerUserId = ownerUserId.trim();
    await (update(chatOutboxEntries)
          ..where(
            (t) =>
                t.ownerUserId.equals(normalizedOwnerUserId) &
                t.status.equals('active'),
          ))
        .write(
          ChatOutboxEntriesCompanion(
            status: const Value('queued'),
            progress: const Value(0.0),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<DateTime?> getNextRetryAtForOwner(String ownerUserId) async {
    final normalizedOwnerUserId = ownerUserId.trim();
    final row = await (selectOnly(chatOutboxEntries)
          ..addColumns([chatOutboxEntries.nextRetryAt])
          ..where(
            chatOutboxEntries.ownerUserId.equals(normalizedOwnerUserId) &
                chatOutboxEntries.status.equals('retry_waiting'),
          )
          ..orderBy([
            OrderingTerm(expression: chatOutboxEntries.nextRetryAt),
          ])
          ..limit(1))
        .getSingleOrNull();
    return row?.read(chatOutboxEntries.nextRetryAt);
  }

  Future<void> clearEntries() => delete(chatOutboxEntries).go();
}
