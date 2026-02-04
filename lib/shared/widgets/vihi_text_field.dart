import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/constants/app_colors.dart';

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
  final int maxLines;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final String? errorText;
  final InputDecoration? decoration;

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
  });

  @override
  Widget build(BuildContext context) {
    // Use custom decoration if provided, otherwise build default
    final inputDecoration =
        decoration ??
        InputDecoration(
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
      enabled: enabled,
      autofocus: autofocus,
      maxLength: maxLength,
      maxLines: maxLines,
      inputFormatters: inputFormatters,
      focusNode: focusNode,
      style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
      decoration: finalDecoration,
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
      autofocus: widget.autofocus,
      errorText: widget.errorText,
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
