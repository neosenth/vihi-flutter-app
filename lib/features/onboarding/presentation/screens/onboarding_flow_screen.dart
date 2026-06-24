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

  // Default position the picker opens at (a likely-eligible date). Not shown in
  // the field until the user actually confirms a date — see [_hasPickedDate].
  int _selectedDay = 1;
  int _selectedMonth = 1;
  int _selectedYear = 2000;
  bool _hasPickedDate = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year - 18;
    _selectedMonth = now.month;
    _selectedDay = now.day;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _displayNameFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _displayNameFocusNode.dispose();
    super.dispose();
  }

  DateTime get _selectedDate =>
      DateTime(_selectedYear, _selectedMonth, _selectedDay);

  bool get _isDisplayNameValid =>
      _displayNameController.text
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ')
          .length >=
      2;

  bool get _isDobValid => AgePolicy.isEligibleDateOfBirth(_selectedDate);

  bool get _canContinue =>
      _isDisplayNameValid && _hasPickedDate && _isDobValid;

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

  Widget _buildBirthdayField(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final showError = _hasPickedDate && !_isDobValid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VihiLabeledField(
          label: context.l10n.accountSetupBirthdayLabel,
          helperText: context.l10n.accountSetupBirthdayHelper,
          field: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              FocusScope.of(context).unfocus();
              _openBirthdayPicker(context);
            },
            child: Container(
              height: 57,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: showError
                      ? colorScheme.error.withValues(alpha: 0.7)
                      : colorScheme.outline.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Iconsax.calendar_1_copy,
                    size: 22,
                    color: _hasPickedDate
                        ? null
                        : colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      _hasPickedDate
                          ? DateFormat.yMMMd(locale).format(_selectedDate)
                          : context.l10n.selectDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: _hasPickedDate
                            ? FontWeight.bold
                            : FontWeight.w500,
                        fontSize: 18,
                        color: _hasPickedDate
                            ? colorScheme.onSurface
                            : colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  Icon(
                    Iconsax.arrow_down_1_copy,
                    size: 18,
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showError) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Iconsax.info_circle_copy, size: 18, color: colorScheme.error),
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
      ],
    );
  }

  Future<void> _openBirthdayPicker(BuildContext context) async {
    final now = DateTime.now();
    final initial = _hasPickedDate
        ? _selectedDate
        : DateTime(now.year - 18, now.month, now.day);
    final colorScheme = Theme.of(context).colorScheme;
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _BirthdayPickerSheet(initialDate: initial),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedYear = picked.year;
        _selectedMonth = picked.month;
        _selectedDay = picked.day;
        _hasPickedDate = true;
      });
    }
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
                    _buildBirthdayField(context),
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

/// Modal wheel picker for the birthday, opened from the account-setup field.
/// Returns the chosen [DateTime] via [Navigator.pop], or null if dismissed.
class _BirthdayPickerSheet extends StatefulWidget {
  const _BirthdayPickerSheet({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_BirthdayPickerSheet> createState() => _BirthdayPickerSheetState();
}

class _BirthdayPickerSheetState extends State<_BirthdayPickerSheet> {
  late int _day;
  late int _month;
  late int _year;
  late FixedExtentScrollController _dayController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;

  int get _currentYear => DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _day = widget.initialDate.day;
    _month = widget.initialDate.month;
    _year = widget.initialDate.year;
    _dayController = FixedExtentScrollController(initialItem: _day - 1);
    _monthController = FixedExtentScrollController(initialItem: _month - 1);
    _yearController = FixedExtentScrollController(
      initialItem: _currentYear - _year,
    );
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  int _daysInMonth(int month, int year) => DateTime(year, month + 1, 0).day;

  List<String> _months(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return List<String>.generate(
      12,
      (index) => DateFormat.MMMM(locale).format(DateTime(2000, index + 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final months = _months(context);
    final daysInMonth = _daysInMonth(_month, _year);
    final pickerBaseStyle = (textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontFamily: context.appFontScheme.bodyFontFamily,
      fontFamilyFallback: context.appFontScheme.fontFamilyFallback,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              context.l10n.accountSetupBirthdayLabel,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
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
                        setState(() => _day = index + 1);
                      },
                      children: List.generate(
                        daysInMonth,
                        (index) => Center(
                          child: Text(
                            '${index + 1}',
                            style: pickerBaseStyle.copyWith(
                              fontSize: 17,
                              fontWeight: index + 1 == _day
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: index + 1 == _day
                                  ? colorScheme.primary
                                  : colorScheme.onSurface.withValues(
                                      alpha: 0.4,
                                    ),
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
                          _month = index + 1;
                          final maxDay = _daysInMonth(_month, _year);
                          if (_day > maxDay) {
                            _day = maxDay;
                            _dayController.jumpToItem(_day - 1);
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
                              fontWeight: index + 1 == _month
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: index + 1 == _month
                                  ? colorScheme.primary
                                  : colorScheme.onSurface.withValues(
                                      alpha: 0.4,
                                    ),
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
                          _year = _currentYear - index;
                          final maxDay = _daysInMonth(_month, _year);
                          if (_day > maxDay) {
                            _day = maxDay;
                            _dayController.jumpToItem(_day - 1);
                          }
                        });
                      },
                      children: List.generate(100, (index) {
                        final year = _currentYear - index;
                        return Center(
                          child: Text(
                            '$year',
                            style: pickerBaseStyle.copyWith(
                              fontSize: 17,
                              fontWeight: year == _year
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: year == _year
                                  ? colorScheme.primary
                                  : colorScheme.onSurface.withValues(
                                      alpha: 0.4,
                                    ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            VihiButton(
              text: context.l10n.done,
              onPressed: () =>
                  Navigator.of(context).pop(DateTime(_year, _month, _day)),
            ),
          ],
        ),
      ),
    );
  }
}
