import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/profile_repository.dart';

/// Current user profile from GetMe. Used by profile tab and edit profile screen.
/// Invalidate after updateUser, uploadAvatar, or updateUsername so UI refetches.
/// When not authenticated, returns null without calling API.
final currentUserProfileProvider = FutureProvider.autoDispose<User?>((
  ref,
) async {
  final auth = await ref.watch(authStateProvider.future);
  if (auth.status != AuthStatus.authenticated) {
    return null;
  }
  final repo = ref.read(profileRepositoryProvider);
  final result = await repo.getMe();
  if (!result.isSuccess || result.data == null) {
    return null;
  }
  return result.data!.user;
});
