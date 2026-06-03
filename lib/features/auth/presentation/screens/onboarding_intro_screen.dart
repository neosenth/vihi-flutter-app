import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_button.dart';

class OnboardingIntroScreen extends StatefulWidget {
  const OnboardingIntroScreen({super.key, this.afterOnboarding = false});

  final bool afterOnboarding;

  @override
  State<OnboardingIntroScreen> createState() => _OnboardingIntroScreenState();
}

class _OnboardingIntroScreenState extends State<OnboardingIntroScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const int _pageCount = 3;

  List<OnboardingData> _pages(BuildContext context) {
    final l10n = context.l10n;
    return [
      OnboardingData(
        image: 'assets/images/onboarding1.png',
        title: l10n.onboardingIntroHireTitle,
        subtitle: l10n.onboardingIntroHireSubtitle,
        buttonText: l10n.next,
      ),
      OnboardingData(
        image: 'assets/images/onboarding2.png',
        title: l10n.onboardingIntroPayTitle,
        subtitle: l10n.onboardingIntroPaySubtitle,
        buttonText: l10n.next,
      ),
      OnboardingData(
        image: 'assets/images/onboarding3.png',
        title: l10n.onboardingIntroOtpTitle,
        subtitle: l10n.onboardingIntroOtpSubtitle,
        buttonText: l10n.getStarted,
      ),
    ];
  }

  void _onNext() {
    if (_currentIndex < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    context.go(widget.afterOnboarding ? AppRoutes.feed : AppRoutes.phone);
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Skip Button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    context.l10n.skip,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final page = pages[index];
                  // Design specs: Top 127px, Left 49px, Width 314px, Height 364px
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 20), // Top margin shifted upward
                        // Image with fixed size
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 49.0),
                            child: SizedBox(
                              width: 314,
                              height: 364,
                              child: Image.asset(
                                page.image,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        // Title/Subtitle container with horizontal padding
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            children: [
                              Text(
                                page.title,
                                textAlign: TextAlign.center,
                                style: context.appTypography.h1.copyWith(
                                  color: const Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                page.subtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.fontFamily,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  height: 1.6,
                                  letterSpacing: 0.32,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentIndex == index ? 24 : 8,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _currentIndex == index
                        ? const Color(0xFFF16D34)
                        : const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Action Button using VihiButton and same padding as other onboarding steps
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePaddingHorizontal,
                AppSpacing.md,
                AppSpacing.pagePaddingHorizontal,
                AppSpacing.xxl,
              ),
              child: VihiButton(
                text: pages[_currentIndex].buttonText,
                onPressed: _onNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingData {
  final String image;
  final String title;
  final String subtitle;
  final String buttonText;

  OnboardingData({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.buttonText,
  });
}
