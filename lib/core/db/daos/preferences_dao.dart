import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/preference_entries.dart';

part 'preferences_dao.g.dart';

@DriftAccessor(tables: [PreferenceEntries])
class PreferencesDao extends DatabaseAccessor<AppDatabase>
    with _$PreferencesDaoMixin {
  PreferencesDao(super.db);

  Future<PreferenceEntry?> getEntry(String key) {
    return (select(
      preferenceEntries,
    )..where((t) => t.prefKey.equals(key))).getSingleOrNull();
  }

  Future<void> setString(String key, String value) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await into(preferenceEntries).insertOnConflictUpdate(
      PreferenceEntriesCompanion.insert(
        prefKey: key,
        stringValue: Value(value),
        intValue: const Value(null),
        boolValue: const Value(null),
        savedAtMs: now,
      ),
    );
  }

  Future<void> setInt(String key, int value) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await into(preferenceEntries).insertOnConflictUpdate(
      PreferenceEntriesCompanion.insert(
        prefKey: key,
        stringValue: const Value(null),
        intValue: Value(value),
        boolValue: const Value(null),
        savedAtMs: now,
      ),
    );
  }

  Future<void> setBool(String key, bool value) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await into(preferenceEntries).insertOnConflictUpdate(
      PreferenceEntriesCompanion.insert(
        prefKey: key,
        stringValue: const Value(null),
        intValue: const Value(null),
        boolValue: Value(value ? 1 : 0),
        savedAtMs: now,
      ),
    );
  }

  Future<void> remove(String key) async {
    await (delete(preferenceEntries)..where((t) => t.prefKey.equals(key))).go();
  }

  Future<void> removeByPrefix(String prefix) async {
    if (prefix.isEmpty) return;
    await customStatement(
      "DELETE FROM preference_entries WHERE pref_key LIKE ? ESCAPE '\\'",
      ['${_escapeLikePattern(prefix)}%'],
    );
  }

  Future<void> clearAll() => delete(preferenceEntries).go();

  String _escapeLikePattern(String value) {
    return value
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }
}
