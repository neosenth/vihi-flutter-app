import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi/vihi_wordmark.dart';

/// Shared dark-luxury shell for the auth flow (phone / OTP / set-up-account).
///
/// A beauty-photo hero fades into the themed background with the ViHi wordmark
/// over it. Below: an optional [leadingControl] (e.g. "Change number"), a gold
/// uppercase [eyebrow], a serif [headline], the form [child], and a pinned
/// [primary] pill that rides above the OS keyboard. The hero + wordmark collapse
/// while the keyboard is visible so the form gets the room (mirrors the older
/// [AuthStepScaffold]).
///
/// Theme-aware: colours come from `context.colors`, so dark mode matches the
/// imported mockup exactly and light mode adapts to the ivory theme. The hero's
/// top scrim is fixed-dark (so the cream wordmark stays legible in both themes)
/// while its bottom fades to the theme background so it blends into the page.
class AuthHeroScaffold extends StatelessWidget {
  const AuthHeroScaffold({
    super.key,
    required this.headline,
    required this.child,
    required this.primary,
    this.eyebrow,
    this.leadingControl,
    this.onBack,
    this.heroImage = defaultHero,
    this.showWordmark = true,
    this.wordmarkTagline,
  });

  static const String defaultHero = 'assets/images/opening/wall_04.webp';

  /// Headline text (may contain `\n` for a two-line break). Left-aligned, serif.
  final String headline;

  /// Optional small gold uppercase label above the headline.
  final String? eyebrow;

  /// Optional control rendered above the eyebrow (e.g. a "Change number" button).
  final Widget? leadingControl;

  /// When set, a back/close affordance is shown (top-left over the hero, or at
  /// the top of the form while the keyboard has collapsed the hero) so the
  /// screen can be dismissed — used where the auth flow is reached as a
  /// dismissable login wall (e.g. a guest tapping "Log in" from a tab).
  final VoidCallback? onBack;

  /// The form body (inputs + any helper / resend rows).
  final Widget child;

  /// The primary CTA (a `VihiPillButton`); pinned at the bottom.
  final Widget primary;

  /// Bundled hero image asset.
  final String heroImage;

  final bool showWordmark;
  final String? wordmarkTagline;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = context.appFontScheme;
    final mq = MediaQuery.of(context);
    final keyboardVisible = mq.viewInsets.bottom > 0;
    final showHero = !keyboardVisible;

    return Scaffold(
      backgroundColor: colors.bg,
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double heroHeight = showHero
              ? (constraints.maxHeight * 0.40).clamp(220.0, 360.0)
              : 0.0;

          final headlineStyle = TextStyle(
            fontFamily: scheme.headingFontFamily,
            fontFamilyFallback: scheme.fontFamilyFallback,
            fontWeight: FontWeight.w600,
            fontSize: 33,
            height: 1.08,
            letterSpacing: 0.2,
            color: colors.text,
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showHero)
                _Hero(
                  image: heroImage,
                  height: heroHeight,
                  fadeTo: colors.bg,
                  topInset: mq.padding.top,
                  onBack: onBack,
                  wordmark: showWordmark
                      ? VihiWordmark(tagline: wordmarkTagline)
                      : null,
                ),
              Expanded(
                child: SafeArea(
                  top: !showHero,
                  bottom: false,
                  minimum: EdgeInsets.only(
                    top: showHero ? AppSpacing.lg : AppSpacing.md,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pagePaddingHorizontal,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Hero is collapsed (keyboard up) but a back
                                // affordance was requested → keep one reachable
                                // at the top of the form.
                                if (!showHero && onBack != null) ...[
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: _AuthBackButton(
                                      onTap: onBack!,
                                      color: colors.text,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                ],
                                if (leadingControl != null) ...[
                                  leadingControl!,
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                if (eyebrow != null) ...[
                                  Text(
                                    eyebrow!.toUpperCase(),
                                    style: TextStyle(
                                      fontFamily: scheme.bodyFontFamily,
                                      fontFamilyFallback:
                                          scheme.fontFamilyFallback,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                      letterSpacing: 2.4,
                                      // Deeper gold in light mode so the small
                                      // uppercase label clears WCAG AA on ivory;
                                      // the brighter gold reads fine on charcoal.
                                      color: colors.isDark
                                          ? colors.gold
                                          : colors.primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                ],
                                Text(headline, style: headlineStyle),
                                const SizedBox(height: AppSpacing.xl),
                                child,
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: AppSpacing.md,
                            bottom: mq.padding.bottom + AppSpacing.lg,
                          ),
                          child: primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.image,
    required this.height,
    required this.fadeTo,
    required this.topInset,
    this.onBack,
    this.wordmark,
  });

  final String image;
  final double height;
  final Color fadeTo;
  final double topInset;
  final VoidCallback? onBack;
  final Widget? wordmark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            image,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          // Bottom fade into the themed page background (theme-aware).
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  fadeTo.withValues(alpha: 0.0),
                  fadeTo.withValues(alpha: 0.0),
                  fadeTo.withValues(alpha: 0.65),
                  fadeTo,
                ],
                stops: const [0.0, 0.48, 0.82, 1.0],
              ),
            ),
          ),
          // Fixed-dark top scrim so the cream wordmark stays legible regardless
          // of theme / photo brightness. Kept dense through the wordmark band
          // (~10-30% of the hero) rather than relying on the text shadow alone.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x8C000000), Color(0x59000000), Color(0x00000000)],
                stops: [0.0, 0.30, 0.60],
              ),
            ),
          ),
          if (wordmark != null)
            Positioned(
              top: topInset + 24,
              left: 0,
              right: 0,
              child: Center(child: wordmark!),
            ),
          if (onBack != null)
            Positioned(
              top: topInset + 6,
              left: 4,
              child: _AuthBackButton(
                onTap: onBack!,
                // Cream on a soft dark disc so it stays legible over any photo.
                color: const Color(0xFFF6EFE2),
                background: const Color(0x40000000),
              ),
            ),
        ],
      ),
    );
  }
}

/// Back/close affordance for the auth hero. A 44×44 hit target with a localized
/// "Back" tooltip/semantics; styled with a soft dark disc when shown over the
/// photo hero, or bare (theme text colour) when shown in the form area.
class _AuthBackButton extends StatelessWidget {
  const _AuthBackButton({
    required this.onTap,
    required this.color,
    this.background,
  });

  final VoidCallback onTap;
  final Color color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      color: color,
      iconSize: 18,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      style: background != null
          ? IconButton.styleFrom(
              backgroundColor: background,
              shape: const CircleBorder(),
            )
          : null,
      icon: const Icon(Icons.arrow_back_ios_new_rounded),
    );
  }
}
