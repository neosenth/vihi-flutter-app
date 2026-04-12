import 'package:flutter/material.dart';

import '../../../interaction/presentation/widgets/unified_share_sheet.dart';

class ShareProfileBottomSheet {
  const ShareProfileBottomSheet._();

  static Future<void> show(
    BuildContext context, {
    required String userId,
    required String username,
  }) {
    return UnifiedShareSheet.showForProfile(
      context,
      userId: userId,
      username: username,
    );
  }
}
