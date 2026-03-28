import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class ConfirmHiringScreen extends StatefulWidget {
  final String engineerName;
  final bool isGigSeeker;

  const ConfirmHiringScreen({
    super.key,
    required this.engineerName,
    this.isGigSeeker = false,
  });

  @override
  State<ConfirmHiringScreen> createState() => _ConfirmHiringScreenState();
}

class _ConfirmHiringScreenState extends State<ConfirmHiringScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Animation Part
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Confetti circles (Mocked with dots)
                      ...List.generate(12, (index) {
                        final angle = (index * 30) * math.pi / 180;
                        final radius = 60.0 + (20 * _controller.value);
                        return Transform.translate(
                          offset: Offset(
                            math.cos(angle) * radius,
                            math.sin(angle) * radius,
                          ),
                          child: Opacity(
                            opacity: (1 - _controller.value).clamp(0.0, 1.0),
                            child: Container(
                              width: index % 2 == 0 ? 8 : 12,
                              height: index % 2 == 0 ? 8 : 12,
                              decoration: BoxDecoration(
                                color: [
                                  Colors.blue,
                                  Colors.orange,
                                  Colors.red,
                                  Colors.green,
                                ][index % 4],
                                shape: index % 3 == 0
                                    ? BoxShape.circle
                                    : BoxShape.rectangle,
                                borderRadius: index % 3 != 0
                                    ? BorderRadius.circular(2)
                                    : null,
                              ),
                            ),
                          ),
                        );
                      }),
                      ScaleTransition(
                        scale: _scaleAnimation,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF81C784,
                            ).withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 110,
                              height: 110,
                              decoration: const BoxDecoration(
                                color: Color(0xFF81C784),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Iconsax.tick_circle_copy,
                                color: Colors.white,
                                size: 70,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 48),
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Text(
                      widget.isGigSeeker
                          ? context.l10n.youAreHired
                          : context.l10n.hiredExclamation,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.isGigSeeker
                          ? context.l10n.youHaveBeenHiredBy(widget.engineerName)
                          : context.l10n.hiringOfConfirmed(widget.engineerName),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      DateFormat('dd MMM yyyy').format(DateTime.now()),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusXl,
                        ),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      context.l10n.continueToChat,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
