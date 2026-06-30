import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/theme/vihi_colors.dart';
import '../../l10n/app_localizations.dart';

/// Localized label for a [ThemeMode].
String themeModeLabel(AppLocalizations l10n, ThemeMode mode) {
  switch (mode) {
    case ThemeMode.system:
      return l10n.themeSystemDefault;
    case ThemeMode.light:
      return l10n.themeLight;
    case ThemeMode.dark:
      return l10n.themeDark;
  }
}

IconData _themeModeIcon(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.system:
      return Iconsax.mobile_copy;
    case ThemeMode.light:
      return Iconsax.sun_1_copy;
    case ThemeMode.dark:
      return Iconsax.moon_copy;
  }
}

/// Presents the appearance (theme mode) chooser as a modal bottom sheet and
/// persists the selection. Safe to call from anywhere with a [WidgetRef].
Future<void> showThemeModePicker(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    // Render above the shell's floating bottom navigation bar.
    useRootNavigator: true,
    builder: (sheetContext) {
      final colors = sheetContext.colors;
      final current = ref.read(currentThemeModeProvider);
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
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
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  l10n.appearance,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
              ),
              for (final mode in ThemeMode.values)
                _ThemeModeTile(
                  mode: mode,
                  selected: mode == current,
                  onTap: () {
                    ref.read(themeModeProvider.notifier).setThemeMode(mode);
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _ThemeModeTile extends StatelessWidget {
  const _ThemeModeTile({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: selected ? colors.goldTint : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Icon(
                _themeModeIcon(mode),
                size: 20,
                color: selected ? colors.gold : colors.iconSecondary,
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  themeModeLabel(l10n, mode),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? colors.gold : colors.text,
                  ),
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
