import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../feed/domain/feed_content.dart';
import '../providers/video_captions_provider.dart';

void showClosedCaptionBottomSheet(
  BuildContext context,
  List<VideoCaptionTrack> tracks, {
  String videoId = '',
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useRootNavigator: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.75,
      alignment: Alignment.bottomCenter,
      child: _ClosedCaptionSheetContent(tracks: tracks, videoId: videoId),
    ),
  );
}

class _ClosedCaptionSheetContent extends ConsumerStatefulWidget {
  const _ClosedCaptionSheetContent({
    required this.tracks,
    required this.videoId,
  });

  final List<VideoCaptionTrack> tracks;
  final String videoId;

  @override
  ConsumerState<_ClosedCaptionSheetContent> createState() =>
      _ClosedCaptionSheetContentState();
}

class _ClosedCaptionSheetContentState
    extends ConsumerState<_ClosedCaptionSheetContent> {
  bool _isDraggingCaptionSize = false;
  double _previewCaptionFontSize = defaultCaptionFontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final captionsState = ref.watch(videoCaptionsProvider);
    final captionsNotifier = ref.read(videoCaptionsProvider.notifier);
    final initialTracks = widget.tracks;
    final asyncTracks =
        initialTracks.isEmpty && widget.videoId.trim().isNotEmpty
        ? ref.watch(captionTrackReadinessProvider(widget.videoId.trim()))
        : null;
    final tracks = initialTracks.isNotEmpty
        ? initialTracks
        : asyncTracks?.maybeWhen(
                data: (tracks) => tracks,
                orElse: () => const <VideoCaptionTrack>[],
              ) ??
              const <VideoCaptionTrack>[];
    final appLocale = ref.watch(currentLocaleProvider).toLanguageTag();
    final selectedLocale = captionsState.effectiveSelectedLocale(
      appLocale,
      tracks,
    );
    if (initialTracks.isEmpty &&
        tracks.isNotEmpty &&
        widget.videoId.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(captionTrackOverridesProvider.notifier)
            .remember(widget.videoId, tracks);
        final preloadTrack = selectCaptionTrackForPreload(
          captionsState: ref.read(videoCaptionsProvider),
          appLocale: ref.read(currentLocaleProvider).toLanguageTag(),
          tracks: tracks,
        );
        if (preloadTrack != null) {
          ref
              .read(captionTrackPreloadServiceProvider)
              .preloadTrack(preloadTrack);
        }
      });
    }
    final captionFontSize = _isDraggingCaptionSize
        ? _previewCaptionFontSize
        : captionsState.fontSize;

    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            top: false,
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Column(
                children: [
                  // Handle
                  _buildDragHandle(),
                  const SizedBox(height: 12),

                  // Header with Toggle
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.turnOnCaptions,
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.fontFamily,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                height: 1.5,
                              ),
                            ),
                            Text(
                              l10n.showCaptionsWhileWatchingVideos,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontFamily: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.fontFamily,
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: captionsState.isEnabled,
                          onChanged: (val) {
                            captionsNotifier.toggleEnabled(val);
                          },
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  _CaptionSizeSlider(
                    value: captionFontSize,
                    onChangeStart: (value) {
                      setState(() {
                        _previewCaptionFontSize = value;
                        _isDraggingCaptionSize = true;
                      });
                    },
                    onChanged: (value) {
                      setState(() => _previewCaptionFontSize = value);
                      captionsNotifier.setFontSize(value, persist: false);
                    },
                    onChangeEnd: (value) {
                      captionsNotifier.setFontSize(value);
                      setState(() => _isDraggingCaptionSize = false);
                    },
                  ),
                  const SizedBox(height: 24),

                  Expanded(
                    child: _CaptionTrackOptions(
                      tracks: tracks,
                      bottomPadding: 24 + MediaQuery.of(context).padding.bottom,
                      isLoading:
                          initialTracks.isEmpty &&
                          asyncTracks?.isLoading == true,
                      canRetry: widget.videoId.trim().isNotEmpty,
                      selectedLocale: selectedLocale,
                      onRetry: () => ref.invalidate(
                        captionTrackReadinessProvider(widget.videoId.trim()),
                      ),
                      onTrackSelected: (track) {
                        captionsNotifier.setLocale(track.locale);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_isDraggingCaptionSize)
          Positioned(
            left: 24,
            right: 24,
            top: 108,
            child: IgnorePointer(
              child: _CaptionFontSizePreview(fontSize: captionFontSize),
            ),
          ),
      ],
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
            color: Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _CaptionSizeSlider extends StatelessWidget {
  const _CaptionSizeSlider({
    required this.value,
    required this.onChangeStart,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final double value;
  final ValueChanged<double> onChangeStart;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedOption = captionFontSizeOptionFor(value);
    final selectedLabel = _labelFor(l10n, selectedOption);
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.captionSize.toUpperCase(),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontFamily: textStyle?.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
              Text(
                selectedLabel,
                style: TextStyle(
                  color: AppColors.primary,
                  fontFamily: textStyle?.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primary.withValues(alpha: 0.22),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.12),
              trackHeight: 4,
            ),
            child: Slider(
              value: _optionIndexFor(value),
              min: 0,
              max: (captionFontSizeOptions.length - 1).toDouble(),
              divisions: captionFontSizeOptions.length - 1,
              onChangeStart: (value) => onChangeStart(_fontSizeForIndex(value)),
              onChanged: (value) => onChanged(_fontSizeForIndex(value)),
              onChangeEnd: (value) => onChangeEnd(_fontSizeForIndex(value)),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _labelFor(l10n, captionFontSizeOptions.first),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.48),
                  fontFamily: textStyle?.fontFamily,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              Text(
                _labelFor(l10n, captionFontSizeOptions.last),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.48),
                  fontFamily: textStyle?.fontFamily,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _optionIndexFor(double fontSize) {
    final option = captionFontSizeOptionFor(fontSize);
    final index = captionFontSizeOptions.indexOf(option);
    return index < 0 ? 0 : index.toDouble();
  }

  double _fontSizeForIndex(double index) {
    final safeIndex = index.round().clamp(0, captionFontSizeOptions.length - 1);
    return captionFontSizeOptions[safeIndex].fontSize;
  }

  String _labelFor(AppLocalizations l10n, CaptionFontSizeOption option) {
    final index = captionFontSizeOptions.indexOf(option);
    return switch (index) {
      0 => l10n.captionSizeSmall,
      1 => l10n.captionSizeDefault,
      2 => l10n.captionSizeMedium,
      3 => l10n.captionSizeLarge,
      4 => l10n.captionSizeExtraLarge,
      _ => l10n.captionSizeMedium,
    };
  }
}

class _CaptionFontSizePreview extends StatelessWidget {
  const _CaptionFontSizePreview({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedScale(
      duration: const Duration(milliseconds: 90),
      scale: 1,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Text(
            l10n.captionPreview,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              fontSize: fontSize,
              height: 1.35,
              fontWeight: FontWeight.w500,
              shadows: const [
                Shadow(
                  color: Colors.black54,
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CaptionTrackOptions extends StatelessWidget {
  const _CaptionTrackOptions({
    required this.tracks,
    required this.bottomPadding,
    required this.isLoading,
    required this.canRetry,
    required this.selectedLocale,
    required this.onRetry,
    required this.onTrackSelected,
  });

  final List<VideoCaptionTrack> tracks;
  final double bottomPadding;
  final bool isLoading;
  final bool canRetry;
  final String selectedLocale;
  final VoidCallback onRetry;
  final ValueChanged<VideoCaptionTrack> onTrackSelected;

  @override
  Widget build(BuildContext context) {
    if (tracks.isNotEmpty) {
      return ListView.builder(
        padding: EdgeInsets.only(bottom: bottomPadding),
        itemCount: tracks.length,
        itemBuilder: (context, index) {
          final track = tracks[index];
          return _LanguageItem(
            language: track.label,
            detail: track.detailLabel,
            isSelected: selectedLocale == track.locale,
            onTap: () => onTrackSelected(track),
          );
        },
      );
    }
    if (isLoading) {
      return _CaptionTrackSkeletonList(
        key: ValueKey('caption_track_skeleton_list'),
        bottomPadding: bottomPadding,
      );
    }
    return _CaptionTrackPendingState(canRetry: canRetry, onRetry: onRetry);
  }
}

class _CaptionTrackSkeletonList extends StatefulWidget {
  const _CaptionTrackSkeletonList({super.key, required this.bottomPadding});

  final double bottomPadding;

  @override
  State<_CaptionTrackSkeletonList> createState() =>
      _CaptionTrackSkeletonListState();
}

class _CaptionTrackSkeletonListState extends State<_CaptionTrackSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.38,
      end: 0.72,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, _) {
        return ListView.builder(
          padding: EdgeInsets.only(bottom: widget.bottomPadding),
          itemCount: 4,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(
                        alpha: 0.08 * _opacity.value,
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SkeletonBar(
                          widthFactor: index.isEven ? 0.58 : 0.44,
                          opacity: _opacity.value,
                        ),
                        const SizedBox(height: 8),
                        _SkeletonBar(
                          widthFactor: index.isEven ? 0.34 : 0.28,
                          height: 11,
                          opacity: _opacity.value * 0.82,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.widthFactor,
    required this.opacity,
    this.height = 16,
  });

  final double widthFactor;
  final double opacity;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13 * opacity),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _CaptionTrackPendingState extends StatelessWidget {
  const _CaptionTrackPendingState({
    required this.canRetry,
    required this.onRetry,
  });

  final bool canRetry;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      key: const ValueKey('caption_track_pending_state'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: const Text(
                'CC',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.captionsPreparingTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.captionsPreparingMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.56),
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
            ),
            if (canRetry) ...[
              const SizedBox(height: 16),
              TextButton(onPressed: onRetry, child: Text(l10n.retry)),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageItem extends StatelessWidget {
  final String language;
  final String detail;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageItem({
    required this.language,
    required this.detail,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                _buildRadio(isSelected),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        language,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.82),
                          fontFamily: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.fontFamily,
                          fontSize: 16,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          height: 1.35,
                        ),
                      ),
                      if (detail.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          detail,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.48),
                            fontFamily: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.fontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            color: Colors.white.withValues(alpha: 0.1),
            height: 1,
            indent: 24,
            endIndent: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildRadio(bool isSelected) {
    if (!isSelected) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1.2,
          ),
          color: Colors.white.withValues(alpha: 0.08),
        ),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 1.8),
        color: Colors.white,
      ),
      child: Center(
        child: Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
