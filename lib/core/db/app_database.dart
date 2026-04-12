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

  static const _apiCacheNamespaceLookupIndex = '''
CREATE INDEX IF NOT EXISTS idx_api_cache_namespace_user_access
ON api_cache_entries (namespace, user_scope, last_accessed_ms)
''';

  static const _apiCacheLastAccessedIndex = '''
CREATE INDEX IF NOT EXISTS idx_api_cache_last_accessed
ON api_cache_entries (last_accessed_ms)
''';

  static const _featureCacheNamespaceLookupIndex = '''
CREATE INDEX IF NOT EXISTS idx_feature_cache_namespace_access
ON feature_cache_entries (namespace, last_accessed_ms)
''';

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createCacheIndexes(m);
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
      if (from < 5) {
        await _createCacheIndexes(m);
      }
    },
  );

  Future<void> _createCacheIndexes(Migrator _) async {
    await customStatement(_apiCacheNamespaceLookupIndex);
    await customStatement(_apiCacheLastAccessedIndex);
    await customStatement(_featureCacheNamespaceLookupIndex);
  }
}

final appDatabaseSingleton = AppDatabase();

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return appDatabaseSingleton;
});
