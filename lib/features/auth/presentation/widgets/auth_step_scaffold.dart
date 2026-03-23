import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';

class AuthStepScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final String title;
  final String subtitle;
  final String? illustrationAsset;
  final Widget child;
  final Widget? bottomAction;
  final bool hideIllustrationWhenKeyboardVisible;
  final double maxContentWidth;
  final double illustrationHeightCompact;
  final double illustrationHeightRegular;
  final double bottomActionHeight;
  final double bottomActionBottomInset;
  final bool resizeToAvoidBottomInset;

  const AuthStepScaffold({
    super.key,
    this.appBar,
    required this.title,
    required this.subtitle,
    required this.child,
    this.illustrationAsset,
    this.bottomAction,
    this.hideIllustrationWhenKeyboardVisible = true,
    this.maxContentWidth = 460,
    this.illustrationHeightCompact = 160,
    this.illustrationHeightRegular = 200,
    this.bottomActionHeight = AppSpacing.buttonHeight,
    this.bottomActionBottomInset = AppSpacing.xl,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: appBar,
      body: SafeArea(
        top: appBar == null,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mediaQuery = MediaQuery.of(context);
            final safeBottom = mediaQuery.padding.bottom;
            final isKeyboardVisible = mediaQuery.viewInsets.bottom > 0;
            final hasAppBar = appBar != null;
            final isCompact = constraints.maxHeight < 640;
            final isVeryCompact = constraints.maxHeight < 580;
            final showIllustration =
                illustrationAsset != null &&
                (!hideIllustrationWhenKeyboardVisible || !isKeyboardVisible);
            final topSpacing = isKeyboardVisible
                ? AppSpacing.xs
                : hasAppBar
                ? (isVeryCompact
                      ? AppSpacing.xs
                      : isCompact
                      ? AppSpacing.sm
                      : AppSpacing.lg)
                : isVeryCompact
                ? AppSpacing.sm
                : isCompact
                ? AppSpacing.lg
                : AppSpacing.xxl;
            final illustrationHeight = isCompact
                ? (isVeryCompact
                      ? illustrationHeightCompact * 0.65
                      : illustrationHeightCompact * 0.82)
                : illustrationHeightRegular;
            final titleTopSpacing = showIllustration
                ? (isVeryCompact ? AppSpacing.xs : AppSpacing.sm)
                : AppSpacing.xs;
            final contentTopSpacing = hasAppBar && isCompact
                ? AppSpacing.md
                : isVeryCompact
                ? AppSpacing.md
                : AppSpacing.xl;
            final bottomActionTopSpacing = isVeryCompact
                ? AppSpacing.sm
                : AppSpacing.lg;
            final bottomInset =
                safeBottom +
                (bottomAction != null
                    ? (isVeryCompact ? AppSpacing.md : bottomActionBottomInset)
                    : AppSpacing.lg);

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: SizedBox(
                    width: double.infinity,
                    height: constraints.maxHeight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: topSpacing),
                        if (showIllustration)
                          SizedBox(
                            height: illustrationHeight,
                            child: Image.asset(
                              illustrationAsset!,
                              fit: BoxFit.contain,
                            ),
                          ),
                        SizedBox(height: titleTopSpacing),
                        Text(
                          title,
                          style: theme.textTheme.displayLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: contentTopSpacing),
                        Expanded(child: child),
                        if (bottomAction != null) ...[
                          SizedBox(height: bottomActionTopSpacing),
                          SizedBox(
                            height: bottomActionHeight,
                            child: bottomAction,
                          ),
                        ],
                        SizedBox(height: bottomInset),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
