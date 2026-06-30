import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/theme/vihi_colors.dart';
import 'vihi_pressable.dart';

class ReportOption<T> {
  final String label;
  final T value;

  const ReportOption({required this.label, required this.value});
}

/// Generic report bottom sheet that matches the dark-themed design with radio buttons.
class VihiReportBottomSheet<T> extends StatefulWidget {
  const VihiReportBottomSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.onReport,
    this.primaryButtonLabel,
    this.otherValue,
    this.isLightMode = false,
    this.autoClose = true,
  });

  final String title;
  final String subtitle;
  final List<ReportOption<T>> options;
  final String? primaryButtonLabel;
  final T? otherValue;
  final bool isLightMode;

  /// If true (default), the sheet automatically pops after [onReport] completes.
  /// Set to false when the caller manages the sheet's lifecycle itself (e.g.,
  /// to show an in-sheet confirmation view).
  final bool autoClose;

  /// Called when user taps the primary button.
  /// Passes the selected option and the text from the 'Other' field (if selected).
  final Future<void> Function(T selectedValue, String? otherText) onReport;

  static Future<void> show<T>(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<ReportOption<T>> options,
    required Future<void> Function(T selectedValue, String? otherText) onReport,
    String? primaryButtonLabel,
    T? otherValue,
    bool isLightMode = false,
    bool autoClose = true,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (ctx) => VihiReportBottomSheet<T>(
        title: title,
        subtitle: subtitle,
        options: options,
        onReport: onReport,
        primaryButtonLabel: primaryButtonLabel,
        otherValue: otherValue,
        isLightMode: isLightMode,
        autoClose: autoClose,
      ),
    );
  }

  @override
  State<VihiReportBottomSheet<T>> createState() =>
      _VihiReportBottomSheetState<T>();
}

class _VihiReportBottomSheetState<T> extends State<VihiReportBottomSheet<T>> {
  T? _selectedOption;
  final TextEditingController _otherController = TextEditingController();
  final FocusNode _otherFocusNode = FocusNode();
  bool _submitting = false;

  @override
  void dispose() {
    _otherController.dispose();
    _otherFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleReport() async {
    if (_selectedOption == null || _submitting) return;

    setState(() => _submitting = true);
    try {
      final isOther = _selectedOption == widget.otherValue;
      final otherText = isOther ? _otherController.text.trim() : null;
      await widget.onReport(_selectedOption as T, otherText);
      if (mounted && widget.autoClose) Navigator.of(context).pop();
    } catch (e) {
      // Error handling is handled by the caller or show a snackbar here if needed
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: widget.isLightMode ? Colors.white : const Color(0xFF1E1E1E),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDragHandle(),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 12),
                      _buildHeader(),
                      const SizedBox(height: 32),
                      ...widget.options.map((opt) => _buildOptionRow(opt)),
                      const SizedBox(height: 8),
                      if (widget.otherValue != null) _buildOtherSection(),
                      const SizedBox(height: 32),
                      _buildSubmitButton(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: widget.isLightMode
                ? Colors.black.withValues(alpha: 0.1)
                : Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: widget.isLightMode ? Colors.black : Colors.white,
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: widget.isLightMode
                ? Colors.black.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.6),
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildOptionRow(ReportOption<T> option) {
    final isSelected = _selectedOption == option.value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        VihiPressable(
          onTap: () {
            setState(() {
              _selectedOption = option.value;
            });
            if (_selectedOption != widget.otherValue) {
              _otherFocusNode.unfocus();
            }
          },
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              _buildRadio(isSelected),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.label,
                  style: TextStyle(
                    color: widget.isLightMode ? Colors.black : Colors.white,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRadio(bool isSelected) {
    final colors = context.colors;
    if (!isSelected) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.isLightMode
                ? Colors.black.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.2),
            width: 1.2,
          ),
          color: widget.isLightMode
              ? Colors.black.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.08),
        ),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.primary, width: 1.8),
        color: widget.isLightMode ? Colors.transparent : Colors.white,
      ),
      child: Center(
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildOtherSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          context.l10n.otherLabel,
          style: TextStyle(
            color: widget.isLightMode ? Colors.black : Colors.white,
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 93,
          decoration: BoxDecoration(
            color: widget.isLightMode ? Colors.white : const Color(0xFF2C2C2E),
            borderRadius: BorderRadius.circular(16),
            border: widget.isLightMode
                ? Border.all(color: const Color(0xFFE5E5EA))
                : null,
          ),
          child: TextField(
            controller: _otherController,
            focusNode: _otherFocusNode,
            onTap: () {
              setState(() {
                _selectedOption = widget.otherValue;
              });
              _otherFocusNode.requestFocus();
            },
            maxLines: 4,
            style: TextStyle(
              color: widget.isLightMode ? Colors.black : Colors.white,
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: context.l10n.reportOtherPlaceholder,
              hintStyle: TextStyle(
                color: widget.isLightMode
                    ? Colors.black.withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.4),
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 14,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: context.colors.primary,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    final colors = context.colors;
    final canSubmit = _selectedOption != null;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: canSubmit && !_submitting ? _handleReport : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: colors.primary.withValues(alpha: 0.5),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
          elevation: 0,
        ),
        child: _submitting
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                widget.primaryButtonLabel ?? 'Report and Block',
                style: TextStyle(
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
