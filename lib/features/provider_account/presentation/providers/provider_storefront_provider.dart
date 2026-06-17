import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../data/repositories/provider_account_repository.dart';

/// Public provider storefront for [userId]. Resolves to the PublicUser (with
/// its provider facet) or null when the user isn't a provider. Throws on a
/// transport/load error so the screen can show a retry state.
final providerStorefrontProvider = FutureProvider.autoDispose
    .family<userv1.PublicUser?, String>((ref, userId) async {
      if (userId.trim().isEmpty) return null;
      final result = await ref
          .read(providerAccountRepositoryProvider)
          .getProviderStorefront(userId.trim());
      if (!result.isSuccess) {
        throw Exception(result.error ?? 'Failed to load storefront');
      }
      return result.data;
    });
