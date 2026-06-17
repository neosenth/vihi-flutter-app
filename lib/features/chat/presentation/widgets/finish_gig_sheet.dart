import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../reviews/data/repositories/reviews_repository.dart';
import '../../../reviews/data/services/review_attachment_processing.dart';
import '../../../reviews/domain/entities/review_models.dart';

const _maxProofPhotos = 3;
const _completionCodeLength = 4;

/// Result of the finish sheet: the completion code the pro entered (read out by
/// the client) plus any uploaded work-proof photo URLs.
class FinishGigResult {
  const FinishGigResult({required this.completionCode, required this.proofUrls});

  final String completionCode;
  final List<String> proofUrls;
}

/// Bottom sheet shown when the pro taps "I'm finished": the pro must enter the
/// client's completion code (proof they're on-site with the client) and may
/// attach up to [_maxProofPhotos] photos of the finished work (dispute evidence,
/// uploaded via the review-media presign flow).
///
/// Returns `null` when dismissed, otherwise the entered code + proof URLs.
Future<FinishGigResult?> showFinishGigSheet(
  BuildContext context, {
  required String peerFirstName,
}) {
  return showModalBottomSheet<FinishGigResult>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: _FinishGigSheet(peerFirstName: peerFirstName),
    ),
  );
}

class _FinishGigSheet extends ConsumerStatefulWidget {
  const _FinishGigSheet({required this.peerFirstName});

  final String peerFirstName;

  @override
  ConsumerState<_FinishGigSheet> createState() => _FinishGigSheetState();
}

class _FinishGigSheetState extends ConsumerState<_FinishGigSheet> {
  final List<ReviewDraftAttachment> _attachments = [];
  final TextEditingController _codeController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  bool get _codeComplete =>
      _codeController.text.trim().length == _completionCodeLength;

  Future<void> _pickPhotos() async {
    if (_isSubmitting || _attachments.length >= _maxProofPhotos) return;
    final result = await MediaPickerBottomSheet.show(
      context,
      config: MediaPickerConfig.attachments(
        maxSelection: _maxProofPhotos - _attachments.length,
      ),
    );
    if (result == null || result.files.isEmpty || !mounted) return;

    final built = <ReviewDraftAttachment>[];
    for (final file in result.files) {
      final attachment = await ReviewAttachmentProcessingService
          .buildDraftAttachment(file);
      // Proof evidence is photos-only; videos are skipped silently.
      if (attachment != null && !attachment.isVideo) {
        built.add(attachment);
      }
    }
    if (!mounted || built.isEmpty) return;
    setState(() {
      _attachments.addAll(built.take(_maxProofPhotos - _attachments.length));
    });
  }

  void _removeAttachment(ReviewDraftAttachment attachment) {
    if (_isSubmitting) return;
    setState(() => _attachments.remove(attachment));
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_codeComplete) return;
    setState(() => _isSubmitting = true);
    final repo = ref.read(reviewsRepositoryProvider);
    final urls = <String>[];
    for (var i = 0; i < _attachments.length; i++) {
      final uploaded = await repo.uploadAttachment(_attachments[i], index: i);
      if (!mounted) return;
      final sourceUrl = uploaded.isSuccess
          ? uploaded.data?.remoteMedia.sourceUrl.trim() ?? ''
          : '';
      if (sourceUrl.isEmpty) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.workflowProofUploadFailed)),
        );
        return;
      }
      urls.add(sourceUrl);
    }
    if (!mounted) return;
    Navigator.of(context).pop(
      FinishGigResult(
        completionCode: _codeController.text.trim(),
        proofUrls: urls,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.workflowActionImFinished,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.workflowFinishCodeHint(widget.peerFirstName),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _codeController,
              autofocus: true,
              enabled: !_isSubmitting,
              keyboardType: TextInputType.number,
              maxLength: _completionCodeLength,
              textAlign: TextAlign.center,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: 8,
              ),
              decoration: const InputDecoration(counterText: ''),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.workflowProofHint(widget.peerFirstName),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final attachment in _attachments) ...[
                  _ProofThumb(
                    attachment: attachment,
                    onRemove: _isSubmitting
                        ? null
                        : () => _removeAttachment(attachment),
                  ),
                  const SizedBox(width: 8),
                ],
                if (_attachments.length < _maxProofPhotos)
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _pickPhotos,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: Text(l10n.workflowProofAddPhotos),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.notNow),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: (_isSubmitting || !_codeComplete)
                        ? null
                        : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.workflowActionImFinished),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProofThumb extends StatelessWidget {
  const _ProofThumb({required this.attachment, this.onRemove});

  final ReviewDraftAttachment attachment;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final File? file = attachment.thumbnailFile ?? attachment.sourceFile;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 56,
            height: 56,
            child: file != null
                ? Image.file(file, fit: BoxFit.cover)
                : const ColoredBox(color: Color(0xFFF3F4F6)),
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: -6,
            right: -6,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(2),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}
