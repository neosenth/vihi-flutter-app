import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../notifications/presentation/providers/notification_permission_provider.dart';
import '../../data/repositories/profile_repository.dart';

extension _L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

class AppNotificationsScreen extends ConsumerStatefulWidget {
  const AppNotificationsScreen({super.key});

  @override
  ConsumerState<AppNotificationsScreen> createState() =>
      _AppNotificationsScreenState();
}

class _AppNotificationsScreenState extends ConsumerState<AppNotificationsScreen>
    with WidgetsBindingObserver {
  bool _pauseAll = false;

  bool? _newGigPostings;
  bool? _quoteStatusUpdates;

  bool? _likes;
  bool? _follows;
  bool? _directMessages;
  bool? _comments;
  bool? _mentions;
  bool? _replies;
  bool? _videoUpdates;

  bool? _personalizedOffers;
  bool? _newsletter;

  bool _loadingPrefs = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadNotificationPreferences();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationPermissionStatusProvider);
    }
  }

  Future<void> _loadNotificationPreferences() async {
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.getNotificationPreferences();

    if (!mounted) return;

    if (!result.isSuccess) {
      setState(() {
        _loadingPrefs = false;
        _loadError = result.error ?? 'Failed to load preferences';
      });
      return;
    }

    final prefs = result.data!;
    setState(() {
      _loadingPrefs = false;
      _loadError = null;
      _pauseAll = prefs.pauseAll;
      _newGigPostings = prefs.newGigPostings;
      _quoteStatusUpdates = prefs.quoteStatusUpdates;
      _likes = prefs.likes;
      _follows = prefs.follows;
      _directMessages = prefs.directMessages;
      _comments = prefs.comments;
      _mentions = prefs.mentions;
      _replies = prefs.replies;
      _videoUpdates = prefs.videoUpdates;
      _personalizedOffers = prefs.personalizedOffers;
      _newsletter = prefs.newsletter;
    });
  }

  Future<void> _saveNotificationPreferences() async {
    final repo = ref.read(profileRepositoryProvider);
    final prefs = NotificationPreferences(
      pauseAll: _pauseAll,
      newGigPostings: _newGigPostings ?? true,
      quoteStatusUpdates: _quoteStatusUpdates ?? true,
      likes: _likes ?? true,
      follows: _follows ?? true,
      directMessages: _directMessages ?? true,
      comments: _comments ?? true,
      mentions: _mentions ?? true,
      replies: _replies ?? true,
      videoUpdates: _videoUpdates ?? true,
      personalizedOffers: _personalizedOffers ?? false,
      newsletter: _newsletter ?? false,
    );

    final result = await repo.updateNotificationPreferences(prefs);
    if (!mounted || result.isSuccess) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(result.error ?? 'Failed to update preferences')),
      );
    }
  }

  Future<void> _updatePreference(
    VoidCallback update, {
    bool enablesPush = false,
  }) async {
    if (enablesPush) {
      final allowed = await _ensureSystemNotificationPermission();
      if (!allowed || !mounted) return;
    }
    setState(update);
    await _saveNotificationPreferences();
  }

  Future<bool> _ensureSystemNotificationPermission() async {
    final status = await ref.read(notificationPermissionStatusProvider.future);
    if (status.hasAccess) return true;
    if (!mounted) return false;

    final outcome = await ref
        .read(notificationPermissionRequesterProvider)
        .call(
          context,
          deniedRationale: PermissionService.defaultDeniedRationale(
            context,
            AppPermissionKind.notification,
          ),
        );
    ref.invalidate(notificationPermissionStatusProvider);
    if (!mounted) return false;

    final granted = outcome == PermissionRequestOutcome.granted;
    if (!granted && outcome != PermissionRequestOutcome.openedSettings) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.notificationPermissionStillOff)),
      );
    }
    return granted;
  }

  Future<void> _enableSystemNotifications() async {
    await _ensureSystemNotificationPermission();
    if (mounted) {
      ref.invalidate(notificationPermissionStatusProvider);
    }
  }

  Widget _buildSystemNotificationBanner(
    AppLocalizations l10n,
    PermissionAccessStatus status,
  ) {
    final blocked = status.isBlocked;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(7),
                child: const Icon(
                  Iconsax.notification_copy,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.notificationsDisabled,
                      style: TextStyle(
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      blocked
                          ? l10n.notificationsDisabledMessage
                          : l10n.permissionNotificationPrimerMessage,
                      style: TextStyle(
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          VihiButton(
            text: blocked
                ? l10n.openSettings
                : '${l10n.allow} ${l10n.notificationPermission}',
            icon: Iconsax.notification_copy,
            onPressed: () => unawaited(_enableSystemNotifications()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final notificationStatus = ref.watch(notificationPermissionStatusProvider);

    if (_loadingPrefs) {
      return const Scaffold(
        backgroundColor: AppColors.backgroundSecondary,
        body: _NotificationSettingsSkeleton(),
      );
    }

    if (_loadError != null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundSecondary,
        body: Center(
          child: Text(
            _loadError!,
            style: TextStyle(
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.iconPrimary,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        centerTitle: true,
        title: Text(
          l10n.notificationsTitle, // e.g. "Notifications"
          style: TextStyle(
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (notificationStatus.value case final status?
                  when !status.hasAccess) ...[
                _buildSystemNotificationBanner(l10n, status),
                SizedBox(height: AppSpacing.md),
              ],
              _buildPauseAllCard(theme, l10n),
              SizedBox(height: AppSpacing.md),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  l10n.notificationsPushOnlyInfo,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.notificationsSystemAlerts),
              SizedBox(height: AppSpacing.sm),
              _buildCard(
                children: [
                  _NotificationRow(
                    title: l10n.notificationsNewGigPostings,
                    value: _newGigPostings ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _newGigPostings = v;
                            }, enablesPush: v),
                          ),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsQuoteStatusUpdates,
                    value: _quoteStatusUpdates ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _quoteStatusUpdates = v;
                            }, enablesPush: v),
                          ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.notificationsSocialSection),
              SizedBox(height: AppSpacing.sm),
              _buildCard(
                children: [
                  _NotificationRow(
                    title: l10n.notificationsLikes,
                    value: _likes ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _likes = v;
                            }, enablesPush: v),
                          ),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsComments,
                    value: _comments ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _comments = v;
                            }, enablesPush: v),
                          ),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsMentions,
                    value: _mentions ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _mentions = v;
                            }, enablesPush: v),
                          ),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsReplies,
                    value: _replies ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _replies = v;
                            }, enablesPush: v),
                          ),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsFollows,
                    value: _follows ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _follows = v;
                            }, enablesPush: v),
                          ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.notificationsMessagesSection),
              SizedBox(height: AppSpacing.sm),
              _buildCard(
                children: [
                  _NotificationRow(
                    title: l10n.notificationsDirectMessages,
                    value: _directMessages ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _directMessages = v;
                            }, enablesPush: v),
                          ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.notificationsVideoSection),
              SizedBox(height: AppSpacing.sm),
              _buildCard(
                children: [
                  _NotificationRow(
                    title: l10n.notificationsVideoUpdates,
                    value: _videoUpdates ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _videoUpdates = v;
                            }, enablesPush: v),
                          ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.notificationsPromotionSection),
              SizedBox(height: AppSpacing.sm),
              _buildCard(
                children: [
                  _NotificationRow(
                    title: l10n.notificationsPersonalizedOffers,
                    value: _personalizedOffers ?? false,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _personalizedOffers = v;
                            }, enablesPush: v),
                          ),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsNewsletter,
                    value: _newsletter ?? false,
                    onChanged: _pauseAll
                        ? null
                        : (v) => unawaited(
                            _updatePreference(() {
                              _newsletter = v;
                            }, enablesPush: v),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPauseAllCard(ThemeData theme, AppLocalizations l10n) {
    return _buildCard(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3ED),
                borderRadius: BorderRadius.circular(28),
              ),
              padding: const EdgeInsets.all(6),
              child: const Icon(
                Iconsax.notification_copy,
                size: 18,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.notificationsPauseAllTitle, // "Pause all"
                    style: TextStyle(
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF212529),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    l10n.notificationsPauseAllSubtitle,
                    style: TextStyle(
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ),
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: _pauseAll,
                onChanged: (v) {
                  unawaited(
                    _updatePreference(() => _pauseAll = v, enablesPush: !v),
                  );
                },
                activeThumbColor: AppColors.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCard({required List<Widget> children, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _NotificationSettingsSkeleton extends StatelessWidget {
  const _NotificationSettingsSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: VihiSkeletonGroup(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          children: [
            const VihiSkeletonLine(width: 180, height: 20),
            const SizedBox(height: 18),
            for (var i = 0; i < 8; i++) ...[
              const VihiSkeletonCard(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    VihiSkeleton(width: 38, height: 38, shape: BoxShape.circle),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VihiSkeletonLine(widthFactor: 0.62, height: 14),
                          SizedBox(height: 7),
                          VihiSkeletonLine(widthFactor: 0.44, height: 12),
                        ],
                      ),
                    ),
                    SizedBox(width: 12),
                    VihiSkeleton(
                      width: 48,
                      height: 28,
                      borderRadius: BorderRadius.all(Radius.circular(999)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 0),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF49454F),
        ),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Divider(color: Color(0xFFCAC4D0), thickness: 1, height: 1),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final disabled = onChanged == null;

    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3ED),
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.all(3),
            child: const Icon(
              Iconsax.notification_copy,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: disabled
                    ? AppColors.textSecondary
                    : const Color(0xFF1F2121),
              ),
            ),
          ),
          Transform.scale(
            scale: 0.85,
            child: Switch(
              value: value && !disabled,
              onChanged: disabled ? null : onChanged,
              activeThumbColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
