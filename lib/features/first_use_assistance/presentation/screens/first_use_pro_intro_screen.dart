import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/first_use_assistance_provider.dart';

const _proHeroAsset = 'assets/images/first_use_pro_intro_male_mascot_clipboard_cash.png';
const _introInk = Color(0xFF08111F);
const _introBody = Color(0xFF4A5874);
const _introBlue = Color(0xFF1768F2);

class FirstUseProIntroScreen extends ConsumerWidget {
  const FirstUseProIntroScreen({super.key});

  Future<void> _continue(BuildContext context, WidgetRef ref) async {
    await ref.read(firstUseAssistanceProvider.notifier).markProIntroSeen();
    if (!context.mounted) return;
    context.go(AppRoutes.feed);
  }

  Future<void> _goBack(BuildContext context, WidgetRef ref) async {
    await ref.read(firstUseAssistanceProvider.notifier).returnToRoleChoice();
    if (!context.mounted) return;
    context.go(AppRoutes.firstUse);
  }

  Future<void> _skip(BuildContext context, WidgetRef ref) async {
    await ref.read(firstUseAssistanceProvider.notifier).markProIntroSeen();
    if (!context.mounted) return;
    context.go(AppRoutes.feed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        unawaited(_goBack(context, ref));
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final isShort = constraints.maxHeight < 760;
              final isVeryShort = constraints.maxHeight < 680;
              final isTight = constraints.maxHeight < 730;
              final hasLargeText = textScale > 1.2;
              final isCompact = isShort || hasLargeText;
              final horizontalPadding = constraints.maxWidth < 360
                  ? 18.0
                  : 24.0;
              final heroHeight = isVeryShort || hasLargeText
                  ? 200.0
                  : isTight
                  ? 230.0
                  : isShort
                  ? 260.0
                  : 315.0;
              final titleFontSize = isVeryShort || hasLargeText
                  ? 27.0
                  : isShort
                  ? 29.0
                  : 32.0;
              final subtitleFontSize = isCompact ? 14.5 : 15.5;
              final contentTopPadding = isVeryShort
                  ? 2.0
                  : isTight
                  ? 8.0
                  : isShort || hasLargeText
                  ? 18.0
                  : 28.0;
              final bottomInset = MediaQuery.paddingOf(context).bottom;
              final ctaBottom = bottomInset + (isCompact ? 12.0 : 18.0);
              final ctaReservedHeight = ctaBottom + 56.0 + 14.0;
              final skipTop = isVeryShort
                  ? 8.0
                  : isTight
                  ? 14.0
                  : 20.0;

              return Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        contentTopPadding,
                        horizontalPadding,
                        ctaReservedHeight,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 24),
                              _ProIllustration(height: heroHeight),
                              SizedBox(height: isCompact ? 10 : 14),
                              Text(
                                context.l10n.firstUseProIntroTitle,
                                textAlign: TextAlign.center,
                                style: textTheme.headlineLarge?.copyWith(
                                  color: _introInk,
                                  fontSize: titleFontSize,
                                  height: 1.1,
                                  letterSpacing: 0,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                context.l10n.firstUseProIntroBody,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: subtitleFontSize,
                                  height: 1.35,
                                  letterSpacing: 0,
                                  color: _introBody,
                                ),
                              ),
                              SizedBox(height: isCompact ? 18 : 22),
                              _TrustCard(
                                compact: isCompact,
                                title: context.l10n.firstUseProTrustTitle,
                                body: context.l10n.firstUseProTrustBody,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: skipTop,
                    left: horizontalPadding,
                    child: TextButton(
                      onPressed: () => unawaited(_goBack(context, ref)),
                      style: TextButton.styleFrom(
                        foregroundColor: _introBlue,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: textTheme.labelLarge?.copyWith(
                          letterSpacing: 0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Iconsax.arrow_left_2_copy, size: 18),
                          const SizedBox(width: 4),
                          Text(context.l10n.back),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: skipTop,
                    right: horizontalPadding,
                    child: TextButton(
                      onPressed: () => _skip(context, ref),
                      style: TextButton.styleFrom(
                        foregroundColor: _introBlue,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: textTheme.labelLarge?.copyWith(
                          letterSpacing: 0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(context.l10n.skip),
                          const SizedBox(width: 4),
                          const Icon(Iconsax.arrow_right_3_copy, size: 18),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: horizontalPadding,
                    right: horizontalPadding,
                    bottom: ctaBottom,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: VihiButton(
                          text: context.l10n.firstUseProCta,
                          icon: Iconsax.briefcase_copy,
                          onPressed: () => _continue(context, ref),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProIllustration extends StatelessWidget {
  const _ProIllustration({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Image.asset(
        _proHeroAsset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) =>
            const _FallbackProIllustration(),
      ),
    );
  }
}

class _FallbackProIllustration extends StatelessWidget {
  const _FallbackProIllustration();

  @override
  Widget build(BuildContext context) {
    return const FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 320,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _FallbackIntroCircle(),
            _FallbackBriefcaseBubble(),
            Positioned(
              right: 48,
              top: 34,
              child: Icon(Iconsax.star_copy, color: _introBlue, size: 34),
            ),
            Positioned(
              left: 48,
              bottom: 42,
              child: Icon(
                Iconsax.message_copy,
                color: AppColors.primary,
                size: 40,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FallbackIntroCircle extends StatelessWidget {
  const _FallbackIntroCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFFFF1EA),
      ),
    );
  }
}

class _FallbackBriefcaseBubble extends StatelessWidget {
  const _FallbackBriefcaseBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 116,
      height: 116,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: const Icon(
        Iconsax.briefcase_copy,
        size: 54,
        color: AppColors.primary,
      ),
    );
  }
}

class _TrustCard extends StatelessWidget {
  const _TrustCard({
    required this.compact,
    required this.title,
    required this.body,
  });

  final bool compact;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(22);
    final iconSize = compact ? 54.0 : 62.0;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8F4),
            borderRadius: borderRadius,
            border: Border.all(color: const Color(0xFFFFD9C7)),
          ),
          child: Padding(
            padding: compact
                ? const EdgeInsets.all(14)
                : const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: const Icon(
                    Iconsax.shield_tick_copy,
                    color: AppColors.primary,
                    size: 30,
                  ),
                ),
                SizedBox(width: compact ? 12 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: _introInk,
                          fontSize: compact ? 18 : 20,
                          height: 1.15,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        body,
                        maxLines: compact ? 4 : 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: _introBody,
                          fontSize: compact ? 14 : 15,
                          height: 1.28,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
