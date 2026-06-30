import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// The "Spotlight" opening scene — a Flutter port of the ViHi opening-screen
/// design (Lumé Opening · Spotlight variant).
///
/// A dimmed 3×5 grid of beauty imagery sits behind a soft, warm light that
/// drifts across the screen on a slow Lissajous path. Centred over it: a gold
/// sparkle, the **ViHi** wordmark (Cormorant Garamond) and a tagline
/// (Hanken Grotesk) flanked by gold hairlines.
///
/// The drifting light is **continuous and seamless** — it is driven by a free
/// running [Ticker] reading real elapsed seconds, so the motion never jumps or
/// resets. It doubles as the app's loading indicator: it keeps drifting for as
/// long as this scene is on screen (i.e. while the app boots), then the splash
/// hands off to the home screen.
///
/// The grid tiles and the centre wordmark animate in **once** (a one-shot
/// intro) and then stay put, so after the intro only the lightweight spotlight
/// painter repaints each frame.
///
/// This widget is intentionally self-contained (no providers / no navigation)
/// so it can be hosted by the splash screen and rendered in isolation by the
/// screenshot harness.
class SpotlightOpeningScene extends StatefulWidget {
  const SpotlightOpeningScene({super.key, this.animateIntro = true});

  /// When true (default) the grid tiles and centre wordmark animate in over a
  /// one-shot 3s intro. When false the scene starts **fully revealed** (only the
  /// spotlight drifts) — used by the app's opening splash so it picks up
  /// seamlessly from the static native launch screen with no re-reveal.
  final bool animateIntro;

  /// Picture-wall sources, in the design's `WALL` order (index 0…11). Kept as
  /// optimised portrait WebP (~140 KB for the whole set).
  static const List<String> wall = <String>[
    'assets/images/opening/wall_00.webp',
    'assets/images/opening/wall_01.webp',
    'assets/images/opening/wall_02.webp',
    'assets/images/opening/wall_03.webp',
    'assets/images/opening/wall_04.webp',
    'assets/images/opening/wall_05.webp',
    'assets/images/opening/wall_06.webp',
    'assets/images/opening/wall_07.webp',
    'assets/images/opening/wall_08.webp',
    'assets/images/opening/wall_09.webp',
    'assets/images/opening/wall_10.webp',
    'assets/images/opening/wall_11.webp',
  ];

  @override
  State<SpotlightOpeningScene> createState() => _SpotlightOpeningSceneState();
}

class _SpotlightOpeningSceneState extends State<SpotlightOpeningScene>
    with TickerProviderStateMixin {
  // ── Brand tokens (from the design's `C` palette + Spotlight scene) ──────────
  static const Color _page = Color(0xFF0A0805); // scene background
  static const Color _gold = Color(0xFFD9B68C); // antique gold accent
  static const Color _wordColor = Color(0xFFFFFFFF);
  static const Color _taglineColor = Color(0x9EF6EFE2); // rgba(246,239,226,.62)

  static const String _displayFont = 'Cormorant Garamond';
  static const String _uiFont = 'Hanken Grotesk';

  // Grid geometry (matches the design: cols 3 · rows 5 · pad 10 · gap 8).
  static const double _pad = 10;
  static const double _gap = 8;
  static const int _cols = 3;
  static const int _rows = 5;

  /// One-shot intro: drives the staggered tile fade-in and the centre wordmark
  /// reveal across the first 3 seconds, then stops (no further rebuilds).
  late final AnimationController _intro;

  /// Free-running clock in seconds — drives the seamless spotlight drift.
  late final Ticker _ticker;
  final ValueNotifier<double> _clock = ValueNotifier<double>(0);

  /// Per-tile fade-in animations (created once, disposed in [dispose]).
  late final List<Animation<double>> _tileFades;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    if (widget.animateIntro) {
      _intro.forward();
    } else {
      _intro.value = 1.0; // start fully revealed (seamless native hand-off)
    }

    // Staggered tile reveal: design uses t∈[0.1+i*0.04, 0.6+i*0.04] seconds,
    // expressed here as fractions of the 3s intro controller.
    _tileFades = List<Animation<double>>.generate(_cols * _rows, (i) {
      final double start = (0.1 + i * 0.04) / 3.0;
      final double end = (0.6 + i * 0.04) / 3.0;
      return CurvedAnimation(
        parent: _intro,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );
    });

    _ticker = createTicker((elapsed) {
      _clock.value = elapsed.inMicroseconds / 1e6;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    for (final a in _tileFades) {
      (a as CurvedAnimation).dispose();
    }
    _intro.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        final double dpr = MediaQuery.devicePixelRatioOf(context);
        final double s = (w / 390).clamp(0.82, 1.30);

        final double colW = (w - _pad * 2 - _gap * (_cols - 1)) / _cols;
        final double tileH = (h - _pad * 2 - _gap * (_rows - 1)) / _rows;
        final int cacheW = (colW * dpr).round();

        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: _page),

            // ── Picture-wall grid (static after the staggered intro) ──────────
            RepaintBoundary(
              child: Stack(
                children: [
                  for (int r = 0; r < _rows; r++)
                    for (int c = 0; c < _cols; c++)
                      _buildTile(r, c, colW, tileH, cacheW),
                ],
              ),
            ),

            // ── Drifting spotlight (the only per-frame repaint) ───────────────
            RepaintBoundary(
              child: CustomPaint(
                painter: _SpotlightPainter(_clock),
                size: Size(w, h),
                willChange: true,
              ),
            ),

            // ── Static top/bottom darkening so the wordmark stays legible ─────
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x80080604), // rgba(8,6,4,.5)
                    Color(0x00080604),
                    Color(0x00080604),
                    Color(0xEB080604), // rgba(8,6,4,.92)
                  ],
                  stops: [0.0, 0.30, 0.64, 1.0],
                ),
              ),
            ),

            // ── Centre content (sparkle · wordmark · tagline) ─────────────────
            Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 30 * s),
                child: _buildCentre(s),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTile(int r, int c, double colW, double tileH, int cacheW) {
    final int idx = r * _cols + c;
    final String asset = SpotlightOpeningScene
        .wall[(idx * 5) % SpotlightOpeningScene.wall.length];
    return Positioned(
      left: _pad + c * (colW + _gap),
      top: _pad + r * (tileH + _gap),
      width: colW,
      height: tileH,
      child: FadeTransition(
        opacity: _tileFades[idx],
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            cacheWidth: cacheW > 0 ? cacheW : null,
            filterQuality: FilterQuality.low,
          ),
        ),
      ),
    );
  }

  Widget _buildCentre(double s) {
    final double wordSize = (80 * s).clamp(58.0, 104.0);
    final double sparkleSize = (22 * s).clamp(18.0, 30.0);
    final double taglineSize = (12 * s).clamp(11.0, 15.0);

    return Stack(
      alignment: Alignment.center,
      children: [
        // Soft dark halo behind the text for legibility over bright tiles.
        IgnorePointer(
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 8 * s, sigmaY: 8 * s),
            child: Container(
              width: 320 * s,
              height: 200 * s,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  radius: 0.66,
                  colors: [Color(0xB3080604), Color(0x00080604)],
                ),
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _intro,
          builder: (context, _) {
            final double t = _intro.value * 3.0; // seconds
            final double wOp = _seg(t, 1.4, 2.3);
            final double wY = 14 * s * (1 - wOp);
            final double tagOp = _seg(t, 2.2, 2.9);
            final double tagY = 10 * s * (1 - tagOp);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: wOp,
                  child: _Sparkle(size: sparkleSize, color: _gold),
                ),
                SizedBox(height: 14 * s),
                Opacity(
                  opacity: wOp,
                  child: Transform.translate(
                    offset: Offset(0, wY),
                    child: Text(
                      'ViHi',
                      style: TextStyle(
                        fontFamily: _displayFont,
                        fontVariations: const [FontVariation('wght', 600)],
                        fontWeight: FontWeight.w600,
                        fontSize: wordSize,
                        height: 1.0,
                        letterSpacing: wordSize * 0.05,
                        color: _wordColor,
                        shadows: const [
                          Shadow(
                            color: Color(0xCC000000),
                            offset: Offset(0, 2),
                            blurRadius: 42,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 18 * s),
                Opacity(
                  opacity: tagOp,
                  child: Transform.translate(
                    offset: Offset(0, tagY),
                    child: _Tagline(
                      text: 'Book beauty, anywhere',
                      fontFamily: _uiFont,
                      fontSize: taglineSize,
                      color: _taglineColor,
                      gold: _gold,
                      scale: s,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// easeOutCubic ramp of `t` (seconds) across [a, b] → 0…1.
  static double _seg(double t, double a, double b) {
    final double x = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(x);
  }
}

/// Paints the drifting elliptical "spotlight": everything is dimmed except a
/// soft warm window that orbits on a slow Lissajous path. Repaints each frame
/// via the [clock] listenable; the motion is seamless because it reads real
/// elapsed seconds through periodic sine/cosine.
class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter(this.clock) : super(repaint: clock);

  final ValueListenable<double> clock;

  // Design colours: rgba(12,10,7,.06) in the window → rgba(8,6,4,.9) outside.
  static const Color _inner = Color(0x0F0C0A07);
  static const Color _outer = Color(0xE6080604);

  @override
  void paint(Canvas canvas, Size size) {
    final double t = clock.value;
    final double w = size.width;
    final double h = size.height;

    // Spotlight centre (fractions of the screen), matching the design.
    final double sx = (50 + 28 * math.sin(t * 0.8)) / 100;
    final double sy = (44 + 22 * math.cos(t * 0.62 + 0.5)) / 100;
    final double cx = sx * w;
    final double cy = sy * h;
    final double rx = 0.34 * w; // ellipse radii: 34% × 26% of the screen
    final double ry = 0.26 * h;

    // Unit-circle radial gradient transformed into an ellipse at (cx, cy).
    // Column-major affine: scale (rx, ry) then translate (cx, cy).
    final matrix = Matrix4(
      rx,
      0,
      0,
      0, //
      0,
      ry,
      0,
      0, //
      0,
      0,
      1,
      0, //
      cx,
      cy,
      0,
      1, //
    ).storage;

    final ui.Gradient shader = ui.Gradient.radial(
      Offset.zero,
      1.0,
      const [_inner, _outer, _outer],
      const [0.0, 0.58, 1.0],
      TileMode.clamp,
      matrix,
    );

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) => false;
}

/// The four-point gold sparkle from the design (24×24 path), with a soft glow.
class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SparklePainter(color)),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double k = size.width / 24.0;
    Offset p(double x, double y) => Offset(x * k, y * k);

    final Path path = Path()
      ..moveTo(p(12, 1.5).dx, p(12, 1.5).dy)
      ..lineTo(p(13.9, 8.3).dx, p(13.9, 8.3).dy)
      ..lineTo(p(20.7, 10.2).dx, p(20.7, 10.2).dy)
      ..lineTo(p(13.9, 12.1).dx, p(13.9, 12.1).dy)
      ..lineTo(p(12, 19).dx, p(12, 19).dy)
      ..lineTo(p(10.1, 12.1).dx, p(10.1, 12.1).dy)
      ..lineTo(p(3.3, 10.2).dx, p(3.3, 10.2).dy)
      ..lineTo(p(10.1, 8.3).dx, p(10.1, 8.3).dy)
      ..close();

    // Gold glow.
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.6)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * k),
    );
    // Solid sparkle.
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Uppercase, wide-tracked tagline flanked by two gold hairline gradients.
/// Wrapped in a [FittedBox] so the wide letter-spacing never overflows.
class _Tagline extends StatelessWidget {
  const _Tagline({
    required this.text,
    required this.fontFamily,
    required this.fontSize,
    required this.color,
    required this.gold,
    required this.scale,
  });

  final String text;
  final String fontFamily;
  final double fontSize;
  final Color color;
  final Color gold;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _goldRule(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            fade: true,
          ),
          SizedBox(width: 12 * scale),
          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontFamily: fontFamily,
              fontVariations: const [FontVariation('wght', 600)],
              fontWeight: FontWeight.w600,
              fontSize: fontSize,
              letterSpacing: fontSize * 0.42,
              color: color,
            ),
          ),
          SizedBox(width: 12 * scale),
          _goldRule(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            fade: false,
          ),
        ],
      ),
    );
  }

  Widget _goldRule({
    required Alignment begin,
    required Alignment end,
    required bool fade,
  }) {
    // `fade` true → transparent→gold (left rule); false → gold→transparent.
    final List<Color> colors = fade
        ? [const Color(0x00D9B68C), gold]
        : [gold, const Color(0x00D9B68C)];
    return Container(
      width: 26 * scale,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: begin, end: end, colors: colors),
      ),
    );
  }
}
