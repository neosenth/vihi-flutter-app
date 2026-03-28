import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../db/app_database.dart';
import '../db/daos/offline_actions_dao.dart';
import 'sync_manager.dart';

class ActionQueueService {
  ActionQueueService({
    required OfflineActionsDao offlineActionsDao,
    required SyncManager syncManager,
    Connectivity? connectivity,
  }) : _offlineActionsDao = offlineActionsDao,
       _syncManager = syncManager,
       _connectivity = connectivity ?? Connectivity();

  final OfflineActionsDao _offlineActionsDao;
  final SyncManager _syncManager;
  final Connectivity _connectivity;

  Future<void> queueAction({
    required String subjectId,
    required String actionType,
    Map<String, dynamic>? payload,
  }) async {
    await _offlineActionsDao.insertAction(
      OfflineActionsCompanion.insert(
        subjectId: subjectId,
        actionType: actionType,
        payload: Value(payload != null ? jsonEncode(payload) : null),
      ),
    );

    // Try to sync immediately if online
    final result = await _connectivity.checkConnectivity();
    final isOnline = result.any((r) => r != ConnectivityResult.none);
    if (isOnline) {
      // ignore: unawaited_futures
      _syncManager.sync();
    }
  }
}

final actionQueueServiceProvider = Provider<ActionQueueService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final syncManager = ref.watch(syncManagerProvider);
  return ActionQueueService(
    offlineActionsDao: db.offlineActionsDao,
    syncManager: syncManager,
  );
});
