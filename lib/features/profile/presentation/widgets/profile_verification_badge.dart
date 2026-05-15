import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/dialogs/app_alert_dialog.dart';
import '../../../verification/presentation/providers/public_verification_provider.dart';

class ProfileVerifiedName extends ConsumerWidget {
  const ProfileVerifiedName({
    super.key,
    required this.userId,
    required this.name,
    this.style,
    this.maxLines = 1,
  });

  final String userId;
  final String name;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verification = ref.watch(publicUserVerificationProvider(userId));
    final publicVerification = verification.asData?.value;
    final showGovernmentBadge =
        publicVerification?.governmentIdVerified == true ||
        publicVerification?.badgeState ==
            verificationv1
                .VerificationBadgeState
                .VERIFICATION_BADGE_STATE_GOVERNMENT_ID_VERIFIED;

    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            name,
            style: style,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (showGovernmentBadge) ...[
          const SizedBox(width: AppSpacing.xs),
          const _GovernmentIdVerifiedBadge(),
        ],
      ],
    );
  }
}

class _GovernmentIdVerifiedBadge extends StatelessWidget {
  const _GovernmentIdVerifiedBadge();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Tooltip(
      message: l10n.profileGovernmentIdVerifiedTitle,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: () => AppAlertDialog.show(
            context,
            title: l10n.profileGovernmentIdVerifiedTitle,
            message: l10n.profileGovernmentIdVerifiedMessage,
            confirmLabel: l10n.ok,
            barrierDismissible: true,
          ),
          radius: 18,
          child: Semantics(
            button: true,
            label: l10n.profileGovernmentIdVerifiedTitle,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 15,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
