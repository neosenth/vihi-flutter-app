import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum EditorTooltipPlacement { above, below }

class EditorLongPressTooltip extends StatefulWidget {
  const EditorLongPressTooltip({
    super.key,
    required this.message,
    required this.child,
    this.enabled = true,
    this.placement = EditorTooltipPlacement.above,
    this.waitDuration = const Duration(milliseconds: 500),
    this.hideDelay = const Duration(milliseconds: 450),
  });

  final String? message;
  final Widget child;
  final bool enabled;
  final EditorTooltipPlacement placement;
  final Duration waitDuration;
  final Duration hideDelay;

  @override
  State<EditorLongPressTooltip> createState() => _EditorLongPressTooltipState();
}

class _EditorLongPressTooltipState extends State<EditorLongPressTooltip> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;
  Timer? _hideTimer;

  bool get _canShow =>
      widget.enabled &&
      widget.message != null &&
      widget.message!.trim().isNotEmpty;

  @override
  void didUpdateWidget(EditorLongPressTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_canShow || oldWidget.message != widget.message) {
      _removeTooltip();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _entry?.remove();
    super.dispose();
  }

  void _showTooltip(LongPressStartDetails details) {
    if (!_canShow || _entry != null) return;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _hideTimer?.cancel();
    _entry = OverlayEntry(
      builder: (_) {
        final above = widget.placement == EditorTooltipPlacement.above;
        return Positioned.fill(
          child: IgnorePointer(
            child: CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: above
                  ? Alignment.topCenter
                  : Alignment.bottomCenter,
              followerAnchor: above
                  ? Alignment.bottomCenter
                  : Alignment.topCenter,
              offset: Offset(0, above ? -8 : 8),
              child: UnconstrainedBox(
                alignment: above ? Alignment.bottomCenter : Alignment.topCenter,
                child: _EditorTooltipBubble(message: widget.message!.trim()),
              ),
            ),
          ),
        );
      },
    );
    overlay.insert(_entry!);
    HapticFeedback.selectionClick();
  }

  void _hideTooltip() {
    if (_entry == null) return;
    _hideTimer?.cancel();
    _hideTimer = Timer(widget.hideDelay, _removeTooltip);
  }

  void _removeTooltip() {
    _hideTimer?.cancel();
    _hideTimer = null;
    _entry?.remove();
    _entry = null;
  }

  @override
  Widget build(BuildContext context) {
    if (!_canShow) return widget.child;

    return CompositedTransformTarget(
      link: _link,
      child: Semantics(
        label: widget.message!.trim(),
        child: RawGestureDetector(
          behavior: HitTestBehavior.deferToChild,
          gestures: {
            LongPressGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  LongPressGestureRecognizer
                >(
                  () => LongPressGestureRecognizer(
                    debugOwner: this,
                    duration: widget.waitDuration,
                  ),
                  (recognizer) {
                    recognizer.onLongPressStart = _showTooltip;
                    recognizer.onLongPressEnd = (_) => _hideTooltip();
                    recognizer.onLongPressUp = _hideTooltip;
                    recognizer.onLongPressCancel = _removeTooltip;
                  },
                ),
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _EditorTooltipBubble extends StatelessWidget {
  const _EditorTooltipBubble({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xE61E1E1E),
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
