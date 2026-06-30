import 'package:flutter/material.dart';

import '../../core/constants/app_typography.dart';
import '../../core/theme/vihi_colors.dart';

/// Progress indicator for onboarding flow
class VihiProgressIndicator extends StatelessWidget {
  final int totalSteps;
  final int currentStep;
  final double height;

  const VihiProgressIndicator({
    super.key,
    required this.totalSteps,
    required this.currentStep,
    this.height = 4,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: List.generate(totalSteps, (index) {
        final isCompleted = index < currentStep;
        final isCurrent = index == currentStep;

        return Expanded(
          child: Container(
            height: height,
            margin: EdgeInsets.only(right: index < totalSteps - 1 ? 4 : 0),
            decoration: BoxDecoration(
              color: isCompleted || isCurrent
                  ? colors.textPrimary
                  : colors.border,
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        );
      }),
    );
  }
}

/// Loading overlay
class VihiLoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? message;

  const VihiLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: colors.overlay,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colors.primary,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      message!,
                      style: TextStyle(
                        fontFamily: context.appFontScheme.bodyFontFamily,
                        color: colors.textOnPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
