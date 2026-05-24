import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_animations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/app_update_coordinator.dart';
import '../../../../core/services/app_update_models.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_button.dart';

/// Asset paths for splash screen.
const _logoAsset = 'assets/images/vihi-logo-280px.png';
const _clientProSplashAsset = 'assets/images/splash-client-pro.png';
const _authBootstrapTimeout = Duration(seconds: 12);
const _autoContinueDelay = Duration(milliseconds: 2300);

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  bool _startupFailed = false;
  bool _autoContinueQueued = false;
  int _startupAttempt = 0;

  late final AnimationController _bgFadeController;
  late final Animation<double> _bgFadeAnimation;
  late final AnimationController _contentController;
  late final Animation<double> _contentOpacityAnimation;
  late final Animation<Offset> _contentSlideAnimation;
  late final AnimationController _loaderController;

  @override
  void initState() {
    super.initState();

    _bgFadeController = AnimationController(
      vsync: this,
      duration: AppAnimations.splashBgFade,
    );
    _bgFadeAnimation = CurvedAnimation(
      parent: _bgFadeController,
      curve: AppAnimations.splashCurve,
    );

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _contentOpacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutCubic),
    );
    _contentSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.035), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _contentController,
            curve: Curves.easeOutCubic,
          ),
        );

    _loaderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..repeat();

    _bgFadeController.forward();
    _contentController.forward();
    _initialize();
  }

  @override
  void dispose() {
    _bgFadeController.dispose();
    _contentController.dispose();
    _loaderController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final attempt = ++_startupAttempt;
    if (mounted) {
      setState(() {
        _startupFailed = false;
        _autoContinueQueued = false;
      });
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

  Future<void> _handleResolvedAuthState(
    AuthState authState,
    int attempt,
  ) async {
    if (!mounted || attempt != _startupAttempt) return;

    if (authState.status == AuthStatus.authenticated ||
        authState.status == AuthStatus.onboarding ||
        authState.status == AuthStatus.deletionPending) {
      _runStartupUpdateCheck();
      return;
    }

    setState(() => _startupFailed = false);
    _runStartupUpdateCheck();
    _queueAutoContinue(attempt);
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
    _contentController
      ..reset()
      ..forward();
    _initialize();
  }

  void _closeApp() {
    SystemNavigator.pop();
  }

  void _onGetStarted() {
    context.go(AppRoutes.language);
  }

  void _queueAutoContinue(int attempt) {
    if (_autoContinueQueued) return;
    _autoContinueQueued = true;
    unawaited(_autoContinueAfterSplash(attempt));
  }

  Future<void> _autoContinueAfterSplash(int attempt) async {
    await Future<void>.delayed(_autoContinueDelay);
    if (!mounted || attempt != _startupAttempt || _startupFailed) return;

    final authStatus = ref.read(authStateProvider).value?.status;
    if (authStatus != AuthStatus.unauthenticated) return;

    _onGetStarted();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF1E9),
        body: AnimatedBuilder(
          animation: _bgFadeAnimation,
          builder: (context, child) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFFFF7F1),
                        Color(0xFFFFE4D5),
                        Color(0xFFFFEFE6),
                      ],
                      stops: [0, 0.56, 1],
                    ),
                  ),
                ),
                Opacity(
                  opacity: _bgFadeAnimation.value,
                  child: const _SplashSparkles(),
                ),
                _startupFailed
                    ? SafeArea(child: _buildStartupErrorState(context))
                    : _buildSplashScene(context),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSplashScene(BuildContext context) {
    return FadeTransition(
      opacity: _contentOpacityAnimation,
      child: SlideTransition(
        position: _contentSlideAnimation,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final safePadding = MediaQuery.paddingOf(context);

            final baseBottomPanelHeight = math.min(
              math.max(300.0, height * 0.40),
              height * 0.54,
            );
            final basePanelTop = height - baseBottomPanelHeight;
            final baseLogoSize = width < 360 ? 104.0 : 112.0;
            final logoSize = math.min(
              baseLogoSize,
              baseBottomPanelHeight * 0.34,
            );
            final logoCenterY = basePanelTop;
            final logoTop = logoCenterY - logoSize / 2;
            final panelTop = math.max(
              logoTop + logoSize * 0.22,
              safePadding.top + height * 0.38,
            );
            final bottomPanelHeight = height - panelTop;
            final heroAvailableHeight =
                logoTop - safePadding.top - AppSpacing.xl;
            final artSize = math.min(
              width * 0.80,
              math.min(340.0, math.max(160.0, heroAvailableHeight * 0.90)),
            );
            final artTop = math.max(
              safePadding.top + AppSpacing.xl,
              math.min(height * 0.095, panelTop - artSize - AppSpacing.lg),
            );
            final backdropWidth = artSize * 1.04;
            final backdropHeight = artSize * 0.76;
            final titleGap = height < 700 ? 32.0 : 44.0;
            final earliestTitleTop = logoTop + logoSize + 20;
            final preferredTitleTop = logoTop + logoSize + titleGap;
            final latestTitleTop =
                height - safePadding.bottom - (height < 700 ? 150 : 184);
            final titleTop = math.max(
              earliestTitleTop,
              math.min(preferredTitleTop, latestTitleTop),
            );
            final titleFontSize = height < 700 ? 38.0 : 44.0;

            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: bottomPanelHeight,
                  child: ClipPath(
                    clipper: const _SplashBottomCurveClipper(),
                    child: const ColoredBox(color: Colors.white),
                  ),
                ),
                Positioned(
                  top: artTop + artSize * 0.07,
                  left: (width - backdropWidth) / 2,
                  width: backdropWidth,
                  height: backdropHeight,
                  child: const _HeroArtworkBackdrop(),
                ),
                Positioned(
                  top: artTop,
                  left: (width - artSize) / 2,
                  width: artSize,
                  height: artSize,
                  child: Image.asset(
                    _clientProSplashAsset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                Positioned(
                  top: logoTop,
                  left: (width - logoSize) / 2,
                  width: logoSize,
                  height: logoSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.22),
                          offset: const Offset(0, 16),
                          blurRadius: 26,
                          spreadRadius: -6,
                        ),
                      ],
                    ),
                    child: Image.asset(_logoAsset, fit: BoxFit.contain),
                  ),
                ),
                Positioned(
                  top: titleTop,
                  left: AppSpacing.pagePaddingHorizontal,
                  right: AppSpacing.pagePaddingHorizontal,
                  child: Text(
                    'Got a Task?\nShoot a Video',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w500,
                      height: 1.26,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: safePadding.bottom + 28,
                  child: Center(
                    child: _SplashProgressAnimation(
                      animation: _loaderController,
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
}

class _HeroArtworkBackdrop extends StatelessWidget {
  const _HeroArtworkBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _HeroArtworkBackdropPainter());
  }
}

class _HeroArtworkBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final mainSide = math.min(size.width * 0.76, size.height * 0.92);
    final rearSide = mainSide * 0.94;

    _drawRotatedRoundedSquare(
      canvas,
      center,
      side: rearSide,
      angle: 0.18,
      radius: 30,
      color: const Color(0xFFFFC2A6).withValues(alpha: 0.46),
    );
    _drawRotatedRoundedSquare(
      canvas,
      center,
      side: mainSide,
      angle: -0.24,
      radius: 30,
      color: const Color(0xFFFFA77E).withValues(alpha: 0.54),
    );
  }

  void _drawRotatedRoundedSquare(
    Canvas canvas,
    Offset center, {
    required double side,
    required double angle,
    required double radius,
    required Color color,
  }) {
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: side,
      height: side,
    );
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_HeroArtworkBackdropPainter oldDelegate) {
    return false;
  }
}

class _SplashBottomCurveClipper extends CustomClipper<Path> {
  const _SplashBottomCurveClipper();

  @override
  Path getClip(Size size) {
    final curveHeight = math.min(88.0, size.height * 0.26);
    return Path()
      ..moveTo(0, curveHeight)
      ..quadraticBezierTo(size.width / 2, 0, size.width, curveHeight)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_SplashBottomCurveClipper oldClipper) => false;
}

class _SplashProgressAnimation extends StatelessWidget {
  const _SplashProgressAnimation({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final value = animation.value;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0; index < 5; index++) ...[
                  _AnimatedFrameMarker(value: value, index: index),
                  if (index != 4) const SizedBox(width: 5),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AnimatedFrameMarker extends StatelessWidget {
  const _AnimatedFrameMarker({required this.value, required this.index});

  final double value;
  final int index;

  @override
  Widget build(BuildContext context) {
    final phase = (value + index * 0.16) % 1.0;
    final lift = math.sin(phase * math.pi);
    final height = 11.0 + lift * 12.0;
    final opacity = 0.34 + lift * 0.66;

    return Transform.translate(
      offset: Offset(0, -lift * 4),
      child: Container(
        width: 9,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: opacity),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

class _SplashSparkles extends StatelessWidget {
  const _SplashSparkles();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _SplashSparklesPainter());
  }
}

class _SplashSparklesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF8B293).withValues(alpha: 0.34)
      ..style = PaintingStyle.fill;

    _drawSparkle(
      canvas,
      paint,
      Offset(size.width * 0.13, size.height * 0.31),
      18,
    );
    _drawSparkle(
      canvas,
      paint,
      Offset(size.width * 0.82, size.height * 0.16),
      22,
    );
    _drawSparkle(
      canvas,
      paint,
      Offset(size.width * 0.88, size.height * 0.46),
      12,
    );
    _drawSparkle(
      canvas,
      paint,
      Offset(size.width * 0.78, size.height * 0.47),
      6,
    );
  }

  void _drawSparkle(Canvas canvas, Paint paint, Offset center, double radius) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + radius * 0.18,
        center.dy - radius * 0.18,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.18,
        center.dy + radius * 0.18,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.18,
        center.dy + radius * 0.18,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.18,
        center.dy - radius * 0.18,
        center.dx,
        center.dy - radius,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SplashSparklesPainter oldDelegate) => false;
}
