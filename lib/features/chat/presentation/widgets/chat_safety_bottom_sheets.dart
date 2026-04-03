import 'dart:async';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../profile/presentation/widgets/report_user_bottom_sheet.dart';

enum ChatSafetyMenuAction { report, block }

class ChatBlockSheetResult {
  final bool alsoReport;

  const ChatBlockSheetResult({required this.alsoReport});
}

class ChatReportSubmitOutcome {
  final bool showThankYou;
  final String? inlineErrorMessage;
  final String? postCloseMessage;

  const ChatReportSubmitOutcome.success({this.postCloseMessage})
    : showThankYou = true,
      inlineErrorMessage = null;

  const ChatReportSubmitOutcome.failure(this.inlineErrorMessage)
    : showThankYou = false,
      postCloseMessage = null;
}

class ChatSafetyActionSheet extends StatelessWidget {
  const ChatSafetyActionSheet({
    super.key,
    required this.allowReport,
    required this.allowBlock,
  });

  final bool allowReport;
  final bool allowBlock;

  static Future<ChatSafetyMenuAction?> show(
    BuildContext context, {
    required bool allowReport,
    required bool allowBlock,
  }) {
    return showModalBottomSheet<ChatSafetyMenuAction>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => ChatSafetyActionSheet(
        allowReport: allowReport,
        allowBlock: allowBlock,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ChatSheetHandle(),
              const SizedBox(height: 18),
              if (allowReport)
                _ActionTile(
                  icon: Iconsax.flag_copy,
                  label: l10n.report,
                  color: AppColors.error,
                  onTap: () {
                    Navigator.of(context).pop(ChatSafetyMenuAction.report);
                  },
                ),
              if (allowReport && allowBlock)
                const Divider(color: Color(0xFFE9ECEF), height: 1),
              if (allowBlock)
                _ActionTile(
                  icon: Icons.block,
                  label: l10n.block,
                  color: AppColors.error,
                  onTap: () {
                    Navigator.of(context).pop(ChatSafetyMenuAction.block);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatBlockBottomSheet extends StatefulWidget {
  const ChatBlockBottomSheet({super.key, required this.username});

  final String username;

  static Future<ChatBlockSheetResult?> show(
    BuildContext context, {
    required String username,
  }) {
    return showModalBottomSheet<ChatBlockSheetResult>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => ChatBlockBottomSheet(username: username),
    );
  }

  @override
  State<ChatBlockBottomSheet> createState() => _ChatBlockBottomSheetState();
}

class _ChatBlockBottomSheetState extends State<ChatBlockBottomSheet> {
  bool _alsoReport = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ChatSheetScaffold(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ChatSheetHandle(),
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F1EA),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.block,
                color: AppColors.textPrimary,
                size: 30,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.chatBlockTitle(widget.username),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.chatBlockDescription,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w400,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          _ToggleCard(
            value: _alsoReport,
            title: l10n.chatAlsoReportLabel,
            subtitle: l10n.chatAlsoReportMessage,
            onChanged: (value) {
              setState(() {
                _alsoReport = value;
              });
            },
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(
                      context,
                    ).pop(ChatBlockSheetResult(alsoReport: _alsoReport));
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                  ),
                  child: Text(l10n.block),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ChatReportBottomSheet extends StatefulWidget {
  const ChatReportBottomSheet({
    super.key,
    required this.hostContext,
    required this.username,
    required this.onSubmit,
    this.initialAlsoBlock = false,
  });

  final BuildContext hostContext;
  final String username;
  final bool initialAlsoBlock;
  final Future<ChatReportSubmitOutcome> Function(
    iv1.UserReportReason reason,
    String? details,
    bool alsoBlock,
  )
  onSubmit;

  static Future<void> show(
    BuildContext context, {
    required String username,
    required Future<ChatReportSubmitOutcome> Function(
      iv1.UserReportReason reason,
      String? details,
      bool alsoBlock,
    )
    onSubmit,
    bool initialAlsoBlock = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => ChatReportBottomSheet(
        hostContext: context,
        username: username,
        onSubmit: onSubmit,
        initialAlsoBlock: initialAlsoBlock,
      ),
    );
  }

  @override
  State<ChatReportBottomSheet> createState() => _ChatReportBottomSheetState();
}

class _ChatReportBottomSheetState extends State<ChatReportBottomSheet> {
  final TextEditingController _otherController = TextEditingController();
  iv1.UserReportReason? _selectedReason;
  late bool _alsoBlock;
  bool _submitting = false;
  bool _submitted = false;
  String? _errorMessage;
  Timer? _closeTimer;

  @override
  void initState() {
    super.initState();
    _alsoBlock = widget.initialAlsoBlock;
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    _otherController.dispose();
    super.dispose();
  }

  bool get _isOtherReason =>
      _selectedReason == iv1.UserReportReason.USER_REPORT_REASON_OTHER;

  Future<void> _handleSubmit() async {
    if (_selectedReason == null || _submitting) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    final outcome = await widget.onSubmit(
      _selectedReason!,
      _isOtherReason ? _otherController.text.trim() : null,
      _alsoBlock,
    );

    if (!mounted) return;

    if (outcome.showThankYou) {
      setState(() {
        _submitting = false;
        _submitted = true;
      });
      _closeTimer = Timer(const Duration(milliseconds: 1400), () {
        if (!mounted) return;
        Navigator.of(context).pop();
        final message = outcome.postCloseMessage;
        if (message != null && widget.hostContext.mounted) {
          AppSnackbar.show(widget.hostContext, message: message);
        }
      });
      return;
    }

    setState(() {
      _submitting = false;
      _errorMessage = outcome.inlineErrorMessage ?? context.l10n.errorGeneric;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return _ChatSheetScaffold(child: _buildThankYouState(context));
    }

    final l10n = context.l10n;
    return _ChatSheetScaffold(
      bottomInset: MediaQuery.of(context).viewInsets.bottom,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _ChatSheetHandle()),
          const SizedBox(height: 18),
          Text(
            l10n.reportWhyTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.reportWhySubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          ..._buildReasonOptions(context),
          const SizedBox(height: 12),
          _buildOtherField(context),
          const SizedBox(height: 16),
          _ToggleCard(
            value: _alsoBlock,
            title: l10n.chatAlsoBlockLabel(widget.username),
            subtitle: l10n.chatAlsoBlockMessage,
            onChanged: (value) {
              setState(() {
                _alsoBlock = value;
              });
            },
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 14),
            Text(
              _errorMessage!,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submitting ? null : _handleSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primary.withValues(
                  alpha: 0.5,
                ),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: Text(_alsoBlock ? l10n.chatReportAndBlock : l10n.report),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildReasonOptions(BuildContext context) {
    final options = <Widget>[
      ...userReportReasons.map(
        (reason) => _ReasonOptionRow(
          label: userReportReasonLabel(context, reason),
          selected: _selectedReason == reason,
          onTap: () {
            setState(() {
              _selectedReason = reason;
            });
          },
        ),
      ),
      _ReasonOptionRow(
        label: userReportReasonLabel(
          context,
          iv1.UserReportReason.USER_REPORT_REASON_OTHER,
        ),
        selected:
            _selectedReason == iv1.UserReportReason.USER_REPORT_REASON_OTHER,
        onTap: () {
          setState(() {
            _selectedReason = iv1.UserReportReason.USER_REPORT_REASON_OTHER;
          });
        },
      ),
    ];
    return options;
  }

  Widget _buildOtherField(BuildContext context) {
    final enabled = _isOtherReason;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: enabled ? 1 : 0.55,
      child: TextField(
        controller: _otherController,
        enabled: enabled,
        minLines: 3,
        maxLines: 4,
        decoration: InputDecoration(
          hintText: context.l10n.reportOtherPlaceholder,
          filled: true,
          fillColor: const Color(0xFFF8F9FA),
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE9ECEF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE9ECEF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  Widget _buildThankYouState(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Center(child: _ChatSheetHandle()),
        const SizedBox(height: 28),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE7DB),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Iconsax.tick_circle_copy,
            color: AppColors.primary,
            size: 38,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.reportThanksTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.reportThanksMessage,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

class ChatConfirmationBottomSheet extends StatelessWidget {
  const ChatConfirmationBottomSheet({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.confirmColor,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final Color? confirmColor;

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    Color? confirmColor,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => ChatConfirmationBottomSheet(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        confirmColor: confirmColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ChatSheetScaffold(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(child: _ChatSheetHandle()),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w400,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.cancel),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: confirmColor ?? AppColors.primary,
                  ),
                  child: Text(confirmLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatSheetScaffold extends StatelessWidget {
  const _ChatSheetScaffold({required this.child, this.bottomInset = 0});

  final Widget child;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          MediaQuery.of(context).padding.bottom + AppSpacing.lg + bottomInset,
        ),
        child: SafeArea(top: false, child: SingleChildScrollView(child: child)),
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  const _ToggleCard({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.onChanged,
  });

  final bool value;
  final String title;
  final String subtitle;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: value ? AppColors.primary : const Color(0xFFE9ECEF),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: value,
              onChanged: (next) => onChanged(next ?? false),
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReasonOptionRow extends StatelessWidget {
  const _ReasonOptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : const Color(0xFFC8CDD2),
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? Center(
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(color: Color(0xFFE9ECEF), height: 1),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatSheetHandle extends StatelessWidget {
  const _ChatSheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
