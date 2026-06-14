import 'package:flutter/material.dart';

import 'vihi_image.dart';

/// Circular avatar backed by [VihiImage.provider] with a graceful fallback.
///
/// Unlike a raw `CircleAvatar(backgroundImage: VihiImage.provider(url))`, this
/// widget handles image-load failures: a dropped network / failed host lookup
/// renders [fallback] instead of letting the error propagate to the global
/// `FlutterError.onError` handler (where it would otherwise be recorded as a
/// crash). It also shows [fallback] when [url] is null or empty.
///
/// Pass an already-sanitized URL (e.g. via `SafeUrl`) when the source is
/// untrusted -- this widget does not sanitize.
///
/// ```dart
/// VihiAvatar(
///   radius: 24,
///   url: avatarUrl,
///   backgroundColor: AppColors.divider,
///   fallback: Text(initial),
/// )
/// ```
class VihiAvatar extends StatefulWidget {
  const VihiAvatar({
    super.key,
    required this.radius,
    this.url,
    this.backgroundColor,
    this.fallback,
  });

  /// Avatar image URL. When null/empty -- or when the image fails to load --
  /// [fallback] is shown instead.
  final String? url;
  final double radius;
  final Color? backgroundColor;

  /// Shown when there is no image or the image fails to load (e.g. an initials
  /// [Text] or a person [Icon]).
  final Widget? fallback;

  @override
  State<VihiAvatar> createState() => _VihiAvatarState();
}

class _VihiAvatarState extends State<VihiAvatar> {
  bool _failed = false;

  bool get _hasImage =>
      !_failed && widget.url != null && widget.url!.isNotEmpty;

  @override
  void didUpdateWidget(VihiAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new URL deserves a fresh load attempt.
    if (oldWidget.url != widget.url) {
      _failed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _hasImage;
    return CircleAvatar(
      radius: widget.radius,
      backgroundColor: widget.backgroundColor,
      backgroundImage: hasImage ? VihiImage.provider(widget.url!) : null,
      onBackgroundImageError: hasImage
          ? (exception, stackTrace) {
              if (mounted && !_failed) {
                setState(() => _failed = true);
              }
            }
          : null,
      child: hasImage ? null : widget.fallback,
    );
  }
}
