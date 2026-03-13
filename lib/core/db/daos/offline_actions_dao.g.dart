// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_actions_dao.dart';

// ignore_for_file: type=lint
mixin _$OfflineActionsDaoMixin on DatabaseAccessor<AppDatabase> {
  $OfflineActionsTable get offlineActions => attachedDatabase.offlineActions;
  OfflineActionsDaoManager get managers => OfflineActionsDaoManager(this);
}

class OfflineActionsDaoManager {
  final _$OfflineActionsDaoMixin _db;
  OfflineActionsDaoManager(this._db);
  $$OfflineActionsTableTableManager get offlineActions =>
      $$OfflineActionsTableTableManager(
        _db.attachedDatabase,
        _db.offlineActions,
      );
}
