import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/vihi_colors.dart';

enum VihiSkeletonTone { light, dark }

class VihiSkeletonGroup extends StatefulWidget {
  const VihiSkeletonGroup({
    super.key,
    required this.child,
    this.tone = VihiSkeletonTone.light,
    this.animate = true,
    this.period = const Duration(milliseconds: 1350),
  });

  final Widget child;
  final VihiSkeletonTone tone;
  final bool animate;
  final Duration period;

  @override
  State<VihiSkeletonGroup> createState() => _VihiSkeletonGroupState();
}

class _VihiSkeletonGroupState extends State<VihiSkeletonGroup>
    with SingleTickerProviderStateMixin {
  static const Duration _fallbackPeriod = Duration(milliseconds: 1350);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _debugAssertValidPeriod(widget.period);
    _controller = AnimationController(
      vsync: this,
      duration: _effectivePeriod(widget.period),
    );
  }

  @override
  void didUpdateWidget(covariant VihiSkeletonGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _debugAssertValidPeriod(widget.period);
      _controller.duration = _effectivePeriod(widget.period);
    }
    _syncAnimation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncAnimation() {
    final media = MediaQuery.maybeOf(context);
    final disableAnimations = media?.disableAnimations ?? false;
    final shouldAnimate = widget.animate && !disableAnimations;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  void _debugAssertValidPeriod(Duration period) {
    assert(
      period > Duration.zero,
      'VihiSkeletonGroup.period must be greater than zero.',
    );
  }

  Duration _effectivePeriod(Duration period) {
    return period > Duration.zero ? period : _fallbackPeriod;
  }

  @override
  Widget build(BuildContext context) {
    return _VihiSkeletonScope(
      tone: widget.tone,
      animation: _controller,
      animate: widget.animate,
      child: ExcludeSemantics(child: widget.child),
    );
  }
}

class _VihiSkeletonScope extends InheritedWidget {
  const _VihiSkeletonScope({
    required this.tone,
    required this.animation,
    required this.animate,
    required super.child,
  });

  final VihiSkeletonTone tone;
  final Animation<double> animation;
  final bool animate;

  static _VihiSkeletonScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_VihiSkeletonScope>();
  }

  @override
  bool updateShouldNotify(_VihiSkeletonScope oldWidget) {
    return tone != oldWidget.tone ||
        animation != oldWidget.animation ||
        animate != oldWidget.animate;
  }
}

class VihiSkeleton extends StatelessWidget {
  const VihiSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.tone,
  }) : assert(width == null || width >= 0),
       assert(height == null || height >= 0);

  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;
  final BoxShape shape;
  final VihiSkeletonTone? tone;

  @override
  Widget build(BuildContext context) {
    final scope = _VihiSkeletonScope.maybeOf(context);
    final effectiveTone = tone ?? scope?.tone ?? VihiSkeletonTone.light;
    final media = MediaQuery.maybeOf(context);
    final shouldAnimate =
        scope != null && scope.animate && !(media?.disableAnimations ?? false);
    final radius =
        borderRadius ??
        (shape == BoxShape.circle
            ? null
            : BorderRadius.circular(AppSpacing.radiusSm));

    Widget buildBox({required BoxDecoration decoration}) {
      return Container(
        width: width,
        height: height,
        decoration: decoration.copyWith(
          shape: shape,
          borderRadius: shape == BoxShape.circle ? null : radius,
        ),
      );
    }

    if (!shouldAnimate) {
      return buildBox(
        decoration: BoxDecoration(color: _baseColor(context, effectiveTone)),
      );
    }

    return AnimatedBuilder(
      animation: scope.animation,
      builder: (context, _) {
        final travel = -2.0 + (scope.animation.value * 4.0);
        return buildBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(travel - 1.0, -0.35),
              end: Alignment(travel + 1.0, 0.35),
              colors: [
                _baseColor(context, effectiveTone),
                _highlightColor(effectiveTone),
                _baseColor(context, effectiveTone),
              ],
              stops: const [0.18, 0.5, 0.82],
            ),
          ),
        );
      },
    );
  }

  static Color _baseColor(BuildContext context, VihiSkeletonTone tone) {
    return switch (tone) {
      VihiSkeletonTone.light => context.colors.shimmer.withValues(alpha: 0.72),
      VihiSkeletonTone.dark => Colors.white.withValues(alpha: 0.10),
    };
  }

  static Color _highlightColor(VihiSkeletonTone tone) {
    return switch (tone) {
      VihiSkeletonTone.light => Colors.white.withValues(alpha: 0.94),
      VihiSkeletonTone.dark => Colors.white.withValues(alpha: 0.22),
    };
  }
}

class VihiSkeletonLine extends StatelessWidget {
  const VihiSkeletonLine({
    super.key,
    this.width,
    this.widthFactor,
    this.height = 14,
    this.tone,
  }) : assert(width == null || width >= 0),
       assert(widthFactor == null || (widthFactor > 0 && widthFactor <= 1)),
       assert(width == null || widthFactor == null),
       assert(height >= 0);

  final double? width;
  final double? widthFactor;
  final double height;
  final VihiSkeletonTone? tone;

  @override
  Widget build(BuildContext context) {
    final line = VihiSkeleton(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      tone: tone,
    );
    if (widthFactor == null) return line;
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: line,
    );
  }
}

class VihiSkeletonAvatar extends StatelessWidget {
  const VihiSkeletonAvatar({super.key, this.size = 48, this.tone})
    : assert(size >= 0);

  final double size;
  final VihiSkeletonTone? tone;

  @override
  Widget build(BuildContext context) {
    return VihiSkeleton(
      width: size,
      height: size,
      shape: BoxShape.circle,
      tone: tone,
    );
  }
}

class VihiSkeletonCard extends StatelessWidget {
  const VihiSkeletonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin,
    this.borderRadius = AppSpacing.radiusLg,
    this.tone = VihiSkeletonTone.light,
  }) : assert(borderRadius >= 0);

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VihiSkeletonTone tone;

  @override
  Widget build(BuildContext context) {
    final isDark = tone == VihiSkeletonTone.dark;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : context.colors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : context.colors.border.withValues(alpha: 0.5),
        ),
      ),
      child: child,
    );
  }
}

class VihiSkeletonVideoTile extends StatelessWidget {
  const VihiSkeletonVideoTile({
    super.key,
    this.tone = VihiSkeletonTone.light,
    this.showFooter = true,
  });

  final VihiSkeletonTone tone;
  final bool showFooter;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        VihiSkeleton(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          tone: tone,
        ),
        if (showFooter)
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VihiSkeletonLine(height: 8, widthFactor: 0.72, tone: tone),
                const SizedBox(height: 6),
                VihiSkeletonLine(height: 8, widthFactor: 0.44, tone: tone),
              ],
            ),
          ),
      ],
    );
  }
}

class VihiSkeletonVideoGrid extends StatelessWidget {
  const VihiSkeletonVideoGrid({
    super.key,
    this.itemCount = 12,
    this.crossAxisCount = 3,
    this.padding = const EdgeInsets.all(8),
    this.spacing = 8,
    this.aspectRatio = 130 / 201,
    this.tone = VihiSkeletonTone.light,
  }) : assert(itemCount >= 0),
       assert(crossAxisCount > 0),
       assert(spacing >= 0),
       assert(aspectRatio > 0);

  final int itemCount;
  final int crossAxisCount;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final double aspectRatio;
  final VihiSkeletonTone tone;

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      tone: tone,
      child: GridView.builder(
        physics: const ClampingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: padding,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: aspectRatio,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) => VihiSkeletonVideoTile(tone: tone),
      ),
    );
  }
}

class VihiSkeletonUserRow extends StatelessWidget {
  const VihiSkeletonUserRow({
    super.key,
    this.tone = VihiSkeletonTone.light,
    this.showAction = true,
  });

  final VihiSkeletonTone tone;
  final bool showAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: VihiSkeletonCard(
        tone: tone,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            VihiSkeletonAvatar(size: 48, tone: tone),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VihiSkeletonLine(widthFactor: 0.58, height: 15, tone: tone),
                  const SizedBox(height: 8),
                  VihiSkeletonLine(widthFactor: 0.36, height: 12, tone: tone),
                ],
              ),
            ),
            if (showAction) ...[
              const SizedBox(width: 12),
              VihiSkeleton(
                width: 92,
                height: 36,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                tone: tone,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class VihiSkeletonConversationRow extends StatelessWidget {
  const VihiSkeletonConversationRow({
    super.key,
    this.tone = VihiSkeletonTone.light,
  });

  final VihiSkeletonTone tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          VihiSkeletonAvatar(size: 56, tone: tone),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VihiSkeletonLine(widthFactor: 0.52, height: 16, tone: tone),
                const SizedBox(height: 9),
                VihiSkeletonLine(widthFactor: 0.76, height: 13, tone: tone),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              VihiSkeletonLine(width: 38, height: 10, tone: tone),
              const SizedBox(height: 10),
              VihiSkeleton(
                width: 20,
                height: 20,
                shape: BoxShape.circle,
                tone: tone,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class VihiSkeletonReviewCard extends StatelessWidget {
  const VihiSkeletonReviewCard({super.key, this.tone = VihiSkeletonTone.light});

  final VihiSkeletonTone tone;

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonCard(
      tone: tone,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VihiSkeleton(
                width: 64,
                height: 88,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                tone: tone,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: VihiSkeletonLine(
                            height: 16,
                            widthFactor: 0.82,
                            tone: tone,
                          ),
                        ),
                        const SizedBox(width: 12),
                        VihiSkeleton(
                          width: 70,
                          height: 24,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusFull,
                          ),
                          tone: tone,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    VihiSkeletonLine(widthFactor: 0.52, height: 20, tone: tone),
                    const SizedBox(height: 12),
                    VihiSkeletonLine(widthFactor: 0.38, height: 12, tone: tone),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              VihiSkeletonLine(width: 100, height: 14, tone: tone),
              const Spacer(),
              VihiSkeletonLine(width: 88, height: 14, tone: tone),
            ],
          ),
        ],
      ),
    );
  }
}

class VihiSkeletonMediaCard extends StatelessWidget {
  const VihiSkeletonMediaCard({super.key, this.tone = VihiSkeletonTone.light});

  final VihiSkeletonTone tone;

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonCard(
      tone: tone,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VihiSkeleton(
                width: 64,
                height: 64,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                tone: tone,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VihiSkeletonLine(widthFactor: 0.72, height: 17, tone: tone),
                    const SizedBox(height: 9),
                    VihiSkeletonLine(widthFactor: 0.44, height: 13, tone: tone),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          VihiSkeletonLine(widthFactor: 0.94, height: 13, tone: tone),
          const SizedBox(height: 8),
          VihiSkeletonLine(widthFactor: 0.66, height: 13, tone: tone),
          const SizedBox(height: 16),
          Row(
            children: [
              VihiSkeleton(
                width: 82,
                height: 28,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                tone: tone,
              ),
              const SizedBox(width: 8),
              VihiSkeleton(
                width: 98,
                height: 28,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                tone: tone,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class VihiSkeletonProfileHeader extends StatelessWidget {
  const VihiSkeletonProfileHeader({
    super.key,
    this.tone = VihiSkeletonTone.light,
  });

  final VihiSkeletonTone tone;

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      tone: tone,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          children: [
            Row(
              children: [
                VihiSkeletonAvatar(size: 86, tone: tone),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VihiSkeletonLine(
                        widthFactor: 0.62,
                        height: 20,
                        tone: tone,
                      ),
                      const SizedBox(height: 10),
                      VihiSkeletonLine(
                        widthFactor: 0.42,
                        height: 14,
                        tone: tone,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: List.generate(3, (index) {
                return Expanded(
                  child: Column(
                    children: [
                      VihiSkeletonLine(width: 36, height: 18, tone: tone),
                      const SizedBox(height: 8),
                      VihiSkeletonLine(width: 58, height: 12, tone: tone),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: VihiSkeleton(
                    height: 40,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                    tone: tone,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: VihiSkeleton(
                    height: 40,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                    tone: tone,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class VihiSkeletonDetailPage extends StatelessWidget {
  const VihiSkeletonDetailPage({super.key, this.tone = VihiSkeletonTone.light});

  final VihiSkeletonTone tone;

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      tone: tone,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          VihiSkeleton(
            height: 210,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            tone: tone,
          ),
          const SizedBox(height: 18),
          VihiSkeletonLine(widthFactor: 0.78, height: 22, tone: tone),
          const SizedBox(height: 12),
          VihiSkeletonLine(widthFactor: 0.92, height: 14, tone: tone),
          const SizedBox(height: 8),
          VihiSkeletonLine(widthFactor: 0.64, height: 14, tone: tone),
          const SizedBox(height: 20),
          VihiSkeletonMediaCard(tone: tone),
          VihiSkeletonMediaCard(tone: tone),
        ],
      ),
    );
  }
}

class VihiSkeletonFullscreenVideo extends StatelessWidget {
  const VihiSkeletonFullscreenVideo({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: SafeArea(
        child: VihiSkeletonGroup(
          tone: VihiSkeletonTone.dark,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 9 / 16,
                      child: VihiSkeleton(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusLg,
                        ),
                        tone: VihiSkeletonTone.dark,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 18,
                bottom: 118,
                child: Column(
                  children: List.generate(4, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: VihiSkeleton(
                        width: 42,
                        height: 42,
                        shape: BoxShape.circle,
                        tone: VihiSkeletonTone.dark,
                      ),
                    );
                  }),
                ),
              ),
              Positioned(
                left: 18,
                right: 86,
                bottom: 42,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    VihiSkeletonLine(
                      widthFactor: 0.42,
                      height: 16,
                      tone: VihiSkeletonTone.dark,
                    ),
                    SizedBox(height: 12),
                    VihiSkeletonLine(
                      widthFactor: 0.86,
                      height: 14,
                      tone: VihiSkeletonTone.dark,
                    ),
                    SizedBox(height: 8),
                    VihiSkeletonLine(
                      widthFactor: 0.58,
                      height: 14,
                      tone: VihiSkeletonTone.dark,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
