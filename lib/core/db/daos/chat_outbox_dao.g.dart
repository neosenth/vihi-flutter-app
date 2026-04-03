// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_outbox_dao.dart';

// ignore_for_file: type=lint
mixin _$ChatOutboxDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChatOutboxEntriesTable get chatOutboxEntries =>
      attachedDatabase.chatOutboxEntries;
  ChatOutboxDaoManager get managers => ChatOutboxDaoManager(this);
}

class ChatOutboxDaoManager {
  final _$ChatOutboxDaoMixin _db;
  ChatOutboxDaoManager(this._db);
  $$ChatOutboxEntriesTableTableManager get chatOutboxEntries =>
      $$ChatOutboxEntriesTableTableManager(
        _db.attachedDatabase,
        _db.chatOutboxEntries,
      );
}
