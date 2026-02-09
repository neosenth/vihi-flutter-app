import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_progress_bar.dart';

class DateOfBirthScreen extends ConsumerStatefulWidget {
  const DateOfBirthScreen({super.key});

  @override
  ConsumerState<DateOfBirthScreen> createState() => _DateOfBirthScreenState();
}

class _DateOfBirthScreenState extends ConsumerState<DateOfBirthScreen> {
  late FixedExtentScrollController _dayController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;

  int _selectedDay = 1;
  int _selectedMonth = 1;
  int _selectedYear = 2000;

  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year - 18;
    _selectedMonth = now.month;
    _selectedDay = now.day;

    _dayController = FixedExtentScrollController(initialItem: _selectedDay - 1);
    _monthController = FixedExtentScrollController(
      initialItem: _selectedMonth - 1,
    );
    _yearController = FixedExtentScrollController(
      initialItem: _getYearIndex(_selectedYear),
    );
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  int _getYearIndex(int year) {
    final currentYear = DateTime.now().year;
    return currentYear - year;
  }

  int _getDaysInMonth(int month, int year) {
    return DateTime(year, month + 1, 0).day;
  }

  String _formatDate() {
    final month = _selectedMonth.toString().padLeft(2, '0');
    final day = _selectedDay.toString().padLeft(2, '0');
    return '$_selectedYear-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingProvider);
    final currentYear = DateTime.now().year;
    final daysInMonth = _getDaysInMonth(_selectedMonth, _selectedYear);

    ref.listen<OnboardingState>(onboardingProvider, (previous, next) {
      if (next.currentStep == OnboardingStep.profilePicture) {
        context.push(AppRoutes.onboardingProfile);
      }
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.md),
            // Progress bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
              ),
              child: const OnboardingProgressBar(currentStep: 1, totalSteps: 4),
            ),
            const SizedBox(height: AppSpacing.xxl),
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
              ),
              child: Text(
                context.l10n.onboardingDobTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            // Date picker wheels
            Expanded(
              child: Row(
                children: [
                  // Day picker
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _dayController,
                      itemExtent: 40,
                      selectionOverlay:
                          const CupertinoPickerDefaultSelectionOverlay(
                            background: Colors.transparent,
                          ),
                      onSelectedItemChanged: (index) {
                        setState(() {
                          _selectedDay = index + 1;
                        });
                      },
                      children: List.generate(
                        daysInMonth,
                        (index) => Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: index + 1 == _selectedDay
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: index + 1 == _selectedDay
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Month picker
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _monthController,
                      itemExtent: 40,
                      selectionOverlay:
                          const CupertinoPickerDefaultSelectionOverlay(
                            background: Colors.transparent,
                          ),
                      onSelectedItemChanged: (index) {
                        setState(() {
                          _selectedMonth = index + 1;
                          // Adjust day if it exceeds days in new month
                          final daysInNewMonth = _getDaysInMonth(
                            _selectedMonth,
                            _selectedYear,
                          );
                          if (_selectedDay > daysInNewMonth) {
                            _selectedDay = daysInNewMonth;
                            _dayController.jumpToItem(_selectedDay - 1);
                          }
                        });
                      },
                      children: List.generate(
                        12,
                        (index) => Center(
                          child: Text(
                            _months[index],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: index + 1 == _selectedMonth
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: index + 1 == _selectedMonth
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Year picker
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _yearController,
                      itemExtent: 40,
                      selectionOverlay:
                          const CupertinoPickerDefaultSelectionOverlay(
                            background: Colors.transparent,
                          ),
                      onSelectedItemChanged: (index) {
                        setState(() {
                          _selectedYear = currentYear - index;
                          // Adjust day for leap year changes
                          final daysInNewMonth = _getDaysInMonth(
                            _selectedMonth,
                            _selectedYear,
                          );
                          if (_selectedDay > daysInNewMonth) {
                            _selectedDay = daysInNewMonth;
                            _dayController.jumpToItem(_selectedDay - 1);
                          }
                        });
                      },
                      children: List.generate(
                        100, // 100 years back
                        (index) {
                          final year = currentYear - index;
                          return Center(
                            child: Text(
                              '$year',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: year == _selectedYear
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: year == _selectedYear
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Selection highlight
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.primary, width: 2),
                  bottom: BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            // Continue button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
              ),
              child: VihiButton(
                text: context.l10n.continueButton,
                isLoading: onboardingState.isLoading,
                onPressed: () {
                  ref
                      .read(onboardingProvider.notifier)
                      .saveDateOfBirth(_formatDate());
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
