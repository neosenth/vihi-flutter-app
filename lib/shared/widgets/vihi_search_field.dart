import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/constants/app_spacing.dart';

class VihiSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final String hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool autofocus;
  final bool enabled;
  final int? maxLength;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;

  const VihiSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.prefixIcon,
    this.suffixIcon,
    this.autofocus = false,
    this.enabled = true,
    this.maxLength,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
  });

  @override
  State<VihiSearchBar> createState() => _VihiSearchBarState();
}

class _VihiSearchBarState extends State<VihiSearchBar> {
  bool _showClear = false;

  @override
  void initState() {
    super.initState();
    _showClear = widget.controller.text.isNotEmpty;
    widget.controller.addListener(_updateClearButton);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateClearButton);
    super.dispose();
  }

  void _updateClearButton() {
    final show = widget.controller.text.isNotEmpty;
    if (_showClear != show) {
      setState(() {
        _showClear = show;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      borderSide: BorderSide(
        color: colorScheme.outline.withValues(alpha: 0.4),
        width: 1,
      ),
    );

    return TextField(
      controller: widget.controller,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      maxLength: widget.maxLength,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textAlignVertical: TextAlignVertical.center,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.45),
        ),
        counterText: '',
        filled: true,
        fillColor: colorScheme.surface,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        prefixIconColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return colorScheme.primary.withValues(alpha: 0.8);
          }
          return colorScheme.onSurface.withValues(alpha: 0.5);
        }),
        prefixIcon:
            widget.prefixIcon ??
            const Padding(
              padding: EdgeInsets.only(left: 16, right: 8),
              child: Icon(Iconsax.search_normal_1_copy, size: 20),
            ),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
        suffixIcon:
            widget.suffixIcon ??
            (_showClear
                ? IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () {
                      widget.controller.clear();
                      widget.onChanged?.call('');
                    },
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                  )
                : null),
        border: borderStyle,
        enabledBorder: borderStyle,
        focusedBorder: borderStyle.copyWith(
          borderSide: borderStyle.borderSide.copyWith(
            color: colorScheme.primary,
            width: 1.6,
          ),
        ),
      ),
    );
  }
}
