import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/persistent_bottom_nav_bar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const int _bioMaxLength = 200;

  late final TextEditingController _fullNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _genderController;
  late final TextEditingController _bioController;
  late final TextEditingController _phoneController;

  int get _bioRemaining =>
      (_bioMaxLength - _bioController.text.length).clamp(0, _bioMaxLength);

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: 'Rahul Singh');
    _usernameController = TextEditingController(text: '@rahul_singh');
    _genderController = TextEditingController(text: 'Male');
    _bioController = TextEditingController(
      text: 'Certified electrician, quick fixes and clean work.',
    )..addListener(() {
        setState(() {});
      });
    _phoneController = TextEditingController(text: '+91 9876543210');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _genderController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.profileOwn),
        ),
        centerTitle: true,
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                  vertical: AppSpacing.pagePaddingVertical,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    // Avatar with camera badge
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.backgroundSecondary,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.person,
                              size: 60,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Change Photo',
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 18,
                        color: Color(0xFF0C1014),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Full name
                    TextFormField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6C757D),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Username
                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.alternate_email),
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6C757D),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Gender
                    TextFormField(
                      controller: _genderController,
                      decoration: const InputDecoration(
                        labelText: 'Gender',
                        prefixIcon: Icon(Icons.wc),
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6C757D),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Bio / About with live remaining counter
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '$_bioRemaining/$_bioMaxLength',
                        style: const TextStyle(
                          fontFamily: 'Nunito Sans',
                          fontSize: 12,
                          color: Color(0xFF495057),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _bioController,
                      maxLines: 3,
                      maxLength: _bioMaxLength,
                      buildCounter: (
                        context, {
                        required int currentLength,
                        required bool isFocused,
                        required int? maxLength,
                      }) {
                        // Counter is already shown above; hide the default one.
                        return const SizedBox.shrink();
                      },
                      decoration: const InputDecoration(
                        labelText: 'Bio / About',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.info_outline),
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6C757D),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Phone number
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone no.',
                        prefixIcon: Icon(Icons.phone),
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6C757D),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl * 2),
                  ],
                ),
              ),
            ),

            // Bottom action row (Cancel / Save)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePaddingHorizontal,
                0,
                AppSpacing.pagePaddingHorizontal,
                8,
              ),
              child: SizedBox(
                height: 54,
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => context.go(AppRoutes.profileOwn),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFFCED4DA),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(1000),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // TODO: Save profile changes
                          context.go(AppRoutes.profileOwn);
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            fontFamily: 'Nunito Sans',
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PersistentBottomNavBar(
        currentIndex: 4,
      ),
    );
  }
}

