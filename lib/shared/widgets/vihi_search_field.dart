import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/constants/app_spacing.dart';

class VihiSearchField extends StatelessWidget {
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

  const VihiSearchField({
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
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textAlignVertical: TextAlignVertical.center,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: Colors.black,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: Colors.black.withValues(alpha: 0.4),
        ),
        counterText: '',
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon ??
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(
                Iconsax.search_normal_1_copy,
                color: colorScheme.primary.withValues(alpha: 0.8),
                size: 22,
              ),
            ),
        border: borderStyle,
        enabledBorder: borderStyle,
        focusedBorder: borderStyle.copyWith(
          borderSide: borderStyle.borderSide.copyWith(width: 1.2),
        ),
      ),
    );
  }
}
