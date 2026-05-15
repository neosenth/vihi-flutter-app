import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;

import '../../data/repositories/verification_repository.dart';

final publicUserVerificationProvider = FutureProvider.autoDispose
    .family<verificationv1.PublicUserVerification?, String>((
      ref,
      userId,
    ) async {
      final trimmedUserId = userId.trim();
      if (trimmedUserId.isEmpty) return null;

      final result = await ref
          .read(verificationRepositoryProvider)
          .getUserPublicVerification(trimmedUserId);
      if (!result.isSuccess) return null;
      return result.data;
    });
