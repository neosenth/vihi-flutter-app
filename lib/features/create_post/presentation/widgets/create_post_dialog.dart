import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../providers/video_post_provider.dart';
import '../../domain/entities/create_post_flow.dart';

const _createPostVideoBlue = Color(0xFF1768F2);

class CreatePostDialog extends StatelessWidget {
  const CreatePostDialog({super.key});

  static Future<void> show(BuildContext context) async {
    if (!context.mounted) return;

    final container = ProviderScope.containerOf(context, listen: false);
    final isPostInProgress = container.read(videoPostProvider).isPostInProgress;
    if (isPostInProgress) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.createPostInProgressMessage)),
        );
      }
      return;
    }

    final result = await showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => const CreatePostDialog(),
    );

    if (context.mounted && result is Map) {
      final lockNow = ProviderScope.containerOf(
        context,
        listen: false,
      ).read(videoPostProvider).isPostInProgress;
      if (lockNow) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.createPostInProgressMessage)),
        );
        return;
      }
      final isTask = result['isTask'] ?? false;
      final flowKind = PostFlowKind.fromIsGig(isTask);
      context.push(
        AppRoutes.addPost,
        extra: AddPostRouteArgs(isPicker: true, flowKind: flowKind),
      );
    }
  }

  Future<void> _handlePostSelection(BuildContext context, bool isTask) async {
    if (context.mounted) {
      Navigator.pop(context, {'isTask': isTask});
    }
  }

  Future<void> _showHelp(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => const _CreatePostHelpDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final typography = theme.extension<AppTypographyData>();
    final maxDialogHeight = (MediaQuery.sizeOf(context).height - 48)
        .clamp(320.0, 640.0)
        .toDouble();
    final titleStyle =
        (typography?.h6 ?? theme.textTheme.titleLarge ?? const TextStyle())
            .copyWith(color: AppColors.textPrimary);
    final secondaryActionStyle =
        (typography?.buttonMedium ??
                theme.textTheme.labelLarge ??
                const TextStyle())
            .copyWith(color: AppColors.textSecondary);

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 390,
            maxHeight: maxDialogHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.createPostDialogTitle,
                      textAlign: TextAlign.center,
                      style: titleStyle,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _buildOption(
                      context: context,
                      icon: Iconsax.video_copy,
                      color: _createPostVideoBlue,
                      title: l10n.createPostNormalOptionTitle,
                      subtitle: l10n.createPostNormalOptionSubtitle,
                      onTap: () => _handlePostSelection(context, false),
                    ),
                    const SizedBox(height: 10),
                    _buildOption(
                      context: context,
                      icon: Iconsax.briefcase_copy,
                      color: AppColors.primary,
                      title: l10n.createPostGigOptionTitle,
                      subtitle: l10n.createPostGigOptionSubtitle,
                      onTap: () => _handlePostSelection(context, true),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Align(
                      alignment: Alignment.center,
                      child: OutlinedButton.icon(
                        onPressed: () => _showHelp(context),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: AppColors.textSecondary,
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: secondaryActionStyle,
                          side: BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull,
                            ),
                          ),
                        ),
                        icon: const Icon(Iconsax.info_circle_copy, size: 18),
                        label: Text(l10n.createPostHelpMeChoose),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final typography = theme.extension<AppTypographyData>();
    final titleStyle =
        (typography?.labelLarge ??
                theme.textTheme.titleSmall ??
                const TextStyle())
            .copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            );
    final subtitleStyle =
        (typography?.caption ?? theme.textTheme.bodySmall ?? const TextStyle())
            .copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              height: 1.32,
            );
    final borderRadius = BorderRadius.circular(AppSpacing.radiusLg);

    return VihiPressable(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.055),
        borderRadius: borderRadius,
        border: Border.all(color: color.withValues(alpha: 0.22), width: 1.2),
      ),
      borderRadius: borderRadius,
      tone: VihiPressableTone.custom,
      overlayBaseColor: color,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: color.withValues(alpha: 0.18)),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: subtitleStyle,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(Iconsax.arrow_right_2_copy, color: color, size: 20),
        ],
      ),
    );
  }
}

class _CreatePostHelpDialog extends StatelessWidget {
  const _CreatePostHelpDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final typography = theme.extension<AppTypographyData>();
    final maxDialogHeight = (MediaQuery.sizeOf(context).height - 48)
        .clamp(320.0, 680.0)
        .toDouble();
    final titleStyle =
        (typography?.h6 ?? theme.textTheme.titleLarge ?? const TextStyle())
            .copyWith(color: AppColors.textPrimary);
    final buttonStyle =
        (typography?.buttonMedium ??
                theme.textTheme.labelLarge ??
                const TextStyle())
            .copyWith(color: AppColors.textOnPrimary);

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 430,
            maxHeight: maxDialogHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.createPostHelpTitle,
                    textAlign: TextAlign.center,
                    style: titleStyle,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _HelpChoiceCard(
                            icon: Iconsax.video_copy,
                            color: _createPostVideoBlue,
                            title: l10n.createPostHelpShareVideoTitle,
                            body: l10n.createPostHelpShareVideoBody,
                            examplesLabel: l10n.createPostHelpExamplesLabel,
                            examples: l10n.createPostHelpShareVideoExamples,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _HelpChoiceCard(
                            icon: Iconsax.briefcase_copy,
                            color: AppColors.primary,
                            title: l10n.createPostHelpRequestHelpTitle,
                            body: l10n.createPostHelpRequestHelpBody,
                            examplesLabel: l10n.createPostHelpExamplesLabel,
                            examples: l10n.createPostHelpRequestHelpExamples,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: AppSpacing.buttonHeight,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textOnPrimary,
                        textStyle: buttonStyle,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusFull,
                          ),
                        ),
                      ),
                      child: Text(l10n.ok),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpChoiceCard extends StatelessWidget {
  const _HelpChoiceCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.examplesLabel,
    required this.examples,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final String examplesLabel;
  final String examples;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typography = theme.extension<AppTypographyData>();
    final titleStyle =
        (typography?.labelLarge ??
                theme.textTheme.titleSmall ??
                const TextStyle())
            .copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            );
    final bodyStyle =
        (typography?.caption ?? theme.textTheme.bodySmall ?? const TextStyle())
            .copyWith(color: AppColors.textSecondary, height: 1.38);
    final examplesLabelStyle =
        (typography?.labelMedium ??
                theme.textTheme.labelMedium ??
                const TextStyle())
            .copyWith(color: color, fontWeight: FontWeight.w700);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(icon, color: color, size: 23),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: titleStyle),
                      const SizedBox(height: AppSpacing.xs),
                      Text(body, style: bodyStyle),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(examplesLabel, style: examplesLabelStyle),
                    const SizedBox(height: AppSpacing.xs),
                    Text(examples, style: bodyStyle),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
