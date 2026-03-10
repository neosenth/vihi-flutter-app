import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/api_cache_dao.dart';
import 'daos/feature_cache_dao.dart';
import 'daos/preferences_dao.dart';
import 'tables/api_cache_entries.dart';
import 'tables/feature_cache_entries.dart';
import 'tables/preference_entries.dart';

part 'app_database.g.dart';

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'vihi_app_drift.db'));
    return NativeDatabase(file);
  });
}

@DriftDatabase(
  tables: [ApiCacheEntries, FeatureCacheEntries, PreferenceEntries],
  daos: [ApiCacheDao, FeatureCacheDao, PreferencesDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Future migrations.
    },
  );
}

final appDatabaseSingleton = AppDatabase();

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return appDatabaseSingleton;
});
