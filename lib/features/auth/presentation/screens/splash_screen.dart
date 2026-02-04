import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_animations.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_button.dart';

/// Asset paths for splash screen.
const _splashBgAsset = 'assets/images/splash-bg.png';
const _logoAsset = 'assets/images/vihi-logo-280px.png';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  bool _isLoading = true;
  bool _pendingWelcomeAnimation = false;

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
    // Wait for auth state to be determined
    final authState = await ref.read(authStateProvider.future);

    if (!mounted) return;

    // Authenticated users go to feed
    if (authState.status == AuthStatus.authenticated) {
      context.go(AppRoutes.feed);
      return;
    }

    // Onboarding users go to onboarding flow
    if (authState.status == AuthStatus.onboarding) {
      context.go(AppRoutes.onboardingName);
      return;
    }

    // Unauthenticated: show welcome UI with "Get Started" button
    setState(() => _isLoading = false);
    if (_bgFadeController.isCompleted) {
      _controller.forward();
    } else {
      _pendingWelcomeAnimation = true;
    }
  }

  void _onGetStarted() {
    context.push(AppRoutes.language);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _bgFadeAnimation,
        builder: (context, child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // White background (visible until splash-bg fades in)
              Container(color: Colors.white),
              // Splash background image fades in
              Opacity(
                opacity: _bgFadeAnimation.value,
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(_splashBgAsset),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              // Content: logo and (when first launch) button
              SafeArea(
                child: _isLoading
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
                  width: 140,
                  height: 140,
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
