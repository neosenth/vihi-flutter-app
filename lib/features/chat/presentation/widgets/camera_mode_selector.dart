import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/vihi_colors.dart';

class CameraModeSelector extends StatefulWidget {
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
  State<CameraModeSelector> createState() => _CameraModeSelectorState();
}

class _CameraModeSelectorState extends State<CameraModeSelector> {
  static const double _selectorWidth = 300;
  static const double _selectorHeight = 44;
  static const double _labelWidth = 112;
  static const double _sideAlignment = 0.92;
  static const double _dragTravel = 96;
  static const double _snapThreshold = 42;

  double _dragOffset = 0;
  bool _isDragging = false;
  bool _didSendThresholdHaptic = false;

  @override
  Widget build(BuildContext context) {
    final progress = _modeProgress();
    final photoAlignment = _lerp(0, -_sideAlignment, progress);
    final videoAlignment = _lerp(_sideAlignment, 0, progress);

    return Opacity(
      opacity: widget.enabled ? 1 : 0.7,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: widget.enabled ? _handleDragStart : null,
        onHorizontalDragUpdate: widget.enabled ? _handleDragUpdate : null,
        onHorizontalDragEnd: widget.enabled ? _handleDragEnd : null,
        onHorizontalDragCancel: widget.enabled ? _handleDragCancel : null,
        child: SizedBox(
          width: double.infinity,
          height: _selectorHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: SizedBox(
                  width: _selectorWidth,
                  height: _selectorHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedAlign(
                        duration: _isDragging
                            ? Duration.zero
                            : const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment(photoAlignment, 0),
                        child: SizedBox(
                          width: _labelWidth,
                          child: _ModeButton(
                            key: const Key('camera-mode-photo'),
                            label: widget.photoLabel,
                            selectedAmount: 1 - progress,
                            onTap: widget.enabled ? _handlePhotoTap : null,
                          ),
                        ),
                      ),
                      AnimatedAlign(
                        duration: _isDragging
                            ? Duration.zero
                            : const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment(videoAlignment, 0),
                        child: SizedBox(
                          width: _labelWidth,
                          child: _ModeButton(
                            key: const Key('camera-mode-video'),
                            label: widget.videoLabel,
                            selectedAmount: progress,
                            onTap: widget.enabled ? _handleVideoTap : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: -8,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 4,
                    height: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.colors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _modeProgress() {
    final baseProgress = widget.isPhotoMode ? 0.0 : 1.0;
    if (!_isDragging) {
      return baseProgress;
    }
    return (baseProgress - (_dragOffset / _dragTravel)).clamp(0.0, 1.0);
  }

  double _lerp(double start, double end, double progress) {
    return start + (end - start) * progress;
  }

  void _handlePhotoTap() {
    if (!widget.isPhotoMode) {
      HapticFeedback.selectionClick();
    }
    widget.onPhotoTap();
  }

  void _handleVideoTap() {
    if (widget.isPhotoMode) {
      HapticFeedback.selectionClick();
    }
    widget.onVideoTap();
  }

  void _handleDragStart(DragStartDetails details) {
    setState(() {
      _dragOffset = 0;
      _isDragging = true;
      _didSendThresholdHaptic = false;
    });
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    final nextOffset = (_dragOffset + delta).clamp(-_dragTravel, _dragTravel);
    final crossedThreshold = widget.isPhotoMode
        ? nextOffset <= -_snapThreshold
        : nextOffset >= _snapThreshold;

    if (crossedThreshold && !_didSendThresholdHaptic) {
      _didSendThresholdHaptic = true;
      HapticFeedback.lightImpact();
    } else if (!crossedThreshold && _didSendThresholdHaptic) {
      _didSendThresholdHaptic = false;
    }

    setState(() => _dragOffset = nextOffset);
  }

  void _handleDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final alreadySentThresholdHaptic = _didSendThresholdHaptic;
    final shouldSwitch = widget.isPhotoMode
        ? _dragOffset <= -_snapThreshold || velocity < -420
        : _dragOffset >= _snapThreshold || velocity > 420;

    setState(() {
      _dragOffset = 0;
      _isDragging = false;
      _didSendThresholdHaptic = false;
    });

    if (!shouldSwitch) {
      return;
    }

    if (!alreadySentThresholdHaptic) {
      HapticFeedback.selectionClick();
    }
    if (widget.isPhotoMode) {
      widget.onVideoTap();
    } else {
      widget.onPhotoTap();
    }
  }

  void _handleDragCancel() {
    setState(() {
      _dragOffset = 0;
      _isDragging = false;
      _didSendThresholdHaptic = false;
    });
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    super.key,
    required this.label,
    required this.selectedAmount,
    required this.onTap,
  });

  final String label;
  final double selectedAmount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final inactiveColor = Colors.white.withValues(alpha: 0.35);
    final color = Color.lerp(inactiveColor, context.colors.primary, selectedAmount)!;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
