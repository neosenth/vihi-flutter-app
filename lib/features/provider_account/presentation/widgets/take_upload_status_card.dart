import 'dart:async';
import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../create_post/presentation/providers/create_post_draft_provider.dart';
import '../../../create_post/presentation/providers/video_post_provider.dart';
import '../../../profile/presentation/providers/user_videos_list_provider.dart';

/// Studio's live pulse for a background Take upload. The upload itself runs in
/// the app-lifetime [videoPostProvider]; this card makes it visible from the
/// Pro Studio (uploading → processing → live / failed), which the pro lands on
/// after submitting. The client-mode equivalent is the feed's upload header —
/// exactly one of the two is mounted at a time (mode-exclusive shells), so this
/// card also owns success/error state cleanup while in pro mode.
class TakeUploadStatusCard extends ConsumerStatefulWidget {
  const TakeUploadStatusCard({super.key});

  @override
  ConsumerState<TakeUploadStatusCard> createState() =>
      _TakeUploadStatusCardState();
}

class _TakeUploadStatusCardState extends ConsumerState<TakeUploadStatusCard> {
  static const Duration _successDwell = Duration(seconds: 6);

  Timer? _successTimer;

  @override
  void dispose() {
    _successTimer?.cancel();
    super.dispose();
  }

  /// After the "live" dwell: refresh the Takes list once more (the creator-feed
  /// projection can lag the publish by a moment) and clear the finished upload
  /// so the card and the create-post lock release.
  void _scheduleSuccessCleanup() {
    _successTimer ??= Timer(_successDwell, () {
      _successTimer = null;
      if (!mounted) return;
      final myId = (ref.read(authStateProvider).value?.user?.id ?? '').trim();
      if (myId.isNotEmpty) {
        ref.invalidate(userVideosListProvider(myId));
      }
      if (ref.read(videoPostProvider).isSuccess) {
        ref.read(videoPostProvider.notifier).reset();
      }
    });
  }

  void _retryPublish() {
    unawaited(ref.read(videoPostProvider.notifier).retryPendingPublish());
  }

  void _dismiss() {
    _successTimer?.cancel();
    _successTimer = null;
    ref.read(videoPostProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(videoPostProvider);

    if (state.isSuccess) {
      _scheduleSuccessCleanup();
    }

    final Widget child;
    if (state.isUploading) {
      child = _StatusShell(
        key: const ValueKey('uploading'),
        thumbnail: _thumbnail(state),
        title: context.l10n.proStudioUploadingTitle,
        note: state.uploadStage,
        progress: state.uploadProgress ?? 0,
      );
    } else if (state.isProcessing) {
      child = _StatusShell(
        key: const ValueKey('processing'),
        thumbnail: _thumbnail(state),
        title: context.l10n.proStudioProcessingTitle,
        note: context.l10n.proStudioProcessingNote,
        progress: null, // indeterminate
      );
    } else if (state.publishFailed && state.pendingPublishRetry != null) {
      child = _StatusShell(
        key: const ValueKey('publish-failed'),
        thumbnail: _thumbnail(state),
        title: context.l10n.proStudioPublishFailedTitle,
        note: state.publishFailureMessage,
        isError: true,
        primaryAction: (
          label: context.l10n.retry,
          onTap: _retryPublish,
        ),
        secondaryAction: (
          label: context.l10n.proStudioDismiss,
          onTap: _dismiss,
        ),
      );
    } else if (state.error != null) {
      child = _StatusShell(
        key: const ValueKey('failed'),
        thumbnail: _thumbnail(state),
        title: context.l10n.proStudioUploadFailedTitle,
        note: state.error,
        isError: true,
        secondaryAction: (
          label: context.l10n.proStudioDismiss,
          onTap: _dismiss,
        ),
      );
    } else if (state.isSuccess) {
      child = _StatusShell(
        key: const ValueKey('live'),
        thumbnail: _thumbnail(state),
        title: context.l10n.proStudioTakeLiveTitle,
        note: context.l10n.proStudioTakeLiveNote,
        isSuccess: true,
        secondaryAction: (
          label: context.l10n.proStudioDismiss,
          onTap: _dismiss,
        ),
      );
    } else {
      child = const SizedBox.shrink(key: ValueKey('idle'));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: child,
    );
  }

  _TakeThumb _thumbnail(VideoPostState state) {
    final draft = ref.watch(createPostDraftProvider);
    final filePath =
        draft.selectedThumbnailFile?.path ?? draft.previewThumbnailFile?.path;
    final url = state.thumbnailUrl;
    return _TakeThumb(
      filePath: filePath,
      url: url != null && url.isNotEmpty
          ? SafeUrl.sanitizeNetworkUrl(url)
          : null,
    );
  }
}

class _TakeThumb {
  const _TakeThumb({this.filePath, this.url});

  final String? filePath;
  final String? url;
}

typedef _CardAction = ({String label, VoidCallback onTap});

class _StatusShell extends StatelessWidget {
  const _StatusShell({
    super.key,
    required this.thumbnail,
    required this.title,
    this.note,
    this.progress = -1,
    this.isError = false,
    this.isSuccess = false,
    this.primaryAction,
    this.secondaryAction,
  });

  final _TakeThumb thumbnail;
  final String title;
  final String? note;

  /// 0..1 = determinate bar, null = indeterminate bar, negative = no bar.
  final double? progress;
  final bool isError;
  final bool isSuccess;
  final _CardAction? primaryAction;
  final _CardAction? secondaryAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final accent = isError ? colors.error : colors.gold;
    final showBar = progress == null || progress! >= 0;

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: isError
              ? colors.error.withValues(alpha: 0.55)
              : colors.line,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(thumbnail: thumbnail, accent: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isSuccess) ...[
                          Icon(
                            Iconsax.tick_circle,
                            size: 17,
                            color: colors.gold,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: scheme.headingFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontWeight: FontWeight.w600,
                              fontSize: 15.5,
                              color: isError ? colors.error : colors.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (note != null && note!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        note!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 12.5,
                          height: 1.35,
                          color: colors.muted,
                        ),
                      ),
                    ],
                    if (showBar) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress != null && progress! >= 0
                              ? progress!.clamp(0.0, 1.0)
                              : null,
                          minHeight: 4,
                          backgroundColor: colors.line,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (primaryAction != null || secondaryAction != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (secondaryAction != null)
                  TextButton(
                    onPressed: secondaryAction!.onTap,
                    child: Text(
                      secondaryAction!.label,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: colors.muted,
                      ),
                    ),
                  ),
                if (primaryAction != null)
                  TextButton(
                    onPressed: primaryAction!.onTap,
                    child: Text(
                      primaryAction!.label,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: colors.gold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.thumbnail, required this.accent});

  final _TakeThumb thumbnail;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget? image;
    final filePath = thumbnail.filePath;
    final url = thumbnail.url;
    if (filePath != null && io.File(filePath).existsSync()) {
      image = Image.file(
        io.File(filePath),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    } else if (url != null && url.isNotEmpty) {
      image = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 42,
        height: 58,
        color: colors.surface2,
        child: image ??
            Icon(Iconsax.video_copy, size: 18, color: accent),
      ),
    );
  }
}
