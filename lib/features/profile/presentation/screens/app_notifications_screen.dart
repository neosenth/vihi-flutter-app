import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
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

class _AppNotificationsScreenState
    extends ConsumerState<AppNotificationsScreen> {
  bool _pauseAll = false;

  bool? _newJobPostings;
  bool? _bidStatusUpdates;

  bool? _directMessages;
  bool? _comments;
  bool? _mentions;

  bool? _personalizedOffers;
  bool? _newsletter;

  bool _loadingPrefs = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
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
      _newJobPostings = prefs.newJobPostings;
      _bidStatusUpdates = prefs.bidStatusUpdates;
      _directMessages = prefs.directMessages;
      _comments = prefs.comments;
      _mentions = prefs.mentions;
      _personalizedOffers = prefs.personalizedOffers;
      _newsletter = prefs.newsletter;
    });
  }

  Future<void> _saveNotificationPreferences() async {
    final repo = ref.read(profileRepositoryProvider);
    final prefs = NotificationPreferences(
      newJobPostings: _newJobPostings ?? true,
      bidStatusUpdates: _bidStatusUpdates ?? true,
      directMessages: _directMessages ?? true,
      comments: _comments ?? true,
      mentions: _mentions ?? true,
      personalizedOffers: _personalizedOffers ?? true,
      newsletter: _newsletter ?? true,
    );

    final result = await repo.updateNotificationPreferences(prefs);
    if (!mounted || result.isSuccess) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result.error ?? 'Failed to update preferences',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    if (_loadingPrefs) {
      return const Scaffold(
        backgroundColor: AppColors.backgroundSecondary,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_loadError != null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundSecondary,
        body: Center(
          child: Text(
            _loadError!,
            style: const TextStyle(
              fontFamily: 'Nunito Sans',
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
          style: const TextStyle(
            fontFamily: 'Nunito Sans',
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
              _buildPauseAllCard(theme, l10n),
              SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: l10n.notificationsSystemAlerts),
              SizedBox(height: AppSpacing.sm),
              _buildCard(
                children: [
                  _NotificationRow(
                    title: l10n.notificationsNewJobPostings,
                    value: _newJobPostings ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => setState(() {
                              _newJobPostings = v;
                              _saveNotificationPreferences();
                            }),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsBidStatusUpdates,
                    value: _bidStatusUpdates ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => setState(() {
                              _bidStatusUpdates = v;
                              _saveNotificationPreferences();
                            }),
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
                        : (v) => setState(() {
                              _directMessages = v;
                              _saveNotificationPreferences();
                            }),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsComments,
                    value: _comments ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => setState(() {
                              _comments = v;
                              _saveNotificationPreferences();
                            }),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsMentions,
                    value: _mentions ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => setState(() {
                              _mentions = v;
                              _saveNotificationPreferences();
                            }),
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
                    value: _personalizedOffers ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => setState(() {
                              _personalizedOffers = v;
                              _saveNotificationPreferences();
                            }),
                  ),
                  const _SectionDivider(),
                  _NotificationRow(
                    title: l10n.notificationsNewsletter,
                    value: _newsletter ?? true,
                    onChanged: _pauseAll
                        ? null
                        : (v) => setState(() {
                              _newsletter = v;
                              _saveNotificationPreferences();
                            }),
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
                    style: const TextStyle(
                      fontFamily: 'Nunito Sans',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF212529),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    l10n.notificationsPauseAllSubtitle,
                    style: const TextStyle(
                      fontFamily: 'Nunito Sans',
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
                  setState(() => _pauseAll = v);
                },
                activeColor: AppColors.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCard({
    required List<Widget> children,
    EdgeInsets? padding,
  }) {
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
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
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
      padding:
          EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 0),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Nunito Sans',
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
      child: Divider(
        color: Color(0xFFCAC4D0),
        thickness: 1,
        height: 1,
      ),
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
                fontFamily: 'Nunito Sans',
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
              activeColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}