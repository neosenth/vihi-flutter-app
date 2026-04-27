import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_animations.dart';
import '../../../../core/services/app_update_coordinator.dart';
import '../../../../core/services/app_update_models.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_button.dart';

/// Asset paths for splash screen.
const _logoAsset = 'assets/images/vihi-logo-280px.png';
const _authBootstrapTimeout = Duration(seconds: 12);

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  bool _isLoading = true;
  bool _startupFailed = false;
  bool _pendingWelcomeAnimation = false;
  int _startupAttempt = 0;

  late AnimationController _bgFadeController;
  late Animation<double> _bgFadeAnimation;

  late AnimationController _controller;
  late Animation<double> _logoOffsetAnimation;
  late Animation<double> _buttonOpacityAnimation;
  late Animation<Offset> _buttonSlideAnimation;

  @override
  void initState() {
    super.initState();

    // Background fade: white + logo → splash image fades in
    _bgFadeController = AnimationController(
      vsync: this,
      duration: AppAnimations.splashBgFade,
    );
    _bgFadeAnimation = CurvedAnimation(
      parent: _bgFadeController,
      curve: AppAnimations.splashCurve,
    );
    _bgFadeController.addStatusListener(_onBgFadeStatusChanged);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _logoOffsetAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.75, curve: AppAnimations.splashCurve),
      ),
    );

    final buttonCurve = const Interval(
      0.25,
      1,
      curve: AppAnimations.splashCurve,
    );
    _buttonOpacityAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: buttonCurve));
    _buttonSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 24),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: buttonCurve));

    // Start background fade as soon as screen is shown
    _bgFadeController.forward();
    _initialize();
  }

  void _onBgFadeStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && _pendingWelcomeAnimation) {
      _pendingWelcomeAnimation = false;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _bgFadeController.removeStatusListener(_onBgFadeStatusChanged);
    _bgFadeController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final attempt = ++_startupAttempt;
    if (mounted) {
      setState(() {
        _isLoading = true;
        _startupFailed = false;
        _pendingWelcomeAnimation = false;
      });
    }

    // Wait for auth state to be determined, but never leave the user stuck
    // on the logo forever if secure storage, network refresh, or auth bootstrap
    // does not return.
    final authFuture = ref.read(authStateProvider.future);
    try {
      final authState = await authFuture.timeout(_authBootstrapTimeout);
      await _handleResolvedAuthState(authState, attempt);
    } on TimeoutException {
      if (!mounted || attempt != _startupAttempt) return;
      setState(() {
        _isLoading = false;
        _startupFailed = true;
      });

      // If the original auth future eventually resolves, let the app recover
      // without requiring a manual retry.
      unawaited(
        authFuture
            .then((authState) => _handleResolvedAuthState(authState, attempt))
            .catchError((Object _) {}),
      );
    } catch (_) {
      if (!mounted || attempt != _startupAttempt) return;
      setState(() {
        _isLoading = false;
        _startupFailed = true;
      });
    }
  }

  Future<void> _handleResolvedAuthState(
    AuthState authState,
    int attempt,
  ) async {
    if (!mounted || attempt != _startupAttempt) return;

    // Authenticated users go to feed
    if (authState.status == AuthStatus.authenticated) {
      _runStartupUpdateCheck();
      return;
    }

    // Onboarding users go to onboarding flow
    if (authState.status == AuthStatus.onboarding) {
      _runStartupUpdateCheck();
      return;
    }

    if (_startupFailed) {
      return;
    }

    // Unauthenticated: show welcome UI with "Get Started" button
    setState(() {
      _isLoading = false;
      _startupFailed = false;
    });
    _runStartupUpdateCheck();
    if (_bgFadeController.isCompleted) {
      _controller.forward();
    } else {
      _pendingWelcomeAnimation = true;
    }
  }

  void _runStartupUpdateCheck() {
    if (!mounted) return;
    unawaited(
      ref
          .read(appUpdateCoordinatorProvider.notifier)
          .refresh(
            source: UpdateCheckSource.backgroundPrompt,
            promptContext: context,
          ),
    );
  }

  void _retryStartup() {
    ref.invalidate(authStateProvider);
    _controller.reset();
    _initialize();
  }

  void _closeApp() {
    SystemNavigator.pop();
  }

  void _onGetStarted() {
    context.push(AppRoutes.language);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _bgFadeAnimation,
        builder: (context, child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // Base modern gradient that complements the brand mark.
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFF8F2),
                      Color(0xFFFFEBDD),
                      Color(0xFFFFF3EA),
                    ],
                    stops: [0.0, 0.62, 1.0],
                  ),
                ),
              ),
              // Subtle animated brand tint for depth.
              Opacity(
                opacity: _bgFadeAnimation.value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.2),
                      radius: 1.15,
                      colors: [
                        AppColors.primary.withValues(alpha: 0.22),
                        AppColors.primaryLight.withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
              // Content: logo and (when first launch) button
              SafeArea(
                child: _startupFailed
                    ? _buildStartupErrorState(context)
                    : _isLoading
                    ? _buildLoadingState(context)
                    : _buildWelcomeState(context),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Centered logo only (during auth/first-launch check).
  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Image.asset(
        _logoAsset,
        width: 140,
        height: 140,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildStartupErrorState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePaddingHorizontal,
      ),
      child: Column(
        children: [
          const Spacer(),
          Image.asset(_logoAsset, width: 132, height: 132, fit: BoxFit.contain),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'ViHi is taking too long to start',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Please check your internet connection and try again. If it still gets stuck, close and reopen the app.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          VihiButton(text: 'Try again', onPressed: _retryStartup),
          const SizedBox(height: AppSpacing.sm),
          VihiButton(
            text: 'Close app',
            onPressed: _closeApp,
            variant: VihiButtonVariant.outlined,
          ),
          const Spacer(),
        ],
      ),
    );
  }

  /// Animated logo + button for first launch.
  Widget _buildWelcomeState(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final screenHeight = MediaQuery.sizeOf(context).height;
        final logoOffset = _logoOffsetAnimation.value * screenHeight * 0.06;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
          ),
          child: Column(
            children: [
              const Spacer(flex: 1),
              Transform.translate(
                offset: Offset(0, -logoOffset),
                child: Image.asset(
                  _logoAsset,
                  width: 160,
                  height: 160,
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(flex: 2),
              Opacity(
                opacity: _buttonOpacityAnimation.value,
                child: SlideTransition(
                  position: _buttonSlideAnimation,
                  child: VihiButton(
                    text: context.l10n.getStarted,
                    onPressed: _onGetStarted,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        );
      },
    );
  }
}
