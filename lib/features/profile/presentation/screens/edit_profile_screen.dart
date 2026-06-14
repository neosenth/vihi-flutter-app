import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'avatar_crop_screen.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/age_policy.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../../data/repositories/profile_repository.dart';
import '../providers/current_user_profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static const int _bioMaxLength = 200;

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  User? _user;
  Gender? _selectedGender;
  DateTime? _dateOfBirth;
  bool _saving = false;
  bool _uploadingAvatar = false;
  String? _errorMessage;

  int get _bioRemaining =>
      (_bioMaxLength - _bioController.text.length).clamp(0, _bioMaxLength);

  bool get _isDateOfBirthEligible =>
      _dateOfBirth == null || AgePolicy.isEligibleDateOfBirth(_dateOfBirth!);

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _loadUser(User user) {
    if (_user?.id == user.id) return;
    _user = user;
    _firstNameController.text = user.firstName;
    _lastNameController.text = user.lastName;
    _bioController.text = user.bio;
    _selectedGender = user.gender;
    if (user.dateOfBirth.isNotEmpty) {
      try {
        _dateOfBirth = DateTime.parse(user.dateOfBirth);
      } catch (_) {
        _dateOfBirth = null;
      }
    } else {
      _dateOfBirth = null;
    }
  }

  String _genderLabel(BuildContext context, Gender g) {
    final l10n = context.l10n;
    switch (g) {
      case Gender.GENDER_MALE:
        return l10n.genderMale;
      case Gender.GENDER_FEMALE:
        return l10n.genderFemale;
      case Gender.GENDER_OTHER:
        return l10n.genderOther;
      case Gender.GENDER_PREFER_NOT_TO_SAY:
        return l10n.genderPreferNotToSay;
      default:
        return '';
    }
  }

  Future<void> _pickAndCropAvatar() async {
    final pickerResult = await MediaPickerBottomSheet.show(
      context,
      config: MediaPickerConfig.avatar(),
    );
    if (pickerResult == null || pickerResult.files.isEmpty || !mounted) return;

    final path = pickerResult.files.first.path;
    if (path.isEmpty) return;

    final file = await Navigator.of(context).push<io.File>(
      MaterialPageRoute<io.File>(
        builder: (_) => AvatarCropScreen(sourcePath: path),
      ),
    );
    if (file == null || !file.existsSync() || !mounted) return;
    setState(() {
      _uploadingAvatar = true;
      _errorMessage = null;
    });
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.uploadAvatar(file);
    if (!mounted) return;
    setState(() => _uploadingAvatar = false);
    if (!result.isSuccess) {
      setState(() => _errorMessage = result.error ?? 'Upload failed');
      return;
    }
    ref.invalidate(currentUserProfileProvider);
    final currentUserId = _user?.id ?? '';
    if (currentUserId.isNotEmpty) {
      await ref
          .read(sqliteApiCacheServiceProvider)
          .invalidate(
            namespace: ApiCachePolicies.currentUserProfile.namespace,
            userScope: currentUserId,
          );
    }
    final u = result.data?.user;
    if (u != null) {
      await ref
          .read(authStateProvider.notifier)
          .updateUserProfile(
            avatarUrl: u.avatarUrl.isNotEmpty ? u.avatarUrl : null,
          );
    }
  }

  Future<void> _save() async {
    final user = _user;
    if (user == null) return;
    if (!_isDateOfBirthEligible) {
      setState(() => _errorMessage = context.l10n.minimumAgeRequirement);
      return;
    }
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    final request = UpdateUserRequest(
      id: user.id,
      firstName: _firstNameController.text.trim().isNotEmpty
          ? _firstNameController.text.trim()
          : null,
      lastName: _lastNameController.text.trim().isNotEmpty
          ? _lastNameController.text.trim()
          : null,
      bio: _bioController.text.trim().isNotEmpty
          ? _bioController.text.trim()
          : null,
      gender:
          _selectedGender != null &&
              _selectedGender != Gender.GENDER_UNSPECIFIED
          ? _selectedGender
          : null,
      dateOfBirth: _dateOfBirth != null
          ? DateFormat('yyyy-MM-dd').format(_dateOfBirth!)
          : null,
    );
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.updateUser(request);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!result.isSuccess) {
      setState(() => _errorMessage = result.error ?? 'Save failed');
      return;
    }
    ref.invalidate(currentUserProfileProvider);
    final currentUserId = user.id;
    if (currentUserId.isNotEmpty) {
      await ref
          .read(sqliteApiCacheServiceProvider)
          .invalidate(
            namespace: ApiCachePolicies.currentUserProfile.namespace,
            userScope: currentUserId,
          );
    }
    final u = result.data?.user;
    if (u != null) {
      final displayName = [
        u.firstName,
        u.lastName,
      ].where((s) => s.isNotEmpty).join(' ').trim();
      await ref
          .read(authStateProvider.notifier)
          .updateUserProfile(
            displayName: displayName.isNotEmpty ? displayName : null,
          );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.go(AppRoutes.profile),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.editProfile,
          style: context.appTypography.topBarTitle,
        ),
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            return Center(
              child: Text(
                context.l10n.errorGeneric,
                style: TextStyle(color: Colors.grey[600]),
              ),
            );
          }
          _loadUser(user);
          return _buildBody(context, user);
        },
        loading: () => const _EditProfileSkeleton(),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.errorGeneric,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => ref.invalidate(currentUserProfileProvider),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, User user) {
    final avatarUrl = SafeUrl.sanitizeNetworkUrl(
      user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
    );
    final nextChangeAt = user.nextUsernameChangeAt > 0
        ? DateTime.fromMillisecondsSinceEpoch(
            user.nextUsernameChangeAt.toInt() * 1000,
          )
        : null;

    return Column(
      children: [
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              _errorMessage!,
              style: TextStyle(color: AppColors.error),
            ),
          ),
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
                GestureDetector(
                  onTap: _uploadingAvatar ? null : _pickAndCropAvatar,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.backgroundSecondary,
                          image: avatarUrl != null
                              ? DecorationImage(
                                  image: VihiImage.provider(avatarUrl),
                                  fit: BoxFit.cover,
                                  // Swallow transient load failures (DNS/network
                                  // blips) so they don't reach the global error
                                  // handler; the circle just shows its bg color.
                                  onError: (exception, stackTrace) {},
                                )
                              : null,
                        ),
                        child: avatarUrl == null && !_uploadingAvatar
                            ? const Icon(
                                Iconsax.user_copy,
                                size: 60,
                                color: AppColors.textSecondary,
                              )
                            : _uploadingAvatar
                            ? const Padding(
                                padding: EdgeInsets.all(32),
                                child: CircularProgressIndicator(),
                              )
                            : null,
                      ),
                      if (!_uploadingAvatar)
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
                              Iconsax.camera_copy,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.l10n.changePhoto,
                  style: TextStyle(
                    fontFamily: context.appFontScheme.bodyFontFamily,
                    fontSize: 18,
                    color: Color(0xFF0C1014),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                TextFormField(
                  controller: _firstNameController,
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: context.l10n.firstName,
                    prefixIcon: const Icon(Iconsax.user_copy),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _lastNameController,
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: context.l10n.lastName,
                    prefixIcon: const Icon(Iconsax.user_copy),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Username: read-only, with optional "Change" to update-username screen
                InputDecorator(
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: context.l10n.username,
                    prefixIcon: const Icon(Iconsax.sms_copy),
                    suffixIcon: user.canChangeUsername
                        ? TextButton(
                            onPressed: () {
                              context.push(
                                AppRoutes.updateUsername,
                                extra: {
                                  'userId': user.id,
                                  'currentUsername': user.username,
                                  'canChangeUsername': true,
                                  if (user.nextUsernameChangeAt > 0)
                                    'nextUsernameChangeAt': user
                                        .nextUsernameChangeAt
                                        .toInt(),
                                },
                              );
                            },
                            child: Text(context.l10n.change),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Text(
                        user.username.isEmpty ? '—' : user.username,
                        style: TextStyle(fontSize: 16),
                      ),
                      if (!user.canChangeUsername && nextChangeAt != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.l10n.nextUsernameChange(
                              DateFormat.yMMMd().format(nextChangeAt),
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Gender dropdown
                DropdownButtonFormField<Gender>(
                  isExpanded: true,
                  icon: const Icon(
                    Iconsax.arrow_down_1_copy,
                    size: 16,
                    color: AppColors.iconSecondary,
                  ),
                  style: TextStyle(
                    fontFamily: context.appFontScheme.bodyFontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                  initialValue:
                      _selectedGender != null &&
                          _selectedGender != Gender.GENDER_UNSPECIFIED
                      ? _selectedGender
                      : null,
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: context.l10n.gender,
                    prefixIcon: const Icon(Iconsax.user_copy),
                  ),
                  items:
                      const [
                            Gender.GENDER_MALE,
                            Gender.GENDER_FEMALE,
                            Gender.GENDER_OTHER,
                          ]
                          .map(
                            (g) => DropdownMenuItem<Gender>(
                              value: g,
                              child: Text(
                                _genderLabel(context, g),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                  onChanged: (v) {
                    FocusScope.of(context).unfocus();
                    setState(() => _selectedGender = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                // Date of birth
                InputDecorator(
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: context.l10n.dateOfBirth,
                    prefixIcon: const Icon(Iconsax.calendar_copy),
                  ),
                  child: VihiPressable(
                    onTap: () async {
                      final adultCutoff = AgePolicy.adultCutoff();
                      final initialDate =
                          _dateOfBirth != null &&
                              !AgePolicy.dateOnly(
                                _dateOfBirth!,
                              ).isAfter(adultCutoff)
                          ? _dateOfBirth!
                          : adultCutoff;
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: initialDate,
                        firstDate: DateTime(1900),
                        lastDate: adultCutoff,
                      );
                      if (picked != null) {
                        setState(() => _dateOfBirth = picked);
                      }
                    },
                    child: Text(
                      _dateOfBirth != null
                          ? DateFormat.yMMMd().format(_dateOfBirth!)
                          : '—',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                if (!_isDateOfBirthEligible) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.minimumAgeRequirement,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '$_bioRemaining/$_bioMaxLength',
                    style: TextStyle(
                      fontFamily: context.appFontScheme.bodyFontFamily,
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
                  buildCounter:
                      (
                        context, {
                        required currentLength,
                        required isFocused,
                        required maxLength,
                      }) => const SizedBox.shrink(),
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: context.l10n.bioAbout,
                    alignLabelWithHint: true,
                    prefixIcon: const Icon(Iconsax.info_circle_copy),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const SizedBox(height: AppSpacing.xl * 2),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pagePaddingHorizontal,
            0,
            AppSpacing.pagePaddingHorizontal,
            8 + MediaQuery.of(context).padding.bottom,
          ),
          child: SizedBox(
            height: 54,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : () => context.pop(),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: const Color(0xFFCED4DA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(1000),
                      ),
                    ),
                    child: Text(
                      context.l10n.cancel,
                      style: TextStyle(
                        fontFamily: context.appFontScheme.headingFontFamily,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            context.l10n.save,
                            style: TextStyle(
                              fontFamily:
                                  context.appFontScheme.headingFontFamily,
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
    );
  }
}

class _EditProfileSkeleton extends StatelessWidget {
  const _EditProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        children: const [
          Center(child: VihiSkeletonAvatar(size: 96)),
          SizedBox(height: 28),
          VihiSkeletonLine(width: 92, height: 13),
          SizedBox(height: 10),
          VihiSkeleton(
            height: 54,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          SizedBox(height: 18),
          VihiSkeletonLine(width: 92, height: 13),
          SizedBox(height: 10),
          VihiSkeleton(
            height: 54,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          SizedBox(height: 18),
          VihiSkeletonLine(width: 72, height: 13),
          SizedBox(height: 10),
          VihiSkeleton(
            height: 104,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          SizedBox(height: 24),
          VihiSkeleton(
            height: 48,
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
        ],
      ),
    );
  }
}
