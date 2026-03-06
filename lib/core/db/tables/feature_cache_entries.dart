import 'package:drift/drift.dart';

class FeatureCacheEntries extends Table {
  TextColumn get namespace => text()();
  TextColumn get entryKey => text()();
  TextColumn get payload => text()();
  IntColumn get savedAtMs => integer()();
  IntColumn get ttlMs => integer().nullable()();
  IntColumn get lastAccessedMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {namespace, entryKey};
}
