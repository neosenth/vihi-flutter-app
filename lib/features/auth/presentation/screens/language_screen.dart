import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_button.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeState = ref.watch(localeProvider).value;
    final selectedCode = localeState?.locale.languageCode ?? 'en';
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isCompact = screenHeight < 600;
    final topPadding = isCompact ? AppSpacing.md : AppSpacing.xl;
    final titleFontSize = isCompact ? 24.0 : 28.0;
    final subtitleFontSize = isCompact ? 13.0 : 14.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePaddingHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: topPadding),
              Text(
                context.l10n.chooseLanguageTitle,
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.chooseLanguageSubtitle,
                style: TextStyle(
                  fontSize: subtitleFontSize,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isCompact ? AppSpacing.md : AppSpacing.xl),
              // Language grid – responsive aspect ratio so cards have enough height on all screens
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = (constraints.maxWidth - 16) / 2;
                    final screenHeight = MediaQuery.sizeOf(context).height;
                    // Taller cards on small screens so content fits; min height ~180px
                    final minCardHeight = screenHeight < 600 ? 180.0 : 172.0;
                    final aspectRatio = width / minCardHeight;
                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: aspectRatio,
                      ),
                      itemCount: supportedLanguages.length,
                      itemBuilder: (context, index) {
                        final lang = supportedLanguages[index];
                        final isSelected = selectedCode == lang.code;

                        return _LanguageCard(
                          language: lang,
                          isSelected: isSelected,
                          onTap: () {
                            // Change language immediately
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
              SizedBox(height: isCompact ? AppSpacing.md : AppSpacing.lg),
              VihiButton(
                text: context.l10n.continueButton,
                onPressed: () => context.push(AppRoutes.phone),
              ),
              SizedBox(height: isCompact ? AppSpacing.sm : AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScriptCircle extends StatelessWidget {
  final LanguageOption language;

  const _ScriptCircle({required this.language});

  @override
  Widget build(BuildContext context) {
    const size = 72.0;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final scale = screenHeight < 600 ? 0.85 : 1.0;
    final circleSize = size * scale;
    return Container(
      width: circleSize,
      height: circleSize,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          language.script,
          style: TextStyle(
            fontSize: (language.code == 'en' ? 32 : 28) * scale,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.05)
              : AppColors.background,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ScriptCircle(language: language),
              const SizedBox(height: 16),
              Text(
                language.nativeName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              _SelectionIndicator(isSelected: isSelected),
            ],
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: 2,
        ),
      ),
      child: isSelected
          ? const Icon(Iconsax.tick_circle_copy, color: Colors.white, size: 16)
          : null,
    );
  }
}
