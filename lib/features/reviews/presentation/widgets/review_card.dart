import 'dart:async';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../chat/domain/entities/chat_media_item.dart';
import '../../../chat/presentation/screens/chat_media_preview_screen.dart';
import '../../domain/entities/review_models.dart';

class ReviewCard extends StatefulWidget {
  const ReviewCard({
    super.key,
    required this.review,
    this.onEdit,
    this.onDelete,
    this.onReport,
    this.onSetFeedback,
    this.compact = false,
  });

  final Review review;
  final Future<void> Function(Review review)? onEdit;
  final Future<void> Function(Review review)? onDelete;
  final Future<void> Function(Review review)? onReport;
  final Future<ReviewFeedback?> Function(
    Review review,
    ReviewFeedbackVote vote,
  )?
  onSetFeedback;
  final bool compact;

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  late ReviewFeedback _feedback = widget.review.feedback;
  bool _expanded = false;
  bool _feedbackBusy = false;

  @override
  void didUpdateWidget(covariant ReviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.review.id != widget.review.id ||
        oldWidget.review.feedback != widget.review.feedback) {
      _feedback = widget.review.feedback;
      _expanded = false;
      _feedbackBusy = false;
    }
  }

  Future<void> _openMediaGallery(int initialIndex) async {
    final items = widget.review.media
        .map(
          (media) => ChatMediaItem(
            path: media.sourceUrl,
            isVideo: media.isVideo,
            thumbnailPath: media.previewUrl,
          ),
        )
        .toList(growable: false);
    if (items.isEmpty || !mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatMediaPreviewScreen(
          mediaItems: items,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  Future<void> _toggleFeedback(ReviewFeedbackVote targetVote) async {
    if (_feedbackBusy || widget.onSetFeedback == null) {
      return;
    }
    final nextVote = _feedback.viewerVote == targetVote
        ? ReviewFeedbackVote.none
        : targetVote;
    final previous = _feedback;
    setState(() {
      _feedbackBusy = true;
      _feedback = _applyOptimisticVote(previous, nextVote);
    });
    try {
      final updated = await widget.onSetFeedback!(widget.review, nextVote);
      if (!mounted) {
        return;
      }
      setState(() {
        _feedbackBusy = false;
        if (updated != null) {
          _feedback = updated;
        }
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _feedbackBusy = false;
        _feedback = previous;
      });
    }
  }

  ReviewFeedback _applyOptimisticVote(
    ReviewFeedback current,
    ReviewFeedbackVote nextVote,
  ) {
    var helpful = current.helpfulCount;
    var notHelpful = current.notHelpfulCount;

    switch (current.viewerVote) {
      case ReviewFeedbackVote.helpful:
        helpful = (helpful - 1).clamp(0, 1 << 30);
        break;
      case ReviewFeedbackVote.notHelpful:
        notHelpful = (notHelpful - 1).clamp(0, 1 << 30);
        break;
      case ReviewFeedbackVote.none:
        break;
    }

    switch (nextVote) {
      case ReviewFeedbackVote.helpful:
        helpful += 1;
        break;
      case ReviewFeedbackVote.notHelpful:
        notHelpful += 1;
        break;
      case ReviewFeedbackVote.none:
        break;
    }

    return current.copyWith(
      helpfulCount: helpful,
      notHelpfulCount: notHelpful,
      viewerVote: nextVote,
    );
  }

  @override
  Widget build(BuildContext context) {
    final review = widget.review;
    final canManage =
        review.permissions.canEdit || review.permissions.canDelete;
    final canReport = review.permissions.canReport;
    final text = review.reviewText.trim();
    final shouldTruncate = text.length > (widget.compact ? 90 : 140);
    final displayedText = _expanded || !shouldTruncate
        ? text
        : '${text.substring(0, widget.compact ? 90 : 140).trimRight()}...';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(widget.compact ? 20 : 22),
        border: Border.all(color: const Color(0xFFE9ECEF)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.06),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(widget.compact ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ReviewerAvatar(review: review, radius: widget.compact ? 20 : 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            review.reviewerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: widget.compact ? 17 : 18,
                              fontFamily: Theme.of(
                                context,
                              ).textTheme.titleLarge?.fontFamily,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (review.isEdited) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF2EA),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Edited',
                              style: TextStyle(
                                color: Color(0xFFF16D34),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('dd MMM yyyy').format(review.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _RatingStars(
                    score: review.score,
                    size: widget.compact ? 16 : 18,
                  ),
                  if (!widget.compact && (canManage || canReport))
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Iconsax.more_copy,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            unawaited(widget.onEdit?.call(review));
                            break;
                          case 'delete':
                            unawaited(widget.onDelete?.call(review));
                            break;
                          case 'report':
                            unawaited(widget.onReport?.call(review));
                            break;
                        }
                      },
                      itemBuilder: (context) {
                        final items = <PopupMenuEntry<String>>[];
                        if (review.permissions.canEdit) {
                          items.add(
                            const PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit review'),
                            ),
                          );
                        }
                        if (review.permissions.canDelete) {
                          items.add(
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete review'),
                            ),
                          );
                        }
                        if (review.permissions.canReport) {
                          items.add(
                            const PopupMenuItem(
                              value: 'report',
                              child: Text('Report review'),
                            ),
                          );
                        }
                        return items;
                      },
                    ),
                ],
              ),
            ],
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              displayedText,
              style: TextStyle(
                fontSize: 14,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                color: const Color(0xFF343A40),
                height: 1.55,
              ),
            ),
            if (shouldTruncate)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(_expanded ? 'Show less' : 'Read more'),
              ),
          ],
          if (review.media.isNotEmpty) ...[
            const SizedBox(height: 14),
            _ReviewMediaGrid(
              media: review.media,
              compact: widget.compact,
              onOpen: _openMediaGallery,
            ),
          ],
          if (!widget.compact &&
              (review.permissions.canVote ||
                  _feedback.helpfulCount > 0 ||
                  _feedback.notHelpfulCount > 0)) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                _FeedbackActionChip(
                  label: 'Helpful',
                  count: _feedback.helpfulCount,
                  isSelected:
                      _feedback.viewerVote == ReviewFeedbackVote.helpful,
                  onTap: review.permissions.canVote
                      ? () => _toggleFeedback(ReviewFeedbackVote.helpful)
                      : null,
                ),
                const SizedBox(width: 10),
                _FeedbackActionChip(
                  label: 'Not helpful',
                  count: _feedback.notHelpfulCount,
                  isSelected:
                      _feedback.viewerVote == ReviewFeedbackVote.notHelpful,
                  onTap: review.permissions.canVote
                      ? () => _toggleFeedback(ReviewFeedbackVote.notHelpful)
                      : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewMediaGrid extends StatelessWidget {
  const _ReviewMediaGrid({
    required this.media,
    required this.compact,
    required this.onOpen,
  });

  final List<ReviewMediaAttachment> media;
  final bool compact;
  final void Function(int index) onOpen;

  @override
  Widget build(BuildContext context) {
    final itemWidth = compact ? 108.0 : 132.0;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var index = 0; index < media.length && index < 4; index++)
          _ReviewMediaTile(
            media: media[index],
            width: itemWidth,
            onTap: () => onOpen(index),
            overflowCount: index == 3 && media.length > 4
                ? media.length - 4
                : 0,
          ),
      ],
    );
  }
}

class _ReviewMediaTile extends StatelessWidget {
  const _ReviewMediaTile({
    required this.media,
    required this.width,
    required this.onTap,
    this.overflowCount = 0,
  });

  final ReviewMediaAttachment media;
  final double width;
  final VoidCallback onTap;
  final int overflowCount;

  @override
  Widget build(BuildContext context) {
    final previewUrl = SafeUrl.sanitizeNetworkUrl(media.previewUrl);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: width,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xFFF3F4F6),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (previewUrl != null)
              VihiImage(url: previewUrl, fit: BoxFit.cover)
            else
              const ColoredBox(color: Color(0xFFE9ECEF)),
            if (overflowCount > 0)
              Container(
                color: Colors.black.withValues(alpha: 0.4),
                alignment: Alignment.center,
                child: Text(
                  '+$overflowCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (media.isVideo)
              Center(
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Iconsax.play_copy,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackActionChip extends StatelessWidget {
  const _FeedbackActionChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF2EA) : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF6B08A)
                : const Color(0xFFE9ECEF),
          ),
        ),
        child: Text(
          '$label${count > 0 ? ' ($count)' : ''}',
          style: TextStyle(
            color: isSelected
                ? const Color(0xFFF16D34)
                : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ReviewerAvatar extends StatelessWidget {
  const _ReviewerAvatar({required this.review, required this.radius});

  final Review review;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final safeAvatar = SafeUrl.sanitizeNetworkUrl(review.reviewerAvatarUrl);
    final trimmedName = review.reviewerName.trim();
    final fallbackInitial = trimmedName.isEmpty
        ? '?'
        : trimmedName.substring(0, 1).toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFDDEAFE),
      backgroundImage: safeAvatar != null
          ? VihiImage.provider(safeAvatar)
          : null,
      child: safeAvatar == null
          ? Text(
              fallbackInitial,
              style: TextStyle(
                fontSize: radius * 0.72,
                fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            )
          : null,
    );
  }
}

class _RatingStars extends StatelessWidget {
  const _RatingStars({required this.score, required this.size});

  final int score;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final isSelected = index < score;
        return Padding(
          padding: EdgeInsets.only(right: index == 4 ? 0 : 1),
          child: Icon(
            isSelected ? Iconsax.star : Iconsax.star_copy,
            size: size,
            color: isSelected
                ? const Color(0xFFFFC107)
                : const Color(0xFFD9DEE7),
          ),
        );
      }),
    );
  }
}
