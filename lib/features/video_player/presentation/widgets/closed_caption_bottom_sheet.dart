import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../feed/domain/feed_content.dart';
import '../providers/video_captions_provider.dart';

void showClosedCaptionBottomSheet(
  BuildContext context,
  List<VideoCaptionTrack> tracks,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useRootNavigator: true,
    builder: (context) => _ClosedCaptionSheetContent(tracks: tracks),
  );
}

class _ClosedCaptionSheetContent extends ConsumerStatefulWidget {
  const _ClosedCaptionSheetContent({required this.tracks});

  final List<VideoCaptionTrack> tracks;

  @override
  ConsumerState<_ClosedCaptionSheetContent> createState() =>
      _ClosedCaptionSheetContentState();
}

class _ClosedCaptionSheetContentState
    extends ConsumerState<_ClosedCaptionSheetContent> {
  @override
  Widget build(BuildContext context) {
    final captionsState = ref.watch(videoCaptionsProvider);
    final captionsNotifier = ref.read(videoCaptionsProvider.notifier);
    final tracks = widget.tracks;
    final appLocale = ref.watch(currentLocaleProvider).toLanguageTag();
    final selectedLocale = captionsState.effectiveSelectedLocale(
      appLocale,
      tracks,
    );

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            40 + MediaQuery.of(context).padding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                          'Turn on Captions',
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
                          'Show captions while watching videos',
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
              const SizedBox(height: 32),

              // Language List
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: tracks.map((track) {
                      final isSelected = selectedLocale == track.locale;
                      return _LanguageItem(
                        language: track.label,
                        isSelected: isSelected,
                        onTap: () {
                          captionsNotifier.setLocale(track.locale);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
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
            color: Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _LanguageItem extends StatelessWidget {
  final String language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageItem({
    required this.language,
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
                  child: Text(
                    language,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.7),
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      height: 1.5,
                    ),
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
