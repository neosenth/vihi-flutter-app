import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/permission_service.dart';

typedef NotificationPermissionRequester =
    Future<PermissionRequestOutcome> Function(
      BuildContext context, {
      PermissionDeniedRationale? deniedRationale,
      PermissionRequestTrigger trigger,
    });

final notificationPermissionAutoPromptDelayProvider = Provider<Duration>((ref) {
  return const Duration(seconds: 20);
});

final notificationPermissionStatusProvider =
    FutureProvider.autoDispose<PermissionAccessStatus>((ref) {
      return PermissionService.getStatus(AppPermissionKind.notification);
    });

final notificationPermissionRequesterProvider =
    Provider<NotificationPermissionRequester>((ref) {
      return (
        BuildContext context, {
        PermissionDeniedRationale? deniedRationale,
        PermissionRequestTrigger trigger =
            PermissionRequestTrigger.userInitiated,
      }) {
        return PermissionService.requestPermission(
          context,
          kind: AppPermissionKind.notification,
          trigger: trigger,
          deniedRationale: deniedRationale,
        );
      };
    });
