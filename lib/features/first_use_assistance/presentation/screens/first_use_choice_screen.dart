import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/first_use_intent.dart';
import '../providers/first_use_assistance_provider.dart';

const _heroAsset = 'assets/images/first_use_choice_client_pro_mascots_location_pin.png';
const _choiceInk = Color(0xFF08111F);
const _choiceBody = Color(0xFF4A5874);
const _choiceBlue = Color(0xFF1768F2);

class FirstUseChoiceScreen extends ConsumerWidget {
  const FirstUseChoiceScreen({super.key});

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    FirstUseIntent intent,
  ) async {
    await ref.read(firstUseAssistanceProvider.notifier).selectIntent(intent);
    if (!context.mounted) return;
    switch (intent) {
      case FirstUseIntent.getHelp:
        context.go(AppRoutes.firstUseClient);
      case FirstUseIntent.findWork:
        context.go(AppRoutes.firstUsePro);
      case FirstUseIntent.skipped:
      case FirstUseIntent.none:
        context.go(AppRoutes.feed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final isShort = constraints.maxHeight < 760;
            final isVeryShort = constraints.maxHeight < 680;
            final isTight = constraints.maxHeight < 730;
            final isMedium = constraints.maxHeight <= 844;
            final hasLargeText = textScale > 1.2;
            final isCompact = isShort || hasLargeText;
            final horizontalPadding = constraints.maxWidth < 360 ? 18.0 : 24.0;
            final heroHeight = isVeryShort || hasLargeText
                ? 200.0
                : isTight
                ? 230.0
                : isShort
                ? 260.0
                : isMedium
                ? 250.0
                : 315.0;
            final titleFontSize = isVeryShort || hasLargeText
                ? 28.0
                : isShort
                ? 30.0
                : isMedium
                ? 30.0
                : 32.0;
            final subtitleFontSize = isCompact ? 14.5 : 15.5;
            final contentTopPadding = isVeryShort
                ? 2.0
                : isTight
                ? 8.0
                : isShort || hasLargeText
                ? 18.0
                : isMedium
                ? 20.0
                : 28.0;
            final bottomPadding = isCompact ? 12.0 : 18.0;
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
                      bottomPadding,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(height: isCompact || isMedium ? 16 : 24),
                            _HeroIllustration(height: heroHeight),
                            SizedBox(height: isCompact || isMedium ? 10 : 14),
                            Text(
                              context.l10n.firstUseChoiceTitle,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineLarge?.copyWith(
                                color: _choiceInk,
                                fontSize: titleFontSize,
                                height: 1.08,
                                letterSpacing: 0,
                                fontWeight: FontWeight.w800,
                                // Prevent text scaling from inflating size on standard height tests
                              ),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: constraints.maxWidth < 380 ? 0 : 10,
                              ),
                              child: Text(
                                context.l10n.firstUseChoiceSubtitle,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: subtitleFontSize,
                                  height: 1.35,
                                  letterSpacing: 0,
                                  color: _choiceBody,
                                ),
                              ),
                            ),
                            SizedBox(height: isCompact || isMedium ? 20 : 24),
                            _ChoiceCard(
                              key: const ValueKey('first-use-get-help-card'),
                              compact: isCompact,
                              icon: Iconsax.video_play_copy,
                              iconColor: _choiceBlue,
                              iconBackground: const Color(0xFFEAF2FF),
                              title: context.l10n.firstUseGetHelpTitle,
                              body: context.l10n.firstUseGetHelpBody,
                              borderColor: const Color(0xFFD8E6FF),
                              arrowBackground: const Color(0xFFEAF2FF),
                              onTap: () =>
                                  _select(context, ref, FirstUseIntent.getHelp),
                            ),
                            const SizedBox(height: 14),
                            _ChoiceCard(
                              key: const ValueKey('first-use-find-work-card'),
                              compact: isCompact,
                              icon: Iconsax.briefcase_copy,
                              iconColor: AppColors.primary,
                              iconBackground: const Color(0xFFFFF1EA),
                              title: context.l10n.firstUseFindWorkTitle,
                              body: context.l10n.firstUseFindWorkBody,
                              borderColor: const Color(0xFFFFD9C7),
                              arrowBackground: const Color(0xFFFFF1EA),
                              onTap: () => _select(
                                context,
                                ref,
                                FirstUseIntent.findWork,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: skipTop,
                  right: horizontalPadding,
                  child: TextButton(
                    onPressed: () =>
                        _select(context, ref, FirstUseIntent.skipped),
                    style: TextButton.styleFrom(
                      foregroundColor: _choiceBlue,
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
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Image.asset(
        _heroAsset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) =>
            const _FallbackHeroIllustration(),
      ),
    );
  }
}

class _FallbackHeroIllustration extends StatelessWidget {
  const _FallbackHeroIllustration();

  @override
  Widget build(BuildContext context) {
    return const FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 340,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _FallbackCircle(),
            _FallbackVideoBubble(),
            Positioned(
              left: 36,
              top: 32,
              child: _FloatingServiceChip(
                icon: Iconsax.setting_2_copy,
                labelKey: _ServiceChipLabel.acRepair,
              ),
            ),
            Positioned(
              right: 20,
              top: 74,
              child: _FloatingServiceChip(
                icon: Iconsax.home_2_copy,
                labelKey: _ServiceChipLabel.homeCleaning,
              ),
            ),
            Positioned(
              left: 26,
              bottom: 38,
              child: _FloatingServiceChip(
                icon: Iconsax.location_copy,
                labelKey: _ServiceChipLabel.waterPurifier,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FallbackCircle extends StatelessWidget {
  const _FallbackCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 214,
      height: 214,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFEAF2FF),
      ),
    );
  }
}

class _FallbackVideoBubble extends StatelessWidget {
  const _FallbackVideoBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: const Icon(
        Iconsax.video_play_copy,
        color: AppColors.primary,
        size: 48,
      ),
    );
  }
}

enum _ServiceChipLabel { acRepair, homeCleaning, waterPurifier }

class _FloatingServiceChip extends StatelessWidget {
  const _FloatingServiceChip({required this.icon, required this.labelKey});

  final IconData icon;
  final _ServiceChipLabel labelKey;

  @override
  Widget build(BuildContext context) {
    final label = switch (labelKey) {
      _ServiceChipLabel.acRepair => context.l10n.firstUseServiceAcRepair,
      _ServiceChipLabel.homeCleaning =>
        context.l10n.firstUseServiceHomeCleaning,
      _ServiceChipLabel.waterPurifier =>
        context.l10n.firstUseServiceWaterPurifier,
    };

    return Container(
      constraints: const BoxConstraints(maxWidth: 132),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: _choiceBlue, size: 18),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: _choiceInk,
                letterSpacing: 0,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    super.key,
    required this.compact,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.body,
    required this.borderColor,
    required this.arrowBackground,
    required this.onTap,
  });

  final bool compact;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String body;
  final Color borderColor;
  final Color arrowBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconBoxSize = compact ? 58.0 : 70.0;
    final arrowSize = compact ? 38.0 : 42.0;
    final cardPadding = compact
        ? const EdgeInsets.all(14)
        : const EdgeInsets.all(16);
    final borderRadius = BorderRadius.circular(22);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Material(
          color: Colors.white,
          child: InkWell(
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(color: borderColor),
              ),
              child: Padding(
                padding: cardPadding,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: iconBoxSize,
                      height: iconBoxSize,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        icon,
                        color: iconColor,
                        size: compact ? 30 : 34,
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
                              color: _choiceInk,
                              fontSize: compact ? 19 : 21,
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
                              color: _choiceBody,
                              fontSize: compact ? 14 : 15,
                              height: 1.28,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: compact ? 10 : 12),
                    Container(
                      width: arrowSize,
                      height: arrowSize,
                      decoration: BoxDecoration(
                        color: arrowBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Iconsax.arrow_right_copy,
                        color: iconColor,
                        size: 22,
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
}
