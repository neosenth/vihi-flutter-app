import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_progress_bar.dart';

class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _firstNameController.text.isNotEmpty &&
      _lastNameController.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingProvider);
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    ref.listen<OnboardingState>(onboardingProvider, (previous, next) {
      if (!mounted) return;
      if (next.currentStep == OnboardingStep.dateOfBirth) {
        context.go(AppRoutes.onboardingDob);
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.md),
                // Progress bar
                const OnboardingProgressBar(currentStep: 0, totalSteps: 4),
                const SizedBox(height: AppSpacing.xxl),
                // Title
                Text(
                  context.l10n.onboardingNameTitle,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: isKeyboardVisible ? AppSpacing.xl : AppSpacing.xxl,
                ),
                // First name
                VihiClearableTextField(
                  label: context.l10n.firstName,
                  controller: _firstNameController,
                  keyboardType: TextInputType.name,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your first name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                // Last name
                VihiClearableTextField(
                  label: context.l10n.lastName,
                  controller: _lastNameController,
                  keyboardType: TextInputType.name,
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your last name';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: isKeyboardVisible
                      ? AppSpacing.xl
                      : MediaQuery.of(context).size.height * 0.25,
                ),
                // Continue button
                VihiButton(
                  text: context.l10n.continueButton,
                  isLoading: onboardingState.isLoading,
                  onPressed: _isValid
                      ? () {
                          if (_formKey.currentState!.validate()) {
                            ref
                                .read(onboardingProvider.notifier)
                                .saveName(
                                  _firstNameController.text,
                                  _lastNameController.text,
                                );
                          }
                        }
                      : null,
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
