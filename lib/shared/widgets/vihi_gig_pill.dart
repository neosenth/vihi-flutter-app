import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';

class VihiGigPillOverlay extends StatelessWidget {
  const VihiGigPillOverlay({
    super.key,
    this.thumbnailWidth,
    this.thumbnailHeight,
  });

  final double? thumbnailWidth;
  final double? thumbnailHeight;

  @override
  Widget build(BuildContext context) {
    final width = thumbnailWidth;
    final height = thumbnailHeight;
    if (width != null && height != null) {
      return _AlignedGigPill(
        spec: _VihiGigPillSpec.fromThumbnail(width: width, height: height),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : 120.0;
        final height =
            constraints.maxHeight.isFinite && constraints.maxHeight > 0
            ? constraints.maxHeight
            : 180.0;
        return _AlignedGigPill(
          spec: _VihiGigPillSpec.fromThumbnail(width: width, height: height),
        );
      },
    );
  }
}

class _AlignedGigPill extends StatelessWidget {
  const _AlignedGigPill({required this.spec});

  final _VihiGigPillSpec spec;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.only(top: spec.inset, right: spec.inset),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spec.horizontalPadding,
                vertical: spec.verticalPadding,
              ),
              child: Text(
                AppLocalizations.of(context)!.gigLabel,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: spec.fontSize,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VihiGigPillSpec {
  const _VihiGigPillSpec({
    required this.inset,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.fontSize,
  });

  final double inset;
  final double horizontalPadding;
  final double verticalPadding;
  final double fontSize;

  static const double _referenceWidth = 170;
  static const double _referenceHeight = 210;
  static const double _minimumScale = 0.72;
  static const double _maximumScale = 1.0;

  factory _VihiGigPillSpec.fromThumbnail({
    required double width,
    required double height,
  }) {
    final safeWidth = width > 0 ? width : _referenceWidth;
    final safeHeight = height > 0 ? height : _referenceHeight;
    final scale =
        ((safeWidth / _referenceWidth) < (safeHeight / _referenceHeight)
                ? (safeWidth / _referenceWidth)
                : (safeHeight / _referenceHeight))
            .clamp(_minimumScale, _maximumScale);
    final normalized =
        ((scale - _minimumScale) / (_maximumScale - _minimumScale)).clamp(
          0.0,
          1.0,
        );

    return _VihiGigPillSpec(
      inset: _lerp(6, 10, normalized),
      horizontalPadding: _lerp(7, 9, normalized),
      verticalPadding: _lerp(2, 3, normalized),
      fontSize: _lerp(10, 11, normalized),
    );
  }

  static double _lerp(double start, double end, double t) {
    return start + (end - start) * t;
  }
}
