import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';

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

class BlockedAccountsScreen extends StatefulWidget {
  const BlockedAccountsScreen({super.key});

  @override
  State<BlockedAccountsScreen> createState() => _BlockedAccountsScreenState();
}

class _BlockedAccountsScreenState extends State<BlockedAccountsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  static const Color _orangeAccent = Color(0xFFF16D34);
  static const Color _appBarTitle = Color(0xFF49454F);
  static const Color _searchBg = Color.fromRGBO(248, 249, 250, 1);
  static const Color _searchPlaceholder = Color.fromRGBO(108, 117, 125, 1);
  static const Color _searchClearIcon = Color.fromRGBO(153, 153, 153, 1);
  static const Color _cardText = Color(0xFF212529);
  static const Color _dividerColor = Color(0xFFE9ECEF);

  final List<BlockedAccountEntry> _blocked = [
    BlockedAccountEntry(id: '1', name: 'Monica Roy', username: '@monica_roy'),
    BlockedAccountEntry(id: '2', name: 'Charu Goyal', username: '@charu_g20'),
    BlockedAccountEntry(id: '3', name: 'Yug Tiwari', username: '@yugtiwari12'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy, color: Colors.black),
          onPressed: () => context.push(AppRoutes.settings),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.blockedAccounts,
          style: const TextStyle(
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            color: _appBarTitle,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search bar - SidebarsearchfieldWidget: height 48, radius 100, padding 11
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
                vertical: AppSpacing.md,
              ),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: _searchBg,
                  borderRadius: BorderRadius.circular(100),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 11,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.search_normal_copy,
                      size: 20,
                      color: _searchPlaceholder,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        decoration: InputDecoration(
                          hintText: context.l10n.search,
                          hintStyle: TextStyle(
                            color: _searchPlaceholder,
                            fontFamily: 'Nunito Sans',
                            fontSize: 16,
                            letterSpacing: 0,
                            fontWeight: FontWeight.normal,
                            height: 1.5,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                        style: TextStyle(
                          fontFamily: 'Nunito Sans',
                          fontSize: 16,
                          color: _cardText,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _searchController.clear(),
                      child: Icon(
                        Iconsax.close_circle_copy,
                        size: 20,
                        color: _searchClearIcon,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                    onUnblock: () {
                      setState(() {
                        _blocked.removeWhere((e) => e.id == entry.id);
                      });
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
                    child: CachedNetworkImage(
                      imageUrl: safeAvatarUrl,
                      cacheKey: mediaCacheKey(safeAvatarUrl),
                      cacheManager: AppMediaCacheManager.instance,
                      fit: BoxFit.cover,
                    ),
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
                    fontFamily: 'Poppins',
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
                    fontFamily: 'Nunito Sans',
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
                  fontFamily: 'Nunito Sans',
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
