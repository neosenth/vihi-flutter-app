import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/constants/app_spacing.dart';

class VihiInputDecorations {
  VihiInputDecorations._();

  static OutlineInputBorder _outlineFromTheme(
    BuildContext context, {
    required InputBorder? fallback,
  }) {
    final border = fallback;
    if (border is OutlineInputBorder) return border;
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
    );
  }

  static InputDecoration standard(
    BuildContext context, {
    String? labelText,
    String? hintText,
    String? errorText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    bool filled = true,
    Color? fillColor,
    EdgeInsetsGeometry? contentPadding,
    String? counterText,
    bool alignLabelWithHint = false,
    Color? enabledBorderColor,
    Color? focusedBorderColor,
    Color? errorBorderColor,
    FloatingLabelBehavior? floatingLabelBehavior,
  }) {
    final theme = Theme.of(context);
    final inputTheme = theme.inputDecorationTheme;
    final colorScheme = theme.colorScheme;

    final enabled = _outlineFromTheme(
      context,
      fallback: inputTheme.enabledBorder ?? inputTheme.border,
    );
    final focused = _outlineFromTheme(
      context,
      fallback:
          inputTheme.focusedBorder ??
          inputTheme.enabledBorder ??
          inputTheme.border,
    );
    final error = _outlineFromTheme(
      context,
      fallback:
          inputTheme.errorBorder ??
          inputTheme.enabledBorder ??
          inputTheme.border,
    );
    final focusedError = _outlineFromTheme(
      context,
      fallback:
          inputTheme.focusedErrorBorder ??
          inputTheme.errorBorder ??
          inputTheme.border,
    );

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      counterText: counterText,
      alignLabelWithHint: alignLabelWithHint,
      filled: filled,
      fillColor: fillColor ?? colorScheme.surface,
      contentPadding: contentPadding ?? inputTheme.contentPadding,
      labelStyle: inputTheme.labelStyle,
      floatingLabelStyle: inputTheme.floatingLabelStyle,
      hintStyle: inputTheme.hintStyle,
      errorStyle: inputTheme.errorStyle,
      floatingLabelBehavior: floatingLabelBehavior,
      border: enabled.copyWith(
        borderSide: enabled.borderSide.copyWith(
          color: enabledBorderColor ?? enabled.borderSide.color,
        ),
      ),
      enabledBorder: enabled.copyWith(
        borderSide: enabled.borderSide.copyWith(
          color: enabledBorderColor ?? enabled.borderSide.color,
        ),
      ),
      focusedBorder: focused.copyWith(
        borderSide: focused.borderSide.copyWith(
          color: focusedBorderColor ?? focused.borderSide.color,
        ),
      ),
      errorBorder: error.copyWith(
        borderSide: error.borderSide.copyWith(
          color: errorBorderColor ?? error.borderSide.color,
        ),
      ),
      focusedErrorBorder: focusedError.copyWith(
        borderSide: focusedError.borderSide.copyWith(
          color: errorBorderColor ?? focusedError.borderSide.color,
        ),
      ),
    );
  }

  static InputDecoration search(
    BuildContext context, {
    required String hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? counterText,
  }) {
    return standard(
      context,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      counterText: counterText,
      labelText: null,
      filled: true,
      floatingLabelBehavior: FloatingLabelBehavior.never,
    );
  }
}

class VihiLabeledField extends StatelessWidget {
  final String label;
  final Widget field;
  final String? helperText;
  final TextStyle? labelStyle;
  final TextStyle? helperStyle;
  final double leftInset;
  final double labelBottomSpacing;
  final TextAlign labelTextAlign;

  const VihiLabeledField({
    super.key,
    required this.label,
    required this.field,
    this.helperText,
    this.labelStyle,
    this.helperStyle,
    this.leftInset = AppSpacing.sm,
    this.labelBottomSpacing = AppSpacing.sm,
    this.labelTextAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(left: leftInset),
          child: Text(
            label,
            style: labelStyle ?? theme.textTheme.labelMedium,
            textAlign: labelTextAlign,
          ),
        ),
        SizedBox(height: labelBottomSpacing),
        field,
        if (helperText != null && helperText!.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: EdgeInsets.only(left: leftInset),
            child: Text(
              helperText!,
              style:
                  helperStyle ??
                  theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                  ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Text field widget with floating label
class VihiTextField extends StatelessWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final bool autofocus;
  final int? maxLength;
  final int? maxLines;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final String? errorText;
  final InputDecoration? decoration;
  final bool readOnly;
  final TextStyle? style;
  final VoidCallback? onTap;
  final ScrollController? scrollController;
  final Iterable<String>? autofillHints;

  const VihiTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLength,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.inputFormatters,
    this.focusNode,
    this.errorText,
    this.decoration,
    this.readOnly = false,
    this.style,
    this.onTap,
    this.scrollController,
    this.autofillHints,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputDecoration =
        decoration ??
        VihiInputDecorations.standard(
          context,
          labelText: label,
          hintText: hint,
          errorText: errorText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          counterText: '',
        );

    // If custom decoration is provided but suffixIcon is also provided separately,
    // merge them (custom decoration takes precedence)
    final finalDecoration = decoration != null && suffixIcon != null
        ? inputDecoration.copyWith(suffixIcon: suffixIcon)
        : inputDecoration;

    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
      enabled: enabled,
      autofocus: autofocus,
      maxLength: maxLength,
      maxLines: maxLines,
      inputFormatters: inputFormatters,
      focusNode: focusNode,
      style: style ?? theme.textTheme.bodyMedium,
      decoration: finalDecoration,
      scrollController: scrollController,
      autofillHints: autofillHints,
    );
  }
}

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
      style: theme.textTheme.bodyMedium,
      decoration: VihiInputDecorations.search(
        context,
        hintText: hintText,
        counterText: '',
        prefixIcon: prefixIcon,
        suffixIcon:
            suffixIcon ??
            Icon(Icons.search_rounded, color: theme.colorScheme.primary),
      ),
    );
  }
}

/// Clearable text field with X button
class VihiClearableTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextInputType? keyboardType;
  final bool autofocus;
  final String? errorText;
  final InputDecoration? decoration;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;

  const VihiClearableTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.keyboardType,
    this.autofocus = false,
    this.errorText,
    this.decoration,
    this.focusNode,
    this.textInputAction,
  });

  @override
  State<VihiClearableTextField> createState() => _VihiClearableTextFieldState();
}

class _VihiClearableTextFieldState extends State<VihiClearableTextField> {
  late TextEditingController _controller;
  bool _showClear = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
    _showClear = _controller.text.isNotEmpty;
  }

  void _onTextChanged() {
    setState(() {
      _showClear = _controller.text.isNotEmpty;
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    } else {
      _controller.removeListener(_onTextChanged);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VihiTextField(
      label: widget.label,
      hint: widget.hint,
      controller: _controller,
      validator: widget.validator,
      onChanged: widget.onChanged,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofocus: widget.autofocus,
      focusNode: widget.focusNode,
      errorText: widget.errorText,
      decoration: widget.decoration,
      suffixIcon: _showClear
          ? IconButton(
              icon: const Icon(Iconsax.close_circle_copy, size: 20),
              onPressed: () {
                _controller.clear();
                widget.onChanged?.call('');
              },
            )
          : null,
    );
  }
}
