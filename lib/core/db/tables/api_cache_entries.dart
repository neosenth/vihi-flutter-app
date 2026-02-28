import 'package:drift/drift.dart';

class ApiCacheEntries extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get namespace => text()();
  TextColumn get userScope => text()();
  TextColumn get payload => text()();
  IntColumn get savedAtMs => integer()();
  IntColumn get ttlMs => integer()();
  IntColumn get version => integer()();
  IntColumn get sizeBytes => integer()();
  IntColumn get lastAccessedMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}
