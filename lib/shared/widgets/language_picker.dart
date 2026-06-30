import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/theme/vihi_colors.dart';
import '../../l10n/app_localizations.dart';

/// Every supported Indic script's Noto font, so each language's NATIVE name
/// renders regardless of the currently-active locale's font scheme (which only
/// carries its own script). Without this, e.g. the Tamil entry shows tofu while
/// the app is in English unless the OS happens to provide a fallback glyph.
const List<String> _nativeScriptFallback = [
  AppFontFamilies.notoSansDevanagari,
  AppFontFamilies.notoSansTamil,
  AppFontFamilies.notoSansTelugu,
  AppFontFamilies.notoSansBengali,
  AppFontFamilies.notoSansOriya,
  AppFontFamilies.notoSansGujarati,
  AppFontFamilies.notoSansKannada,
  AppFontFamilies.notoSansMalayalam,
];

/// Presents the app-language chooser as a modal bottom sheet and persists the
/// selection (writes [localeProvider]). Safe to call from anywhere with a
/// [WidgetRef] — mirrors [showThemeModePicker] so the Language + Appearance rows
/// share the same bottom-sheet UX. Used from the guest account page and reusable
/// elsewhere.
Future<void> showLanguagePicker(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    // Render above the shell's floating bottom navigation bar.
    useRootNavigator: true,
    // 10 languages — let the sheet grow and scroll rather than clip.
    isScrollControlled: true,
    builder: (sheetContext) {
      final colors = sheetContext.colors;
      final currentTag = canonicalLocaleTag(ref.read(currentLocaleProvider));
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  l10n.language,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final language in supportedLanguages)
                        _LanguageTile(
                          language: language,
                          selected: language.code == currentTag,
                          onTap: () {
                            ref
                                .read(localeProvider.notifier)
                                .setLocaleByCode(language.code);
                            Navigator.of(sheetContext).pop();
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final LanguageOption language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final showRomanName = language.name != language.nativeName;
    return Material(
      color: selected ? colors.goldTint : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? colors.gold.withValues(alpha: 0.18)
                      : colors.surface2,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  language.firstLetterInNative,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.gold : colors.muted,
                    fontFamilyFallback: _nativeScriptFallback,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      language.nativeName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? colors.gold : colors.text,
                        fontFamilyFallback: _nativeScriptFallback,
                      ),
                    ),
                    if (showRomanName)
                      Text(
                        language.name,
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                  ],
                ),
              ),
              if (selected)
                Icon(Iconsax.tick_circle_copy, size: 20, color: colors.gold),
            ],
          ),
        ),
      ),
    );
  }
}
