import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class CameraModeSelector extends StatelessWidget {
  const CameraModeSelector({
    super.key,
    required this.photoLabel,
    required this.videoLabel,
    required this.isPhotoMode,
    required this.enabled,
    required this.onPhotoTap,
    required this.onVideoTap,
  });

  final String photoLabel;
  final String videoLabel;
  final bool isPhotoMode;
  final bool enabled;
  final VoidCallback onPhotoTap;
  final VoidCallback onVideoTap;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.7,
        child: SizedBox(
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                transform: Matrix4.translationValues(
                  isPhotoMode ? -52 : 52,
                  0,
                  0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 56,
                      child: Center(
                        child: _ModeButton(
                          key: const Key('camera-mode-photo'),
                          label: photoLabel,
                          isSelected: isPhotoMode,
                          onTap: onPhotoTap,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                    SizedBox(
                      width: 56,
                      child: Center(
                        child: _ModeButton(
                          key: const Key('camera-mode-video'),
                          label: videoLabel,
                          isSelected: !isPhotoMode,
                          onTap: onVideoTap,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: -10,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.35),
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
