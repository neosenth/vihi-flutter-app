import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/offline_actions.dart';

part 'offline_actions_dao.g.dart';

@DriftAccessor(tables: [OfflineActions])
class OfflineActionsDao extends DatabaseAccessor<AppDatabase>
    with _$OfflineActionsDaoMixin {
  OfflineActionsDao(super.db);

  Future<int> insertAction(OfflineActionsCompanion action) =>
      into(offlineActions).insert(action);

  Future<List<OfflineAction>> getAllActions() => select(offlineActions).get();

  Future<void> deleteAction(int id) =>
      (delete(offlineActions)..where((t) => t.id.equals(id))).go();

  Future<void> clearActions() => delete(offlineActions).go();
}
