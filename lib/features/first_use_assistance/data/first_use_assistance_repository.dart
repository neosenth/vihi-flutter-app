import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../domain/first_use_intent.dart';

class FirstUseAssistanceState {
  const FirstUseAssistanceState({
    required this.roleChoiceSeen,
    required this.selectedIntent,
    required this.clientIntroSeen,
    required this.proIntroSeen,
  });

  final bool roleChoiceSeen;
  final FirstUseIntent selectedIntent;
  final bool clientIntroSeen;
  final bool proIntroSeen;

  bool get isPending => !roleChoiceSeen;

  static const initial = FirstUseAssistanceState(
    roleChoiceSeen: false,
    selectedIntent: FirstUseIntent.none,
    clientIntroSeen: false,
    proIntroSeen: false,
  );
}

class FirstUseAssistanceRepository {
  const FirstUseAssistanceRepository(this._database);

  static const _roleChoiceSeenKey = 'first_use.v1.role_choice_seen';
  static const _selectedIntentKey = 'first_use.v1.selected_intent';
  static const _clientIntroSeenKey = 'first_use.v1.client_intro_seen';
  static const _proIntroSeenKey = 'first_use.v1.pro_intro_seen';
  static const _surfaceSeenPrefix = 'first_use.v1.surface_seen';

  final AppDatabase _database;

  Future<FirstUseAssistanceState> load() async {
    final roleChoiceSeen = await _readBool(_roleChoiceSeenKey);
    final selectedIntentEntry = await _database.preferencesDao.getEntry(
      _selectedIntentKey,
    );
    final clientIntroSeen = await _readBool(_clientIntroSeenKey);
    final proIntroSeen = await _readBool(_proIntroSeenKey);
    return FirstUseAssistanceState(
      roleChoiceSeen: roleChoiceSeen,
      selectedIntent: FirstUseIntent.fromStorageValue(
        selectedIntentEntry?.stringValue,
      ),
      clientIntroSeen: clientIntroSeen,
      proIntroSeen: proIntroSeen,
    );
  }

  Future<void> selectIntent(FirstUseIntent intent) async {
    await _database.preferencesDao.setBool(_roleChoiceSeenKey, true);
    await _database.preferencesDao.setString(
      _selectedIntentKey,
      intent.storageValue,
    );
  }

  Future<void> returnToRoleChoice() async {
    await _database.preferencesDao.remove(_roleChoiceSeenKey);
    await _database.preferencesDao.remove(_selectedIntentKey);
  }

  Future<void> markClientIntroSeen() {
    return _database.preferencesDao.setBool(_clientIntroSeenKey, true);
  }

  Future<void> markProIntroSeen() {
    return _database.preferencesDao.setBool(_proIntroSeenKey, true);
  }

  Future<bool> hasSeenSurface(String surfaceId) {
    return _readBool(_surfaceKey(surfaceId));
  }

  Future<void> markSurfaceSeen(String surfaceId) {
    return _database.preferencesDao.setBool(_surfaceKey(surfaceId), true);
  }

  Future<void> reset() async {
    await _database.preferencesDao.remove(_roleChoiceSeenKey);
    await _database.preferencesDao.remove(_selectedIntentKey);
    await _database.preferencesDao.remove(_clientIntroSeenKey);
    await _database.preferencesDao.remove(_proIntroSeenKey);
    await _database.preferencesDao.removeByPrefix('$_surfaceSeenPrefix.');
  }

  Future<bool> _readBool(String key) async {
    final entry = await _database.preferencesDao.getEntry(key);
    return entry?.boolValue == 1;
  }

  String _surfaceKey(String surfaceId) {
    final normalized = surfaceId.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9_.-]+'),
      '_',
    );
    return '$_surfaceSeenPrefix.${normalized.isEmpty ? 'unknown' : normalized}';
  }
}

final firstUseAssistanceRepositoryProvider =
    Provider<FirstUseAssistanceRepository>((ref) {
      return FirstUseAssistanceRepository(ref.watch(appDatabaseProvider));
    });
