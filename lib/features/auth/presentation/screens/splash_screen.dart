import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/system_ui_styles.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../widgets/spotlight_opening_scene.dart';

const _authBootstrapTimeout = Duration(seconds: 12);

/// Minimum time (from screen mount) the Spotlight animation plays before the
/// splash hands off — a premium branded beat for EVERY launch, including
/// returning users. If auth takes longer than this, the drifting spotlight just
/// keeps looping (it is the loading indicator) until it resolves.
const _minSplashDwell = Duration(milliseconds: 2500);

/// Duration of the dissolve from the spotlight scene into the destination's
/// background colour (theme-aware) before the actual navigation.
const _exitDissolve = Duration(milliseconds: 600);

/// The app's opening screen for every launch: the **Spotlight** scene
/// ([SpotlightOpeningScene]) whose drifting light is the loading indicator while
/// auth bootstraps. After a minimum dwell it dissolves into the resolved
/// destination — Home for returning users, guest Home for new/logged-out users
/// (auto-entered, no language/get-started gate), onboarding, or the
/// deletion-pending screen.
///
/// The exit dissolves the dark scene into the *active theme's* background colour
/// (ivory in light mode, near-black in dark mode) so the hand-off is seamless in
/// both themes — the destination then renders on a matching background.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _startupFailed = false;
  bool _navigated = false;
  int _startupAttempt = 0;
  late final DateTime _mountedAt;
  late final AnimationController _exit;

  /// Manual subscriptions that keep the warmed Home data providers alive across
  /// the splash→Home hand-off. They are closed in [dispose]; see
  /// [_warmHomeProviders].
  final List<ProviderSubscription<Object?>> _warmSubs = [];
  bool _warmedHome = false;

  @override
  void initState() {
    super.initState();
    _mountedAt = DateTime.now();
    _exit = AnimationController(vsync: this, duration: _exitDissolve);
    _initialize();
  }

  @override
  void dispose() {
    // Hand the warmed providers off to Home: closing these here removes the
    // splash's hold, but Home's own watch has already taken over the
    // subscription by now (Riverpod defers autoDispose teardown past the
    // navigation frame), so the warmed state survives without a refetch.
    for (final sub in _warmSubs) {
      sub.close();
    }
    _warmSubs.clear();
    _exit.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final attempt = ++_startupAttempt;
    if (mounted) {
      setState(() => _startupFailed = false);
    }

    // Wait for auth state to be determined, but never leave the user stuck
    // forever if secure storage, network refresh, or auth bootstrap stalls.
    final authFuture = ref.read(authStateProvider.future);
    try {
      final authState = await authFuture.timeout(_authBootstrapTimeout);
      await _handleResolvedAuthState(authState, attempt);
    } on TimeoutException {
      if (!mounted || attempt != _startupAttempt) return;
      setState(() => _startupFailed = true);

      unawaited(
        authFuture
            .then((authState) => _handleResolvedAuthState(authState, attempt))
            .catchError((Object _) {}),
      );
    } catch (_) {
      if (!mounted || attempt != _startupAttempt) return;
      setState(() => _startupFailed = true);
    }
  }

  /// Destination for a resolved auth status.
  ///
  /// Authenticated users are sent to [AppRoutes.firstUse] rather than straight
  /// to Home: the router's redirect resolves the first-use + location gates
  /// deterministically from there (completed users redirect on to Home with no
  /// intermediate render; users mid-first-use resume their choice/intro screen).
  /// Targeting Home directly would rely on a first-use loading race that the
  /// splash dwell defeats — dropping mid-flow users on Home instead.
  static String _targetFor(AuthStatus status) => switch (status) {
    // Authenticated + guest both land on Home; the router then applies the
    // one-time city-pick gate if no location is set yet.
    AuthStatus.authenticated => AppRoutes.home,
    AuthStatus.guest => AppRoutes.home,
    AuthStatus.onboarding => AppRoutes.onboardingName,
    AuthStatus.deletionPending => AppRoutes.accountDeletionPending,
    // unauthenticated / initial are converted to guest before we reach here
    // (see _handleResolvedAuthState), so this is just a defensive fallback.
    _ => AppRoutes.home,
  };

  Future<void> _handleResolvedAuthState(
    AuthState authState,
    int attempt,
  ) async {
    if (!mounted || attempt != _startupAttempt || _navigated) return;

    // Recovered from a slow start: clear the error and continue to hand off.
    if (_startupFailed) setState(() => _startupFailed = false);
    // The cold-start app-update check is owned by VihiApp (not the splash), so
    // an update prompt never lands over the opening animation.

    var status = authState.status;

    // Fresh / logged-out users browse as guests — there is no language picker
    // or get-started gate any more. Auto-enter guest mode (persists the opt-in
    // and emits a funnel "enter" event) so they land directly on Home with the
    // system language already applied; logging in is offered later via in-app
    // CTAs. Mirrors the `_targetFor` default below.
    if (status != AuthStatus.authenticated &&
        status != AuthStatus.guest &&
        status != AuthStatus.onboarding &&
        status != AuthStatus.deletionPending) {
      await ref.read(authStateProvider.notifier).enterGuestMode();
      if (!mounted || attempt != _startupAttempt || _navigated) return;
      status = AuthStatus.guest;
    }

    // Overlap the Home data fetches with the dwell so Home lands populated
    // instead of on skeletons after the dissolve. Both the authenticated and
    // guest branches land on Home, so warm for either.
    if (status == AuthStatus.authenticated || status == AuthStatus.guest) {
      _warmHomeProviders();
    }

    // Hold the spotlight for at least the minimum dwell (measured from mount),
    // so the animation always plays its premium beat before landing.
    final remaining = _minSplashDwell - DateTime.now().difference(_mountedAt);
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
    if (!mounted || attempt != _startupAttempt || _navigated) return;

    await _dissolveAndLeave(_targetFor(status));
  }

  /// Begins fetching the Home screen's data providers during the splash dwell
  /// so Home renders populated rather than landing on skeletons after the
  /// dissolve. These are `autoDispose` providers that only start when first
  /// watched; we kick them off here and hold subscriptions so their warmed
  /// state survives the splash→Home gap (otherwise the splash's dispose tears
  /// them down before Home subscribes, defeating the warm).
  ///
  /// Best-effort and fully guarded: warming is a pure optimization and must
  /// never throw into the splash's navigation path. The providers carry their
  /// own error/loading state, so the listener + onError simply swallow here and
  /// Home renders whatever the fetch produced.
  void _warmHomeProviders() {
    if (_warmedHome) return;
    _warmedHome = true;
    try {
      _warmSubs.addAll([
        ref.listenManual(serviceCategoriesProvider, (_, _) {}, onError: _ignore),
        ref.listenManual(topProsProvider, (_, _) {}, onError: _ignore),
        ref.listenManual(homeTakesProvider, (_, _) {}, onError: _ignore),
        ref.listenManual(homeBannersProvider, (_, _) {}, onError: _ignore),
      ]);
    } catch (_) {
      // Swallow — a warm-path failure never blocks the launch hand-off.
    }
  }

  /// No-op error sink for the warm subscriptions: the providers carry their own
  /// error state for Home to render, so a failed warm must stay silent.
  static void _ignore(Object _, StackTrace _) {}

  /// Plays the theme-aware dissolve, then navigates to [target].
  Future<void> _dissolveAndLeave(String target) async {
    if (_navigated) return;
    _navigated = true;
    await _exit.forward();
    if (!mounted) return;
    context.go(target);
  }

  void _retryStartup() {
    ref.invalidate(authStateProvider);
    _initialize();
  }

  void _closeApp() {
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    // The destination's background colour for the dissolve (ivory in light mode,
    // near-black in dark mode) so the hand-off matches the active theme.
    final destinationBg = context.colors.bg;
    final destinationBrightness = Theme.of(context).brightness;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0805),
      body: AnimatedBuilder(
        animation: _exit,
        builder: (context, _) {
          final v = _exit.value;
          // The destination background ramps to opaque FIRST (by ~60%) so light
          // mode never holds a muddy half-dark/half-ivory blend; the scene then
          // fades + gently pushes in underneath it.
          final bgAlpha = Curves.easeOut.transform((v / 0.6).clamp(0.0, 1.0));
          final sceneOpacity = 1 - Curves.easeIn.transform(v);
          final scale = 1 + 0.06 * v;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            // Light status-bar icons over the dark scene; flip to the active
            // theme's chrome once the destination bg has covered the screen, so
            // a light-mode hand-off doesn't leave white icons over ivory.
            value: v > 0.5
                ? VihiSystemUiStyles.forBrightness(destinationBrightness)
                : VihiSystemUiStyles.darkSurface,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform.scale(
                  scale: scale,
                  child: Opacity(
                    opacity: sceneOpacity,
                    child: const SpotlightOpeningScene(animateIntro: false),
                  ),
                ),
                if (bgAlpha > 0)
                  IgnorePointer(
                    child: ColoredBox(
                      color: destinationBg.withValues(alpha: bgAlpha),
                    ),
                  ),
                if (_startupFailed) _buildStartupErrorState(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStartupErrorState(BuildContext context) {
    return ColoredBox(
      // Full-bleed scrim over the opening scene (incl. notch / home-indicator
      // strips) so the recovery copy stays legible; inset only the content.
      color: const Color(0xE60A0805),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'ViHi',
                style: TextStyle(
                  fontFamily: 'Cormorant Garamond',
                  fontVariations: [FontVariation('wght', 600)],
                  fontWeight: FontWeight.w600,
                  fontSize: 56,
                  letterSpacing: 2.8,
                  color: Color(0xFFF6EFE2),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                context.l10n.splashStartupSlowTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFFF6EFE2),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.splashStartupSlowMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFA89B82),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              VihiButton(text: context.l10n.tryAgain, onPressed: _retryStartup),
              const SizedBox(height: AppSpacing.sm),
              VihiButton(
                text: context.l10n.closeApp,
                onPressed: _closeApp,
                variant: VihiButtonVariant.outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
