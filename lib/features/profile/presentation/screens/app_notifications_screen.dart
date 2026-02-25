import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';

/// Design colors for Notifications screen (Figma)
class _NotificationColors {
  static const Color appBarTitle = Color(0xFF494D4F); // 73, 69, 79
  static const Color primaryText = Color(0xFF1E1E1E); // 30, 30, 30
  static const Color subtitle = Color(0xFF757575); // 117, 117, 117
  static const Color sectionHeader = Color(0xFF6F7680); // 111, 118, 128
  static const Color disabledText = Color(0xFFADB5BD); // 173, 181, 189
  static const Color divider = Color(0xFFE9ECEF);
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

  // Individual toggles (only effective when pauseAll is false)
  bool _newJobPostings = true;
  bool _bidStatusUpdates = true;
  bool _directMessages = true;
  bool _comments = true;
  bool _mentions = true;
  bool _personalizedOffers = true;
  bool _newsletter = true;

  bool _getEffectiveValue(bool value) => _pauseAll ? false : value;
  Color _itemTextColor(bool value) => _getEffectiveValue(value)
      ? _NotificationColors.primaryText
      : _NotificationColors.disabledText;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: _NotificationColors.appBarTitle,
          ),
          onPressed: () => context.go(AppRoutes.settings),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: _NotificationColors.appBarTitle,
            fontFamily: 'Poppins',
            fontSize: 18,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              // Pause all
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pause all',
                          style: TextStyle(
                            color: _NotificationColors.primaryText,
                            fontFamily: 'Nunito Sans',
                            fontSize: 18,
                            fontWeight: FontWeight.normal,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 0),
                        const Text(
                          'Temporarily pause all notifications',
                          style: TextStyle(
                            color: _NotificationColors.subtitle,
                            fontFamily: 'Nunito Sans',
                            fontSize: 16,
                            fontWeight: FontWeight.normal,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Switch(
                    value: _pauseAll,
                    onChanged: (v) => setState(() => _pauseAll = v),
                    activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
                    activeThumbColor: AppColors.primary,
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // SYSTEM ALERTS
              _sectionHeader('SYSTEM ALERTS'),
              const SizedBox(height: 12),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),
              const SizedBox(height: 8),
              _notificationRow(
                'New Job Postings',
                _newJobPostings,
                (v) => setState(() => _newJobPostings = v),
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),
              _notificationRow(
                'Bid Status Updates',
                _bidStatusUpdates,
                (v) => setState(() => _bidStatusUpdates = v),
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),

              const SizedBox(height: 32),

              // MESSAGES
              _sectionHeader('MESSAGES'),
              const SizedBox(height: 12),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),
              const SizedBox(height: 8),
              _notificationRow(
                'Direct Messages',
                _directMessages,
                (v) => setState(() => _directMessages = v),
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),
              _notificationRow(
                'Comments',
                _comments,
                (v) => setState(() => _comments = v),
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),
              _notificationRow(
                'Mentions',
                _mentions,
                (v) => setState(() => _mentions = v),
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),

              const SizedBox(height: 32),

              // PROMOTIONS
              _sectionHeader('PROMOTIONS'),
              const SizedBox(height: 12),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),
              const SizedBox(height: 8),
              _notificationRow(
                'Personalized offers',
                _personalizedOffers,
                (v) => setState(() => _personalizedOffers = v),
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),
              _notificationRow(
                'Newsletter',
                _newsletter,
                (v) => setState(() => _newsletter = v),
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: _NotificationColors.divider,
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _NotificationColors.sectionHeader,
        fontFamily: 'Nunito Sans',
        fontSize: 12,
        fontWeight: FontWeight.normal,
        height: 1.5,
      ),
    );
  }

  Widget _notificationRow(
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    final effective = _getEffectiveValue(value);
    final disabled = _pauseAll;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: _itemTextColor(value),
                fontFamily: 'Nunito Sans',
                fontSize: 18,
                fontWeight: FontWeight.normal,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: effective,
            onChanged: disabled ? null : (v) => onChanged(v),
            activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
