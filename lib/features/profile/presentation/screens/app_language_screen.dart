import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_button.dart';

/// Design colors from App Language screen (Figma)
class _AppLanguageColors {
  static const Color title = Color(0xFF494D4F); // 73, 69, 79
  static const Color listText = Color(0xFF1F2121); // 31, 33, 33
  static const Color divider = Color(0xFFE9ECEF);
}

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
    return _selectedCode ?? ref.watch(currentLocaleProvider).languageCode;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = supportedLanguages;
    final effectiveSelected = _effectiveSelectedCode(ref);

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: _AppLanguageColors.title,
          ),
          onPressed: () {
            if (widget.fromProfile) {
              context.go(AppRoutes.settings);
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          context.l10n.language,
          style: const TextStyle(
            color: _AppLanguageColors.title,
            fontSize: 18,
            fontWeight: FontWeight.w500,
            height: 1.5,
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
                    color: Colors.white,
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
                      children: List.generate(
                        filtered.length * 2 - 1,
                        (i) {
                          if (i.isOdd) {
                            return const Divider(
                              height: 1,
                              thickness: 1,
                              color: _AppLanguageColors.divider,
                            );
                          }
                          final index = i ~/ 2;
                          final lang = filtered[index];
                          final isSelected = effectiveSelected == lang.code;
                          return Material(
                            color: Colors.white,
                            child: InkWell(
                              onTap: () {
                                setState(() => _selectedCode = lang.code);
                                if (supportedLocales.any(
                                  (l) => l.languageCode == lang.code,
                                )) {
                                  ref
                                      .read(localeProvider.notifier)
                                      .setLocaleByCode(lang.code);
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: 16,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFF0EBF4),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          lang.script,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF6B4FA9),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            lang.name,
                                            style: const TextStyle(
                                              color:
                                                  _AppLanguageColors.listText,
                                              fontSize: 16,
                                              fontWeight: FontWeight.normal,
                                              height: 1.5,
                                            ),
                                          ),
                                          Text(
                                            lang.nativeName,
                                            style: TextStyle(
                                              color: _AppLanguageColors
                                                  .listText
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
                                        color: AppColors.primary,
                                        size: 24,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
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
