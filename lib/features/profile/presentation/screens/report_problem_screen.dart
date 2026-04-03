import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../interaction/presentation/screens/report_submitted_screen.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../data/repositories/profile_repository.dart';
import '../providers/app_version_provider.dart';

/// Design colors for Report Problem screen
class _ReportProblemColors {
  static const Color sectionLabel = Color(0xFF6F7680);
  static const Color border = Color(0xFFADB5BD);
  static const Color borderMuted = Color(0xFFE9ECEF);
  static const Color placeholder = Color(0xFF6C757D);
  static const Color supportingText = Color(0xFF494D4F);
  static const Color uploadCardBg = Color(0xFFFFFFFF);
  static const Color uploadIconBg = Color(0xFFFFE7DB);
  static const Color accent = Color(0xFFF16D34);
  static const Color error = Color(0xFFD64545);
}

class ReportProblemScreen extends ConsumerStatefulWidget {
  const ReportProblemScreen({super.key});

  @override
  ConsumerState<ReportProblemScreen> createState() =>
      _ReportProblemScreenState();
}

class _ReportProblemScreenState extends ConsumerState<ReportProblemScreen> {
  static const int _maxAttachments = 3;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final List<XFile> _attachments = <XFile>[];

  bool _submitting = false;
  String? _titleError;
  String? _descriptionError;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachments() async {
    if (_submitting) return;

    final remaining = _maxAttachments - _attachments.length;
    if (remaining <= 0) {
      AppSnackbar.show(
        context,
        message: context.l10n.reportProblemUploadButtonSubtitle,
      );
      return;
    }

    final result = await MediaPickerBottomSheet.show(
      context,
      config: MediaPickerConfig.attachments(maxSelection: remaining),
    );
    if (!mounted || result == null || result.files.isEmpty) {
      return;
    }

    final existingPaths = _attachments.map((file) => file.path).toSet();
    final newFiles = result.files
        .where((file) => existingPaths.add(file.path))
        .toList();
    if (newFiles.isEmpty) {
      return;
    }

    setState(() {
      _attachments.addAll(newFiles);
      _errorMessage = null;
    });
  }

  void _removeAttachment(XFile file) {
    if (_submitting) return;
    setState(() {
      _attachments.removeWhere((attachment) => attachment.path == file.path);
    });
  }

  bool _validateForm() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    setState(() {
      _titleError = title.isEmpty
          ? 'Issue title is required'
          : (title.length > 200
                ? 'Issue title must be 200 characters or fewer'
                : null);
      _descriptionError = description.isEmpty
          ? 'Description is required'
          : null;
      _errorMessage = null;
    });

    return _titleError == null && _descriptionError == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    final repository = ref.read(profileRepositoryProvider);
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    var appVersion = '';
    try {
      appVersion = await ref.read(appVersionProvider.future);
    } catch (_) {
      appVersion = '';
    }

    final result = await repository.submitSupportTicket(
      title: _titleController.text,
      description: _descriptionController.text,
      attachmentPaths: _attachments.map((file) => file.path).toList(),
      appVersion: appVersion,
      platform: Platform.operatingSystem,
      locale: localeTag,
      entryPoint: 'contact_support_report_problem',
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _submitting = false;
      _errorMessage = result.isSuccess
          ? null
          : (result.error ?? 'Failed to submit report');
    });

    final isAlreadyReported =
        result.error?.contains('already reported') ?? false;
    if (!result.isSuccess && !isAlreadyReported) {
      AppSnackbar.show(
        context,
        message: _errorMessage ?? 'Failed to submit report',
      );
      return;
    }

    if (context.mounted) {
      ReportSubmittedBottomSheet.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasAttachments = _attachments.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: Color(0xFF494D4F)),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.settings);
            }
          },
        ),
        centerTitle: true,
        title: Text(
          context.l10n.reportProblem,
          style: TextStyle(
            color: Color(0xFF494D4F),
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                  vertical: AppSpacing.pagePaddingVertical,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Text(
                      context.l10n.reportProblemIssueTitleLabel,
                      style: TextStyle(
                        color: Color(0xFF212529),
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _buildTextCard(
                    controller: _titleController,
                    hintText: context.l10n.reportProblemIssueTitleHint,
                    errorText: _titleError,
                    enabled: !_submitting,
                    maxLines: 1,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    context.l10n.reportProblemDescriptionLabel,
                    style: TextStyle(
                      color: _ReportProblemColors.sectionLabel,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildDescriptionCard(context),
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.reportProblemUploadProofLabel,
                    style: TextStyle(
                      color: _ReportProblemColors.sectionLabel,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _submitting ? null : _pickAttachments,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 32,
                        ),
                        decoration: BoxDecoration(
                          color: _ReportProblemColors.uploadCardBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: _ReportProblemColors.uploadIconBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Iconsax.add_copy,
                                color: _ReportProblemColors.accent,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              hasAttachments
                                  ? 'Add more images or videos'
                                  : context.l10n.reportProblemUploadButtonTitle,
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.reportProblemUploadButtonSubtitle,
                              style: TextStyle(
                                color: _ReportProblemColors.sectionLabel,
                                fontSize: 14,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (hasAttachments) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${_attachments.length}/$_maxAttachments selected',
                                style: TextStyle(
                                  color: _ReportProblemColors.accent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (hasAttachments) ...[
                    const SizedBox(height: 16),
                    ..._attachments.map(_buildAttachmentTile),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePaddingHorizontal,
                16,
                AppSpacing.pagePaddingHorizontal,
                16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_errorMessage != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: _ReportProblemColors.error,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _ReportProblemColors.accent,
                        disabledBackgroundColor: _ReportProblemColors.accent
                            .withValues(alpha: 0.55),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              context.l10n.reportProblemSubmitButton,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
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

  Widget _buildTextCard({
    required TextEditingController controller,
    required String hintText,
    required String? errorText,
    required bool enabled,
    required int maxLines,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: errorText == null
                  ? _ReportProblemColors.borderMuted
                  : _ReportProblemColors.error,
              width: 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          child: TextField(
            controller: controller,
            enabled: enabled,
            maxLines: maxLines,
            onChanged: (_) {
              if (errorText == null) return;
              setState(() {
                _titleError = null;
              });
            },
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color: Color(0xFF6C757D),
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 16,
                height: 1.5,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            style: TextStyle(
              color: Color(0xFF212529),
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 8),
            child: Text(
              errorText,
              style: TextStyle(
                color: _ReportProblemColors.error,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDescriptionCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _descriptionError == null
                  ? _ReportProblemColors.border
                  : _ReportProblemColors.error,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _descriptionController,
                  enabled: !_submitting,
                  maxLines: 5,
                  minLines: 4,
                  onChanged: (_) {
                    if (_descriptionError == null) return;
                    setState(() {
                      _descriptionError = null;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: context.l10n.reportProblemDescriptionHint,
                    hintStyle: TextStyle(
                      color: _ReportProblemColors.placeholder,
                      fontSize: 16,
                      height: 1.5,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  context.l10n.reportProblemSupportingText,
                  style: TextStyle(
                    color: _ReportProblemColors.supportingText,
                    fontSize: 12,
                    height: 1.33,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_descriptionError != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 8),
            child: Text(
              _descriptionError!,
              style: TextStyle(
                color: _ReportProblemColors.error,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAttachmentTile(XFile file) {
    final isVideo = _isVideoFile(file);
    final fileName = file.path.split('/').last;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _ReportProblemColors.borderMuted),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _ReportProblemColors.uploadIconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isVideo ? Iconsax.video_copy : Iconsax.gallery_copy,
                color: _ReportProblemColors.accent,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF212529),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isVideo ? 'Video attachment' : 'Image attachment',
                    style: TextStyle(
                      color: _ReportProblemColors.sectionLabel,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _submitting ? null : () => _removeAttachment(file),
              icon: const Icon(Iconsax.trash_copy, size: 18),
              color: _ReportProblemColors.sectionLabel,
              tooltip: 'Remove attachment',
            ),
          ],
        ),
      ),
    );
  }

  bool _isVideoFile(XFile file) {
    final ext = file.path.split('.').last.toLowerCase();
    switch (ext) {
      case 'mp4':
      case 'mov':
      case 'qt':
      case 'webm':
      case 'avi':
        return true;
      default:
        return false;
    }
  }
}
