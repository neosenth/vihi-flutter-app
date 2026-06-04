import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/vihi_button.dart';

Future<void> showAcceptedChatSafetyPrimerSheet(
  BuildContext context, {
  required bool isClient,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _AcceptedChatSafetyPrimerSheet(isClient: isClient),
  );
}

class _AcceptedChatSafetyPrimerSheet extends StatelessWidget {
  const _AcceptedChatSafetyPrimerSheet({required this.isClient});

  final bool isClient;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final isCompact = size.width < 360 || textScale > 1.2;
    final horizontalPadding = isCompact
        ? 18.0
        : AppSpacing.pagePaddingHorizontal;
    final maxSheetHeight = size.height * 0.86;
    final steps = isClient
        ? [
            _PrimerStep(
              icon: Iconsax.user_copy,
              title: context.l10n.acceptedChatSafetyClientStep1Title,
              body: context.l10n.acceptedChatSafetyClientStep1Body,
            ),
            _PrimerStep(
              icon: Iconsax.wallet_3_copy,
              title: context.l10n.acceptedChatSafetyClientStep2Title,
              body: context.l10n.acceptedChatSafetyClientStep2Body,
            ),
            _PrimerStep(
              icon: Iconsax.shield_tick_copy,
              title: context.l10n.acceptedChatSafetyClientStep3Title,
              body: context.l10n.acceptedChatSafetyClientStep3Body,
            ),
          ]
        : [
            _PrimerStep(
              icon: Iconsax.message_copy,
              title: context.l10n.acceptedChatSafetyProStep1Title,
              body: context.l10n.acceptedChatSafetyProStep1Body,
            ),
            _PrimerStep(
              icon: Iconsax.tick_circle_copy,
              title: context.l10n.acceptedChatSafetyProStep2Title,
              body: context.l10n.acceptedChatSafetyProStep2Body,
            ),
            _PrimerStep(
              icon: Iconsax.shield_tick_copy,
              title: context.l10n.acceptedChatSafetyProStep3Title,
              body: context.l10n.acceptedChatSafetyProStep3Body,
            ),
          ];

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          12,
          horizontalPadding,
          mediaQuery.padding.bottom + (isCompact ? 14 : 20),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              SizedBox(height: isCompact ? 18 : 24),
              Text(
                context.l10n.acceptedChatSafetyTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: isCompact ? 20 : null,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: isCompact ? 14 : 18),
              ...steps.map(
                (step) => Padding(
                  padding: EdgeInsets.only(bottom: isCompact ? 12 : 14),
                  child: _PrimerStepRow(step: step, compact: isCompact),
                ),
              ),
              const SizedBox(height: 8),
              VihiButton(
                text: context.l10n.acceptedChatSafetyGotIt,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimerStep {
  const _PrimerStep({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

class _PrimerStepRow extends StatelessWidget {
  const _PrimerStepRow({required this.step, required this.compact});

  final _PrimerStep step;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconSize = compact ? 42.0 : 46.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1EA),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            step.icon,
            color: AppColors.primary,
            size: compact ? 22 : 24,
          ),
        ),
        SizedBox(width: compact ? 12 : 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: compact ? 15 : null,
                  height: 1.2,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                step.body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: compact ? 13.5 : null,
                  height: 1.32,
                  letterSpacing: 0,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
