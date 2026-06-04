import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/util/age_policy.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../providers/onboarding_provider.dart';

class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  ConsumerState<OnboardingFlowScreen> createState() =>
      _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen> {
  final _displayNameController = TextEditingController();
  final _displayNameFocusNode = FocusNode();
  late FixedExtentScrollController _dayController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;

  int _selectedDay = 1;
  int _selectedMonth = 1;
  int _selectedYear = 2000;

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _displayNameFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _displayNameFocusNode.dispose();
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  int _getYearIndex(int year) => DateTime.now().year - year;

  int _getDaysInMonth(int month, int year) => DateTime(year, month + 1, 0).day;

  DateTime get _selectedDate =>
      DateTime(_selectedYear, _selectedMonth, _selectedDay);

  bool get _isDisplayNameValid =>
      _displayNameController.text
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ')
          .length >=
      2;

  bool get _isDobValid => AgePolicy.isEligibleDateOfBirth(_selectedDate);

  bool get _canContinue => _isDisplayNameValid && _isDobValid;

  String _formatDateForApi() {
    final month = _selectedMonth.toString().padLeft(2, '0');
    final day = _selectedDay.toString().padLeft(2, '0');
    return '$_selectedYear-$month-$day';
  }

  String _localizedError(BuildContext context, String error) {
    return switch (error) {
      'onboarding_display_name_required' =>
        context.l10n.accountSetupDisplayNameError,
      'onboarding_username_auto_failed' =>
        context.l10n.accountSetupUsernameError,
      _ => error,
    };
  }

  Future<void> _onContinuePressed() async {
    FocusScope.of(context).unfocus();
    if (!_canContinue) return;
    final success = await ref
        .read(onboardingProvider.notifier)
        .submitAccountSetup(
          displayName: _displayNameController.text,
          dateOfBirth: _formatDateForApi(),
        );
    if (!mounted) return;
    if (success) {
      // Router redirect handles the transition to first-use assistance.
      return;
    }
  }

  List<String> _localizedMonths(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return List<String>.generate(
      12,
      (index) => DateFormat.MMMM(locale).format(DateTime(2000, index + 1)),
    );
  }

  Widget _buildDisplayNameField(BuildContext context) {
    return VihiLabeledField(
      label: context.l10n.accountSetupDisplayNameLabel,
      helperText: context.l10n.accountSetupDisplayNameHelper,
      field: VihiClearableTextField(
        hint: context.l10n.accountSetupDisplayNameHint,
        controller: _displayNameController,
        focusNode: _displayNameFocusNode,
        keyboardType: TextInputType.name,
        textInputAction: TextInputAction.next,
        autofocus: true,
        decoration: VihiInputDecorations.standard(
          context,
          hintText: context.l10n.accountSetupDisplayNameHint,
          prefixIcon: const Icon(Iconsax.user_copy),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildDobPicker(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final currentYear = DateTime.now().year;
    final daysInMonth = _getDaysInMonth(_selectedMonth, _selectedYear);
    final months = _localizedMonths(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final selectedDateLabel = DateFormat.yMMMd(locale).format(_selectedDate);
    final pickerBaseStyle = (textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontFamily: context.appFontScheme.headingFontFamily,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VihiLabeledField(
          label: context.l10n.accountSetupBirthdayLabel,
          helperText: context.l10n.accountSetupBirthdayHelper,
          field: Container(
            height: 57,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colorScheme.outline.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.calendar_1_copy, size: 22),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    selectedDateLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!_isDobValid) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Iconsax.info_circle_copy,
                size: 18,
                color: colorScheme.error,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  context.l10n.minimumAgeRequirement,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 190,
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: CupertinoPicker(
                  scrollController: _dayController,
                  itemExtent: 40,
                  selectionOverlay: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(AppSpacing.radiusFull),
                      ),
                    ),
                  ),
                  onSelectedItemChanged: (index) {
                    setState(() => _selectedDay = index + 1);
                  },
                  children: List.generate(
                    daysInMonth,
                    (index) => Center(
                      child: Text(
                        '${index + 1}',
                        style: pickerBaseStyle.copyWith(
                          fontSize: 17,
                          fontWeight: index + 1 == _selectedDay
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: index + 1 == _selectedDay
                              ? colorScheme.primary
                              : colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: CupertinoPicker(
                  scrollController: _monthController,
                  itemExtent: 40,
                  selectionOverlay: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.08),
                    ),
                  ),
                  onSelectedItemChanged: (index) {
                    setState(() {
                      _selectedMonth = index + 1;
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
                        months[index],
                        overflow: TextOverflow.ellipsis,
                        style: pickerBaseStyle.copyWith(
                          fontSize: 17,
                          fontWeight: index + 1 == _selectedMonth
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: index + 1 == _selectedMonth
                              ? colorScheme.primary
                              : colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: CupertinoPicker(
                  scrollController: _yearController,
                  itemExtent: 40,
                  selectionOverlay: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(AppSpacing.radiusFull),
                      ),
                    ),
                  ),
                  onSelectedItemChanged: (index) {
                    setState(() {
                      _selectedYear = currentYear - index;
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
                  children: List.generate(100, (index) {
                    final year = currentYear - index;
                    return Center(
                      child: Text(
                        '$year',
                        style: pickerBaseStyle.copyWith(
                          fontSize: 17,
                          fontWeight: year == _selectedYear
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: year == _selectedYear
                              ? colorScheme.primary
                              : colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final onboardingState = ref.watch(onboardingProvider);
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    ref.listen<OnboardingState>(onboardingProvider, (previous, next) {
      if (!mounted) return;
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_localizedError(context, next.error!))),
        );
      }
    });

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: isKeyboardVisible
                          ? AppSpacing.xl
                          : AppSpacing.xxxl,
                    ),
                    Text(
                      context.l10n.accountSetupTitle,
                      style: textTheme.displayLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      context.l10n.accountSetupSubtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.72,
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildDisplayNameField(context),
                    const SizedBox(height: AppSpacing.xl),
                    _buildDobPicker(context),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePaddingHorizontal,
                AppSpacing.md,
                AppSpacing.pagePaddingHorizontal,
                AppSpacing.xxl,
              ),
              child: VihiButton(
                text: context.l10n.continueButton,
                isLoading: onboardingState.isLoading,
                onPressed: _canContinue && !onboardingState.isLoading
                    ? _onContinuePressed
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
