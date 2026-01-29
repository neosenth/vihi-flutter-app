import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../core/router/app_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/persistent_bottom_nav_bar.dart';
import '../providers/user_search_provider.dart';

class UserSearchScreen extends ConsumerStatefulWidget {
  const UserSearchScreen({super.key});

  @override
  ConsumerState<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends ConsumerState<UserSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      ref.read(userSearchProvider.notifier).search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(userSearchProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.feed),
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.backgroundSecondary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            autofocus: true,
            onChanged: _onQueryChanged,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: context.l10n.search,
              hintStyle: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.textSecondary,
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(userSearchProvider.notifier).search('');
                        setState(() {});
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
            ),
          ),
        ),
      ),
      body: _buildBody(searchState),
      // Bottom Navigation Bar
      bottomNavigationBar: const PersistentBottomNavBar(
        currentIndex: 1, // Search is index 1
      ),
    );
  }

  Widget _buildBody(UserSearchState searchState) {
    // Loading state
    if (searchState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    // Initial state - not searched yet
    if (!searchState.hasSearched && searchState.results.isEmpty) {
      return const Center(
        child: Text(
          'Search for users',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    // Error state
    if (searchState.error != null && searchState.results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            searchState.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    // No results
    if (searchState.results.isEmpty) {
      return const Center(
        child: Text(
          'No users found',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    // Results list - Instagram style
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: searchState.results.length,
      itemBuilder: (context, index) {
        final user = searchState.results[index];
        final isFollowing = searchState.followingIds.contains(user.id);
        final isLoading = searchState.followLoadingIds.contains(user.id);

        return _UserTile(
          user: user,
          isFollowing: isFollowing,
          isLoading: isLoading,
          onFollowTap: () {
            ref.read(userSearchProvider.notifier).toggleFollow(user);
          },
        );
      },
    );
  }
}

/// Instagram-style user tile
class _UserTile extends StatelessWidget {
  final User user;
  final bool isFollowing;
  final bool isLoading;
  final VoidCallback onFollowTap;

  const _UserTile({
    required this.user,
    required this.isFollowing,
    required this.isLoading,
    required this.onFollowTap,
  });

  @override
  Widget build(BuildContext context) {
    final username = user.username;
    final fullName = [user.firstName, user.lastName]
        .where((s) => s.isNotEmpty)
        .join(' ');

    return InkWell(
      onTap: () {
        // TODO: Navigate to user profile
        context.push(AppRoutes.profileViewer);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.person,
                size: 28,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            // Username and name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Username (bold) - always show
                  Text(
                    username.isNotEmpty ? username : 'user',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Full name (gray)
                  if (fullName.isNotEmpty)
                    Text(
                      fullName,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Follow button
            SizedBox(
              height: 32,
              child: isLoading
                  ? const SizedBox(
                      width: 32,
                      height: 32,
                      child: Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : TextButton(
                      onPressed: onFollowTap,
                      style: TextButton.styleFrom(
                        backgroundColor: isFollowing
                            ? AppColors.backgroundSecondary
                            : AppColors.primary,
                        foregroundColor: isFollowing
                            ? AppColors.textPrimary
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: isFollowing
                              ? const BorderSide(color: AppColors.border)
                              : BorderSide.none,
                        ),
                      ),
                      child: Text(
                        isFollowing
                            ? context.l10n.following
                            : context.l10n.follow,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

