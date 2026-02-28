import 'package:drift/drift.dart';

class PreferenceEntries extends Table {
  TextColumn get prefKey => text()();
  TextColumn get stringValue => text().nullable()();
  IntColumn get intValue => integer().nullable()();
  IntColumn get boolValue => integer().nullable()();
  IntColumn get savedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {prefKey};
}
