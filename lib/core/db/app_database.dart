import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/api_cache_dao.dart';
import 'daos/chat_outbox_dao.dart';
import 'daos/feature_cache_dao.dart';
import 'daos/preferences_dao.dart';
import 'tables/api_cache_entries.dart';
import 'tables/chat_outbox_entries.dart';
import 'tables/feature_cache_entries.dart';
import 'tables/preference_entries.dart';
import 'tables/offline_actions.dart';
import 'daos/offline_actions_dao.dart';

part 'app_database.g.dart';

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'vihi_app_drift.db'));
    return NativeDatabase(file);
  });
}

@DriftDatabase(
  tables: [
    ApiCacheEntries,
    ChatOutboxEntries,
    FeatureCacheEntries,
    PreferenceEntries,
    OfflineActions,
  ],
  daos: [
    ApiCacheDao,
    ChatOutboxDao,
    FeatureCacheDao,
    PreferencesDao,
    OfflineActionsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(offlineActions);
      }
      if (from < 3) {
        await m.deleteTable('offline_actions');
        await m.createTable(offlineActions);
      }
      if (from < 4) {
        await m.createTable(chatOutboxEntries);
      }
    },
  );
}

final appDatabaseSingleton = AppDatabase();

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return appDatabaseSingleton;
});
