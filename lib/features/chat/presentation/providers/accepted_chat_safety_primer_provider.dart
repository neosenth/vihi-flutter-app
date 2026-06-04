import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/db/app_database.dart';

class AcceptedChatSafetyPrimerStore {
  const AcceptedChatSafetyPrimerStore(this._database);

  static const _prefix = 'work_safety.v1.accepted_chat_primer_seen';

  final AppDatabase _database;

  Future<bool> hasSeen({
    required String viewerUserId,
    required gigv1.GigWorkflowViewerRole role,
  }) async {
    final entry = await _database.preferencesDao.getEntry(
      _key(viewerUserId: viewerUserId, role: role),
    );
    return entry?.boolValue == 1;
  }

  Future<void> markSeen({
    required String viewerUserId,
    required gigv1.GigWorkflowViewerRole role,
  }) {
    return _database.preferencesDao.setBool(
      _key(viewerUserId: viewerUserId, role: role),
      true,
    );
  }

  String _key({
    required String viewerUserId,
    required gigv1.GigWorkflowViewerRole role,
  }) {
    final normalizedViewer = viewerUserId.trim().isEmpty
        ? 'unknown'
        : viewerUserId.trim();
    final roleSuffix =
        role == gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT
        ? 'client'
        : 'pro';
    return '$_prefix.$normalizedViewer.$roleSuffix';
  }
}

final acceptedChatSafetyPrimerStoreProvider =
    Provider<AcceptedChatSafetyPrimerStore>((ref) {
      return AcceptedChatSafetyPrimerStore(ref.watch(appDatabaseProvider));
    });
