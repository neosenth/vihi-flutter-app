import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../chat/domain/entities/chat_media_item.dart';
import '../../../chat/presentation/screens/chat_media_preview_screen.dart';
import '../../data/repositories/reviews_repository.dart';
import '../../data/services/review_attachment_processing.dart';
import '../../domain/entities/review_models.dart';
import 'review_rating_stars.dart';

class ReviewComposerDialog extends ConsumerStatefulWidget {
  const ReviewComposerDialog({
    super.key,
    required this.proName,
    required this.bookingId,
    required this.ratedUserId,
    this.existingReview,
    this.onCompleted,
  });

  final String proName;
  final String bookingId;
  final String ratedUserId;
  final Review? existingReview;
  final ValueChanged<Review>? onCompleted;

  @override
  ConsumerState<ReviewComposerDialog> createState() =>
      _ReviewComposerDialogState();
}

class _ReviewComposerDialogState extends ConsumerState<ReviewComposerDialog> {
  static const int _maxAttachments = 8;

  late int _rating = widget.existingReview?.score ?? 0;
  late final TextEditingController _reviewController = TextEditingController(
    text: widget.existingReview?.reviewText ?? '',
  );
  late List<ReviewDraftAttachment> _attachments =
      widget.existingReview?.media
          .map(ReviewDraftAttachment.fromExisting)
          .toList(growable: true) ??
      <ReviewDraftAttachment>[];

  bool _attachmentsChanged = false;
  bool _submitting = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachments() async {
    if (_attachments.length >= _maxAttachments) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.reviewAttachmentLimitReached)),
      );
      return;
    }
    final result = await MediaPickerBottomSheet.show(
      context,
      config: MediaPickerConfig.attachments(
        maxSelection: _maxAttachments - _attachments.length,
      ),
    );
    if (result == null || result.files.isEmpty || !mounted) {
      return;
    }

    final built = <ReviewDraftAttachment>[];
    for (final file in result.files) {
      final attachment =
          await ReviewAttachmentProcessingService.buildDraftAttachment(file);
      if (attachment != null) {
        built.add(attachment);
      }
    }
    final skippedCount = result.files.length - built.length;
    if (skippedCount > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            skippedCount == 1
                ? context.l10n.reviewUnsupportedAttachmentSingle
                : context.l10n.reviewUnsupportedAttachmentMultiple(
                    skippedCount,
                  ),
          ),
        ),
      );
    }
    if (built.isEmpty || !mounted) {
      return;
    }
    setState(() {
      _attachmentsChanged = true;
      _attachments = [..._attachments, ...built];
    });
  }

  Future<void> _submit() async {
    if (_rating < 1 || _submitting) {
      return;
    }

    setState(() => _submitting = true);
    final repo = ref.read(reviewsRepositoryProvider);
    try {
      final result = widget.existingReview == null
          ? await repo.submitReview(
              bookingId: widget.bookingId,
              score: _rating,
              reviewText: _reviewController.text.trim(),
              attachments: _attachments,
            )
          : await repo.updateReview(
              ratingId: widget.existingReview!.id,
              score: _rating,
              reviewText: _reviewController.text.trim(),
              attachments: _attachmentsChanged ? _attachments : null,
            );

      if (!mounted) {
        return;
      }
      if (!result.isSuccess || result.data == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? context.l10n.reviewSubmitFailed),
          ),
        );
        return;
      }
      widget.onCompleted?.call(result.data!);
      Navigator.of(context).pop(result.data);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _openAttachmentPreview(int initialIndex) async {
    final mediaItems = _attachments
        .map((attachment) {
          final sourcePath = attachment.sourceFile?.path.trim() ?? '';
          final remoteSourceUrl = (attachment.remoteSourceUrl ?? '').trim();
          final resolvedPath = sourcePath.isNotEmpty
              ? sourcePath
              : remoteSourceUrl;
          if (resolvedPath.isEmpty) {
            return null;
          }
          return ChatMediaItem(
            path: resolvedPath,
            isVideo: attachment.isVideo,
            thumbnailPath: attachment.previewPathOrUrl,
          );
        })
        .whereType<ChatMediaItem>()
        .toList(growable: false);
    if (mediaItems.isEmpty || !mounted) {
      return;
    }
    final clampedIndex = initialIndex.clamp(0, mediaItems.length - 1);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatMediaPreviewScreen(
          mediaItems: mediaItems,
          initialIndex: clampedIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: colors.surface,
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existingReview == null
                    ? context.l10n.reviewRateExperienceTitle
                    : context.l10n.reviewEditTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: colors.primary.withValues(alpha: 0.1),
                    child: Text(
                      widget.proName.isNotEmpty
                          ? widget.proName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      widget.proName.isNotEmpty
                          ? widget.proName
                          : context.l10n.reviewProfessionalFallback,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.reviewExperiencePrompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: ReviewRatingStars(
                  score: _rating,
                  size: 40,
                  spacing: 0,
                  inactiveColor: colors.line,
                  tapPadding: const EdgeInsets.symmetric(horizontal: 4),
                  onChanged: (rating) => setState(() => _rating = rating),
                  semanticLabel: context.l10n.reviewSelectRatingSemantic,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _reviewController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: context.l10n.reviewWriteHint,
                  hintStyle: TextStyle(
                    color: colors.muted,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: colors.surface2,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_attachments.isNotEmpty) ...[
                SizedBox(
                  height: 108,
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    buildDefaultDragHandles: false,
                    itemCount: _attachments.length,
                    onReorderItem: (oldIndex, newIndex) {
                      setState(() {
                        _attachmentsChanged = true;
                        final item = _attachments.removeAt(oldIndex);
                        _attachments.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final attachment = _attachments[index];
                      return _AttachmentTile(
                        key: ValueKey(attachment.id),
                        attachment: attachment,
                        onTap: () => _openAttachmentPreview(index),
                        onDelete: _submitting
                            ? null
                            : () {
                                setState(() {
                                  _attachmentsChanged = true;
                                  _attachments.removeAt(index);
                                });
                              },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _submitting ? null : _pickAttachments,
                  icon: Icon(
                    Iconsax.gallery_add_copy,
                    size: 20,
                    color: colors.primary,
                  ),
                  label: Text(
                    context.l10n.reviewAddPhotosVideos,
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    elevation: 0,
                    foregroundColor: colors.textOnPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _submitting
                      ? SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.iconOnPrimary,
                          ),
                        )
                      : Text(
                          widget.existingReview == null
                              ? context.l10n.reviewSubmitAction
                              : context.l10n.reviewUpdateAction,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({
    super.key,
    required this.attachment,
    required this.onTap,
    required this.onDelete,
  });

  final ReviewDraftAttachment attachment;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final preview = attachment.previewPathOrUrl;
    final isRemote = (preview ?? '').startsWith('http');
    final safePreview = isRemote && preview != null
        ? SafeUrl.sanitizeNetworkUrl(preview)
        : null;
    return Container(
      width: 92,
      margin: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: preview == null
                    ? ColoredBox(color: colors.surface2)
                    : isRemote
                    ? (safePreview != null
                          ? VihiImage(url: safePreview, fit: BoxFit.cover)
                          : ColoredBox(color: colors.surface2))
                    : Image.file(File(preview), fit: BoxFit.cover),
              ),
            ),
          ),
          if (attachment.isVideo)
            const Positioned.fill(
              child: Center(
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white70,
                  // Dark glyph on the fixed-white play badge over the video
                  // thumbnail (fixed in both themes).
                  child: Icon(Iconsax.play_copy, color: Color(0xFF1A130A)),
                ),
              ),
            ),
          Positioned(
            right: 6,
            top: 6,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
          const Positioned(
            left: 6,
            bottom: 6,
            child: Icon(Iconsax.menu_1_copy, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
