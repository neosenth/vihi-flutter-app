import 'dart:async';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../shared/widgets/posting_dialog.dart';
import '../../../../shared/widgets/permission/permission_flow.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../create_post/presentation/providers/video_post_provider.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Timer? _notificationPromptTimer;
  bool _notificationPromptScheduled = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scheduleNotificationPermissionPrompt();
  }

  void _scheduleNotificationPermissionPrompt() {
    if (_notificationPromptScheduled) return;
    _notificationPromptScheduled = true;
    _notificationPromptTimer = Timer(const Duration(seconds: 4), () {
      _notificationPromptTimer?.cancel();
      _notificationPromptTimer = null;
      if (!mounted) return;
      final ctx = context;
      PermissionService.requestPermission(
        ctx,
        kind: PermissionKind.notification,
        onGranted: () {},
        onDenied: () {},
      );
    });
  }

  @override
  void dispose() {
    _notificationPromptTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(videoPostProvider);
    final authState = ref.watch(authStateProvider).value;

    // Show success/error snackbars
    ref.listen(videoPostProvider, (previous, next) {
      if (previous?.isUploading == true && next.isUploading == false) {
        if (next.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.postUploadedSuccess),
              backgroundColor: Colors.green,
            ),
          );
          // Reset provider after success so snackbar doesn't repeat
          ref.read(videoPostProvider.notifier).reset();
        } else if (next.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
          );
          // Reset provider after error
          ref.read(videoPostProvider.notifier).reset();
        }
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Feed Content (Placeholder for now)
          _buildFeedContent(context),

          // Upload Overlay
          if (uploadState.isUploading || uploadState.isProcessing)
            Container(
              color: Colors.black54,
              child: Center(
                child: PostingDialog(username: authState?.username ?? 'user'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeedContent(BuildContext context) {
    return Stack(
      children: [
        // Video placeholder
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.brown.shade300, Colors.brown.shade600],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Iconsax.play_circle_copy,
                  size: 80,
                  color: Colors.white54,
                ),
                const SizedBox(height: 16),
                Text(
                  context.l10n.videoFeedComingSoon,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.connectBackendToLoadVideos,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),

        // Top tabs (Following / Jobs)
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                tabs: [
                  Tab(text: context.l10n.feedFollowing),
                  Tab(text: context.l10n.feedJobs),
                ],
              ),
            ),
          ),
        ),

        // Message Icon (Top Right)
        Positioned(
          top: MediaQuery.of(context).padding.top + 20,
          right: 8,
          child: GestureDetector(
            onTap: () {
              // Navigate to inbox
              context.push(AppRoutes.inbox);
            },
            child: Container(
              height: 40,
              width: 40,
              alignment: Alignment.center,
              child: const Icon(
                Iconsax.message_copy,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),

        // Right side actions
        Positioned(
          right: 16,
          bottom: 100,
          child: Column(
            children: [
              _ActionButton(icon: Iconsax.heart_copy, label: '1.2M', onTap: () {}),
              const SizedBox(height: 16),
              _ActionButton(icon: Iconsax.message_copy, label: '5.4K', onTap: () {}),
              const SizedBox(height: 16),
              _ActionButton(icon: Iconsax.share_copy, label: '1.1K', onTap: () {}),
            ],
          ),
        ),

        // Bottom user info and bid button
        Positioned(
          left: 16,
          right: 16,
          bottom: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSecondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '@username',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'This is an ultra smooth UI in action! #uidesign #smooth #modern',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              const SizedBox(height: 12),
              // Bid button
              Container(
                width: double.infinity,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                ),
                child: Center(
                  child: Text(
                    context.l10n.bid,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
