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
  static const Color searchBg = Color(0xFFF8F9FA);
  static const Color searchBorder = Color(0xFFE9ECEF);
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
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCode;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(
        () => _searchQuery = _searchController.text.trim().toLowerCase(),
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LanguageOption> get _filteredLanguages {
    if (_searchQuery.isEmpty) return supportedLanguages;
    return supportedLanguages
        .where((l) => l.name.toLowerCase().contains(_searchQuery))
        .toList();
  }

  /// Effective selected code: user-tapped value or current locale.
  String _effectiveSelectedCode(WidgetRef ref) {
    return _selectedCode ?? ref.watch(currentLocaleProvider).languageCode;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredLanguages;
    final effectiveSelected = _effectiveSelectedCode(ref);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy, color: _AppLanguageColors.title),
          onPressed: () {
            if (widget.fromProfile) {
              context.go(AppRoutes.settings);
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          'App Language',
          style: TextStyle(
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
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePaddingHorizontal,
                8,
                AppSpacing.pagePaddingHorizontal,
                16,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: _AppLanguageColors.searchBg,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _AppLanguageColors.searchBorder,
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: TextStyle(
                      color: _AppLanguageColors.title.withValues(alpha: 0.6),
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                    ),
                    prefixIcon: Icon(
                      Iconsax.search_normal_1,
                      color: _AppLanguageColors.title,
                      size: 22,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                  style: const TextStyle(
                    color: _AppLanguageColors.listText,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            // Language list with dividers
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                ),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: _AppLanguageColors.divider,
                ),
                itemBuilder: (context, index) {
                  final lang = filtered[index];
                  final isSelected = effectiveSelected == lang.code;
                  return Material(
                    color: Colors.transparent,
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
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                lang.name,
                                style: const TextStyle(
                                  color: _AppLanguageColors.listText,
                                  fontSize: 16,
                                  fontWeight: FontWeight.normal,
                                  height: 1.5,
                                ),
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
