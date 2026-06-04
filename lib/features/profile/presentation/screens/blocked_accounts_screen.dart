import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../data/repositories/profile_repository.dart';
import '../providers/current_user_profile_provider.dart';
import '../providers/followers_following_provider.dart';

class BlockedAccountEntry {
  final String id;
  final String name;
  final String username;
  final String? avatarUrl;

  BlockedAccountEntry({
    required this.id,
    required this.name,
    required this.username,
    this.avatarUrl,
  });
}

class BlockedAccountsScreen extends ConsumerStatefulWidget {
  const BlockedAccountsScreen({super.key});

  @override
  ConsumerState<BlockedAccountsScreen> createState() =>
      _BlockedAccountsScreenState();
}

class _BlockedAccountsScreenState extends ConsumerState<BlockedAccountsScreen> {
  static const Color _orangeAccent = Color(0xFFF16D34);
  static const Color _appBarTitle = Color(0xFF49454F);
  static const Color _cardText = Color(0xFF212529);
  static const Color _dividerColor = Color(0xFFE9ECEF);

  List<BlockedAccountEntry> _blocked = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
  }

  Future<void> _loadBlockedUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.getBlockedUsers();
    if (!mounted) return;
    if (!result.isSuccess || result.data == null) {
      setState(() {
        _isLoading = false;
        _error = result.error ?? 'Failed to load blocked users';
        _blocked = [];
      });
      return;
    }
    final users = result.data!.blockedUsers;
    setState(() {
      _isLoading = false;
      _blocked = users
          .map(
            (u) => BlockedAccountEntry(
              id: u.id,
              name:
                  [
                    u.firstName,
                    u.lastName,
                  ].where((s) => s.isNotEmpty).join(' ').trim().isNotEmpty
                  ? [
                      u.firstName,
                      u.lastName,
                    ].where((s) => s.isNotEmpty).join(' ').trim()
                  : (u.username.isNotEmpty ? u.username : 'User'),
              username: u.username.isNotEmpty ? '@${u.username}' : '',
              avatarUrl: u.avatarUrl.isNotEmpty ? u.avatarUrl : null,
            ),
          )
          .toList();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.blockedAccounts,
          style: TextStyle(
            fontSize: 18,
            fontFamily: context.appFontScheme.headingFontFamily,
            fontWeight: FontWeight.w500,
            color: _appBarTitle,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isLoading)
              Expanded(
                child: VihiSkeletonGroup(
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: 6,
                    itemBuilder: (context, index) =>
                        const VihiSkeletonUserRow(),
                  ),
                ),
              )
            else if (_error != null)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
            else if (_blocked.isEmpty)
              Expanded(
                child: Center(
                  child: VihiEmptyState(
                    title: context.l10n.noBlockedAccounts,
                    message: context.l10n.noBlockedAccountsMessage,
                    icon: Iconsax.user_copy,
                  ),
                ),
              )
            else
              // Blocked accounts list with dividers between rows
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.pagePaddingHorizontal,
                    right: AppSpacing.pagePaddingHorizontal,
                    bottom: AppSpacing.xl,
                  ),
                  itemCount: _blocked.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, thickness: 1, color: _dividerColor),
                  itemBuilder: (context, index) {
                    final entry = _blocked[index];
                    return _BlockedAccountCard(
                      entry: entry,
                      orangeAccent: _orangeAccent,
                      cardText: _cardText,
                      onUnblock: () async {
                        final repo = ref.read(profileRepositoryProvider);
                        final result = await repo.unblockUser(entry.id);
                        if (!mounted || !context.mounted) return;
                        if (result.isSuccess) {
                          setState(() {
                            _blocked.removeWhere((e) => e.id == entry.id);
                          });
                          final currentUserAsync = ref.read(
                            currentUserProfileProvider,
                          );
                          final currentUserId =
                              currentUserAsync.value?.id ?? '';
                          if (currentUserId.isNotEmpty) {
                            final cache = ref.read(
                              sqliteApiCacheServiceProvider,
                            );
                            await invalidateFollowersFollowingListCaches(
                              cache: cache,
                              currentViewerId: currentUserId,
                            );
                            ref.invalidate(followersProvider(currentUserId));
                            ref.invalidate(followingProvider(currentUserId));
                          }
                          if (!mounted || !context.mounted) return;
                          ref.invalidate(currentUserProfileProvider);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.l10n.unblock)),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                result.error ?? 'Failed to unblock user',
                              ),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BlockedAccountCard extends StatelessWidget {
  final BlockedAccountEntry entry;
  final Color orangeAccent;
  final Color cardText;
  final VoidCallback onUnblock;

  const _BlockedAccountCard({
    required this.entry,
    required this.orangeAccent,
    required this.cardText,
    required this.onUnblock,
  });

  @override
  Widget build(BuildContext context) {
    final safeAvatarUrl = SafeUrl.sanitizeNetworkUrl(entry.avatarUrl);
    // Row height ~80px to match design (380 x 80)
    return Container(
      height: 80,
      width: double.infinity,
      decoration: const BoxDecoration(color: Colors.white),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
      child: Row(
        children: [
          // Avatar 60x60 circular
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: AppColors.backgroundSecondary,
            ),
            child: safeAvatarUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: VihiImage(url: safeAvatarUrl, fit: BoxFit.cover),
                  )
                : Icon(
                    Iconsax.user_copy,
                    size: 32,
                    color: AppColors.textTertiary,
                  ),
          ),
          const SizedBox(width: 10),
          // Name & username column - minimal spacing between name and username
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    color: cardText,
                    fontFamily: context.appFontScheme.headingFontFamily,
                    fontSize: 18,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.username,
                  style: TextStyle(
                    color: cardText,
                    fontFamily: context.appFontScheme.bodyFontFamily,
                    fontSize: 16,
                    letterSpacing: 0,
                    fontWeight: FontWeight.normal,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Unblock button: pill-shaped, ~110–120px wide, ~45–50px tall
          GestureDetector(
            onTap: onUnblock,
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(255, 255, 255, 1),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color.fromRGBO(241, 109, 52, 1),
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                context.l10n.unblock,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color.fromRGBO(241, 109, 52, 1),
                  fontFamily: context.appFontScheme.bodyFontFamily,
                  fontSize: 16,
                  letterSpacing: 0,
                  fontWeight: FontWeight.normal,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
