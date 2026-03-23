import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_search_field.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  /// Distance from safe-area bottom to the continue CTA; must match [Positioned.bottom].
  static const double _continueButtonBottomInset = 48.0;

  late final TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final localeState = ref.watch(localeProvider).value;
    final selectedCode = localeState?.locale.languageCode ?? 'en';
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isCompact = screenHeight < 600;
    final topPadding = isCompact ? AppSpacing.md : AppSpacing.xl;
    final query = _searchQuery.trim().toLowerCase();
    final filteredLanguages = supportedLanguages
        .where((lang) {
          if (query.isEmpty) return true;
          return lang.name.toLowerCase().contains(query) ||
              lang.nativeName.toLowerCase().contains(query) ||
              lang.code.toLowerCase().contains(query) ||
              lang.displayName.toLowerCase().contains(query) ||
              lang.region.toLowerCase().contains(query);
        })
        .toList(growable: false);

    final scrollBottomPadding = _continueButtonBottomInset +
        AppSpacing.buttonHeight +
        AppSpacing.sm;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: topPadding),
                  Text(
                    context.l10n.chooseLanguageTitle,
                    style: textTheme.displayLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    context.l10n.chooseLanguageSubtitle,
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: isCompact ? AppSpacing.md : AppSpacing.lg),
                  _SearchLanguageField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: scrollBottomPadding),
                      child: filteredLanguages.isEmpty
                          ? Center(
                              child: Text(
                                context.l10n.searchLanguage,
                                style: textTheme.bodyMedium,
                              ),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final width = (constraints.maxWidth - 14) / 2;
                                final minCardHeight = screenHeight < 600
                                    ? 130.0
                                    : 122.0;
                                final aspectRatio = width / minCardHeight;
                                return GridView.builder(
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 14,
                                        mainAxisSpacing: 14,
                                        childAspectRatio: aspectRatio,
                                      ),
                                  itemCount: filteredLanguages.length,
                                  itemBuilder: (context, index) {
                                    final lang = filteredLanguages[index];
                                    final isSelected = selectedCode == lang.code;

                                    return _LanguageCard(
                                      language: lang,
                                      isSelected: isSelected,
                                      onTap: () {
                                        ref
                                            .read(localeProvider.notifier)
                                            .setLocaleByCode(lang.code);
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: AppSpacing.pagePaddingHorizontal,
              right: AppSpacing.pagePaddingHorizontal,
              bottom: _continueButtonBottomInset,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: VihiButton(
                  text: context.l10n.continueButton,
                  onPressed: () => context.push(AppRoutes.phone),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchLanguageField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchLanguageField({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: VihiSearchBar(
        controller: controller,
        onChanged: onChanged,
        hintText: context.l10n.searchLanguage,
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final LanguageOption language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final inputTheme = theme.inputDecorationTheme;
    final unselectedBorderColor =
        inputTheme.enabledBorder?.borderSide.color ??
        inputTheme.border?.borderSide.color ??
        colorScheme.outline;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border.all(
            color: isSelected ? colorScheme.primary : unselectedBorderColor,
            width: isSelected ? 1.6 : 1.0,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _LanguageLetterCircle(language: language),
                const Spacer(),
                _SelectionIndicator(isSelected: isSelected),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              language.displayName,
              style: textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              language.region,
              style: textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageLetterCircle extends StatelessWidget {
  final LanguageOption language;

  const _LanguageLetterCircle({required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xFFF0EBF4),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          language.script,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6B4FA9),
          ),
        ),
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  final bool isSelected;

  const _SelectionIndicator({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: colorScheme.primary, width: 2),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}
