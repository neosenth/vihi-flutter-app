import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/profile_repository.dart';
import '../../domain/entities/viewer_profile_data.dart';

/// Fetches a user's profile by ID for the profile viewer screen.
/// Returns null while loading or on error (caller should check AsyncValue).
final viewerProfileProvider = FutureProvider.family<ViewerProfileData?, String>(
  (ref, userId) async {
    if (userId.isEmpty) return null;
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.getUserProfile(userId);
    return result.isSuccess ? result.data : null;
  },
);
