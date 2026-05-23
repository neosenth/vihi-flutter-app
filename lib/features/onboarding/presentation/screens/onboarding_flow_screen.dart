import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/util/age_policy.dart';
import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../../../profile/presentation/screens/avatar_crop_screen.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_progress_bar.dart';

class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  ConsumerState<OnboardingFlowScreen> createState() =>
      _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  late FixedExtentScrollController _dayController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;

  int _stepIndex = 0;
  int _selectedDay = 1;
  int _selectedMonth = 1;
  int _selectedYear = 2000;

  File? _selectedImage;
  bool _isUsernameAvailable = false;
  bool _isCheckingUsername = false;
  Timer? _debounceTimer;
  List<String> _suggestions = [];
  int _usernameRequestId = 0;
  int _suggestionRequestId = 0;

  final List<String> _months = const [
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final onboardingState = ref.read(onboardingProvider);
      _stepIndex = onboardingState.currentStepIndex;
      if (onboardingState.firstName != null) {
        _firstNameController.text = onboardingState.firstName!;
      }
      if (onboardingState.lastName != null) {
        _lastNameController.text = onboardingState.lastName!;
      }
      if (onboardingState.username != null) {
        _usernameController.text = onboardingState.username!;
      }
      if (_firstNameController.text.isNotEmpty &&
          _lastNameController.text.isNotEmpty) {
        _generateSuggestions(
          _firstNameController.text,
          _lastNameController.text,
        );
      }
      if (_usernameController.text.isNotEmpty) {
        _onUsernameChanged(_usernameController.text);
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  bool get _isNameValid =>
      _firstNameController.text.trim().isNotEmpty &&
      _lastNameController.text.trim().isNotEmpty;

  bool get _isDobValid {
    final date = DateTime(_selectedYear, _selectedMonth, _selectedDay);
    return AgePolicy.isEligibleDateOfBirth(date);
  }

  bool get _isProfileValid =>
      _usernameController.text.trim().isNotEmpty &&
      _isUsernameAvailable &&
      !_isCheckingUsername;

  bool get _isCurrentStepValid {
    if (_stepIndex == 0) return _isNameValid;
    if (_stepIndex == 1) return _isDobValid;
    return _isProfileValid;
  }

  void _setStepIndex(int stepIndex) {
    final clampedStepIndex = stepIndex
        .clamp(0, OnboardingStep.values.length - 1)
        .toInt();
    ref
        .read(onboardingProvider.notifier)
        .setCurrentStep(OnboardingStep.values[clampedStepIndex]);
    setState(() => _stepIndex = clampedStepIndex);
  }

  int _getYearIndex(int year) => DateTime.now().year - year;

  int _getDaysInMonth(int month, int year) => DateTime(year, month + 1, 0).day;

  String _formatDate() {
    final month = _selectedMonth.toString().padLeft(2, '0');
    final day = _selectedDay.toString().padLeft(2, '0');
    return '$_selectedYear-$month-$day';
  }

  Future<void> _generateSuggestions(String firstName, String lastName) async {
    final first = firstName.trim().toLowerCase();
    final last = lastName.trim().toLowerCase();
    if (first.isEmpty || last.isEmpty) {
      if (!mounted) return;
      setState(() => _suggestions = []);
      return;
    }

    final sanitize = RegExp(r'[^a-z0-9]+');
    final firstPart = first.replaceAll(sanitize, '_');
    final lastPart = last.replaceAll(sanitize, '_');
    final base = '${firstPart}_$lastPart'.replaceAll(RegExp(r'_+'), '_');
    if (base.isEmpty || base == '_') return;

    final requestId = ++_suggestionRequestId;
    final candidates = <String>[
      base,
      '${base}1',
      '$base.123',
      '${base}_official',
    ];
    final available = <String>[];
    final notifier = ref.read(onboardingProvider.notifier);

    for (final candidate in candidates) {
      final isAvailable = await notifier.checkUsername(candidate);
      if (requestId != _suggestionRequestId) return;
      if (isAvailable) available.add(candidate);
    }

    if (!mounted || requestId != _suggestionRequestId) return;
    setState(() => _suggestions = available);
  }

  Future<void> _pickImage() async {
    ref
        .read(onboardingProvider.notifier)
        .saveUsernameDraft(_usernameController.text.trim());
    ref
        .read(onboardingProvider.notifier)
        .setCurrentStep(OnboardingStep.profilePicture);

    final result = await MediaPickerBottomSheet.show(
      context,
      config: MediaPickerConfig.avatar(),
    );
    if (result == null || result.files.isEmpty || !mounted) return;

    final path = result.files.first.path;
    if (path.isEmpty) return;

    final croppedFile = await Navigator.of(context).push<File>(
      MaterialPageRoute<File>(
        builder: (_) => AvatarCropScreen(sourcePath: path),
      ),
    );
    if (croppedFile == null || !croppedFile.existsSync() || !mounted) return;
    setState(() => _selectedImage = croppedFile);
  }

  void _onUsernameChanged(String value) {
    _debounceTimer?.cancel();
    final username = value.trim();
    _usernameRequestId += 1;
    final requestId = _usernameRequestId;
    ref.read(onboardingProvider.notifier).saveUsernameDraft(username);

    if (username.isEmpty) {
      setState(() {
        _isUsernameAvailable = false;
        _isCheckingUsername = false;
      });
      return;
    }

    setState(() {
      _isCheckingUsername = true;
    });

    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      final isAvailable = await ref
          .read(onboardingProvider.notifier)
          .checkUsername(username);

      if (!mounted || requestId != _usernameRequestId) return;
      setState(() {
        _isUsernameAvailable = isAvailable;
        _isCheckingUsername = false;
      });
    });
  }

  void _selectSuggestion(String suggestion) {
    _debounceTimer?.cancel();
    _usernameRequestId += 1;
    _usernameController.text = suggestion;
    setState(() {
      _isCheckingUsername = false;
      _isUsernameAvailable = true;
    });
  }

  Future<void> _onBackPressed() async {
    final onboardingState = ref.read(onboardingProvider);
    if (onboardingState.isLoading) return;
    if (_stepIndex > 0) {
      _setStepIndex(_stepIndex - 1);
      return;
    }
    if (context.canPop()) {
      context.pop();
    }
  }

  Future<void> _onContinuePressed() async {
    if (_stepIndex == 0 && !_formKey.currentState!.validate()) return;
    if (!_isCurrentStepValid) return;

    if (_stepIndex < 2) {
      if (_stepIndex == 0) {
        ref
            .read(onboardingProvider.notifier)
            .saveName(
              _firstNameController.text.trim(),
              _lastNameController.text.trim(),
            );
      } else if (_stepIndex == 1) {
        ref.read(onboardingProvider.notifier).saveDateOfBirth(_formatDate());
      }

      _setStepIndex(_stepIndex + 1);
      return;
    }

    final success = await ref
        .read(onboardingProvider.notifier)
        .submitOnboarding(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          dateOfBirth: _formatDate(),
          username: _usernameController.text.trim(),
          imageFile: _selectedImage,
        );
    if (!mounted) return;
    if (success) {
      // Router redirect handles the transition to the post-onboarding showcase
      // once onboarding completion flips auth state to authenticated.
      return;
    }
  }

  String _titleForStep(BuildContext context) {
    if (_stepIndex == 0) return context.l10n.onboardingNameTitle;
    if (_stepIndex == 1) return context.l10n.onboardingDobTitle;
    return context.l10n.onboardingProfileTitle;
  }

  Widget _buildStepContent(BuildContext context) {
    if (_stepIndex == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VihiLabeledField(
            label: context.l10n.firstName,
            field: VihiClearableTextField(
              hint: 'John',
              decoration: VihiInputDecorations.standard(
                context,
                hintText: 'John',
                contentPadding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.inputPaddingVertical,
                  AppSpacing.inputPaddingHorizontal,
                  AppSpacing.inputPaddingVertical,
                ),
              ),
              controller: _firstNameController,
              keyboardType: TextInputType.name,
              autofocus: true,
              onChanged: (_) {
                setState(() {});
                _generateSuggestions(
                  _firstNameController.text,
                  _lastNameController.text,
                );
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your first name';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          VihiLabeledField(
            label: context.l10n.lastName,
            field: VihiClearableTextField(
              hint: 'Doe',
              decoration: VihiInputDecorations.standard(
                context,
                hintText: 'Doe',
                contentPadding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.inputPaddingVertical,
                  AppSpacing.inputPaddingHorizontal,
                  AppSpacing.inputPaddingVertical,
                ),
              ),
              controller: _lastNameController,
              keyboardType: TextInputType.name,
              onChanged: (_) {
                setState(() {});
                _generateSuggestions(
                  _firstNameController.text,
                  _lastNameController.text,
                );
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your last name';
                }
                return null;
              },
            ),
          ),
        ],
      );
    }

    if (_stepIndex == 1) {
      final theme = Theme.of(context);
      final textTheme = theme.textTheme;
      final colorScheme = theme.colorScheme;
      final currentYear = DateTime.now().year;
      final daysInMonth = _getDaysInMonth(_selectedMonth, _selectedYear);
      final pickerBaseStyle = (textTheme.bodyLarge ?? TextStyle()).copyWith(
        fontFamily: context.appFontScheme.headingFontFamily,
      );

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VihiLabeledField(
              label: context.l10n.selectedDate,
              labelStyle: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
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
                    Text(
                      '${_selectedDay.toString().padLeft(2, '0')}/${_selectedMonth.toString().padLeft(2, '0')}/$_selectedYear',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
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
            const SizedBox(height: AppSpacing.xxxl),
            SizedBox(
              height: 250,
              child: Row(
                children: [
                  // Day
                  Expanded(
                    flex: 2,
                    child: CupertinoPicker(
                      scrollController: _dayController,
                      itemExtent: 44,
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
                              fontSize: 18,
                              fontWeight: index + 1 == _selectedDay
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: index + 1 == _selectedDay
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
                  // Month
                  Expanded(
                    flex: 3,
                    child: CupertinoPicker(
                      scrollController: _monthController,
                      itemExtent: 44,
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
                            _months[index],
                            style: pickerBaseStyle.copyWith(
                              fontSize: 18,
                              fontWeight: index + 1 == _selectedMonth
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: index + 1 == _selectedMonth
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
                  // Year
                  Expanded(
                    flex: 2,
                    child: CupertinoPicker(
                      scrollController: _yearController,
                      itemExtent: 44,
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
                              fontSize: 18,
                              fontWeight: year == _selectedYear
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: year == _selectedYear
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
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final inputTheme = theme.inputDecorationTheme;
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    final unselectedBorderColor =
        inputTheme.enabledBorder?.borderSide.color ??
        inputTheme.border?.borderSide.color ??
        colorScheme.outline;
    final statusColor = _usernameController.text.isEmpty
        ? null
        : (_isCheckingUsername
              ? colorScheme.primary
              : (_isUsernameAvailable ? AppColors.success : colorScheme.error));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: GestureDetector(
            onTap: _pickImage,
            child: Stack(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary,
                    shape: BoxShape.circle,
                    image: _selectedImage != null
                        ? DecorationImage(
                            image: FileImage(_selectedImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _selectedImage == null
                      ? Icon(
                          Iconsax.user_copy,
                          size: 52,
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.scaffoldBackgroundColor,
                        width: 3,
                      ),
                    ),
                    child: const Icon(
                      Iconsax.edit_copy,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: isKeyboardVisible ? AppSpacing.lg : AppSpacing.xl),
        VihiLabeledField(
          label: context.l10n.username,
          labelBottomSpacing: AppSpacing.sm,
          field: VihiTextField(
            controller: _usernameController,
            onChanged: _onUsernameChanged,
            decoration: VihiInputDecorations.standard(
              context,
              hintText: 'john_doe',
              enabledBorderColor: statusColor ?? unselectedBorderColor,
              focusedBorderColor: statusColor ?? colorScheme.primary,
              suffixIcon: _isCheckingUsername
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      ),
                    )
                  : _usernameController.text.isNotEmpty
                  ? Icon(
                      _isUsernameAvailable
                          ? Iconsax.tick_circle_copy
                          : Iconsax.close_circle_copy,
                      color: _isUsernameAvailable
                          ? AppColors.success
                          : colorScheme.error,
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_suggestions.isNotEmpty && !isKeyboardVisible)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _suggestions.map((suggestion) {
              final isSelected = _usernameController.text == suggestion;
              return GestureDetector(
                onTap: () => _selectSuggestion(suggestion),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colorScheme.primary.withValues(alpha: 0.1)
                        : colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? colorScheme.primary
                          : unselectedBorderColor,
                    ),
                  ),
                  child: Text(
                    suggestion,
                    style: (textTheme.bodySmall ?? TextStyle()).copyWith(
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurface.withValues(alpha: 0.7),
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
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
      if (next.currentStepIndex != _stepIndex) {
        setState(() => _stepIndex = next.currentStepIndex);
      }
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePaddingHorizontal,
                  AppSpacing.md,
                  AppSpacing.pagePaddingHorizontal,
                  0,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: _stepIndex > 0
                          ? IconButton(
                              onPressed: _onBackPressed,
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OnboardingProgressBar(
                        currentStep: _stepIndex,
                        totalSteps: 3,
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pagePaddingHorizontal,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        _titleForStep(context),
                        style: textTheme.displayLarge,
                        textAlign: TextAlign.center,
                      ),
                      if (_stepIndex == 1) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          context.l10n.onboardingDobSubtitle,
                          style: textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.72,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      SizedBox(
                        height: isKeyboardVisible
                            ? AppSpacing.xl
                            : AppSpacing.xxl,
                      ),
                      _buildStepContent(context),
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
                  onPressed: _isCurrentStepValid && !onboardingState.isLoading
                      ? _onContinuePressed
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
