import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  /// When true, opened from profile/settings: back goes to profile, no Continue button.
  final bool fromProfile;

  const LanguageScreen({super.key, this.fromProfile = false});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  String? _selectedCode;

  /// Effective selected code: user-tapped value or current locale.
  String _effectiveSelectedCode(WidgetRef ref) {
    return _selectedCode ??
        canonicalLocaleTag(ref.watch(currentLocaleProvider));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final filtered = supportedLanguages;
    final effectiveSelected = _effectiveSelectedCode(ref);

    return Scaffold(
      backgroundColor: colors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Iconsax.arrow_left_2_copy,
            color: colors.text,
          ),
          onPressed: () {
            if (widget.fromProfile) {
              context.go(AppRoutes.settings);
            } else if (context.canPop()) {
              context.pop();
            } else {
              SystemNavigator.pop();
            }
          },
        ),
        title: Text(
          context.l10n.language,
          style: context.appTypography.topBarTitle.copyWith(
            color: colors.text,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Language list inside a white card with grey dividers
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                  vertical: AppSpacing.md,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.04),
                        offset: Offset(0, 2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(filtered.length * 2 - 1, (i) {
                        if (i.isOdd) {
                          return Divider(
                            height: 1,
                            thickness: 1,
                            color: colors.line,
                          );
                        }
                        final index = i ~/ 2;
                        final lang = filtered[index];
                        final isSelected = effectiveSelected == lang.code;
                        return VihiPressable(
                          color: colors.surface,
                          onTap: () {
                            setState(() => _selectedCode = lang.code);
                            if (supportedLocales.any(
                              (l) => canonicalLocaleTag(l) == lang.code,
                            )) {
                              ref
                                  .read(localeProvider.notifier)
                                  .setLocaleByCode(lang.code);
                            }
                          },
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.16),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    lang.script,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.name,
                                      style: TextStyle(
                                        color: colors.text,
                                        fontSize: 16,
                                        fontWeight: FontWeight.normal,
                                        height: 1.5,
                                      ),
                                    ),
                                    Text(
                                      lang.nativeName,
                                      style: TextStyle(
                                        color: colors.text
                                            .withValues(alpha: 0.5),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Iconsax.tick_circle,
                                  color: colors.primary,
                                  size: 24,
                                ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
            if (!widget.fromProfile) ...[
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                ),
                child: VihiButton(
                  text: context.l10n.continueButton,
                  onPressed: () => context.push(AppRoutes.phone),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }
}
