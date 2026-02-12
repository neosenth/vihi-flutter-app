import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';
import '../../domain/entities/discover_result_item.dart';
import '../../domain/entities/user_search_result.dart';
import '../../domain/entities/video_search_result.dart';
import '../../domain/entities/hashtag_search_result.dart';
import '../providers/user_search_provider.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _searchDebounce;
  Timer? _autocompleteDebounce;

  static const _searchDebounceMs = 400;
  static const _autocompleteDebounceMs = 250;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _autocompleteDebounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _searchDebounce?.cancel();
    _autocompleteDebounce?.cancel();
    final notifier = ref.read(userSearchProvider.notifier);
    if (value.trim().length >= 2) {
      _autocompleteDebounce = Timer(
        const Duration(milliseconds: _autocompleteDebounceMs),
        () => notifier.fetchAutocomplete(value),
      );
    } else {
      notifier.clearSuggestions();
    }
    _searchDebounce = Timer(
      const Duration(milliseconds: _searchDebounceMs),
      () => notifier.search(value),
    );
  }

  void _onSuggestionTap(String suggestion) {
    _searchController.text = suggestion;
    ref.read(userSearchProvider.notifier).clearSuggestions();
    ref.read(userSearchProvider.notifier).search(suggestion);
    setState(() {});
  }

  void _onHashtagTap(HashtagSearchResult hashtag) {
    _searchController.text = '#${hashtag.name}';
    ref.read(userSearchProvider.notifier).clearSuggestions();
    ref.read(userSearchProvider.notifier).search('#${hashtag.name}');
    setState(() {});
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
          icon: const Icon(
            Iconsax.arrow_left_copy,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.go(AppRoutes.feed),
        ),
        title: Text(
          context.l10n.discover,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                autofocus: true,
                maxLength: 150,
                onChanged: _onQueryChanged,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: context.l10n.search,
                  hintStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                  ),
                  prefixIcon: const Icon(
                    Iconsax.search_normal_copy,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Iconsax.close_circle_copy,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(userSearchProvider.notifier)
                                .clearSuggestions();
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
          if (searchState.autocompleteSuggestions.isNotEmpty)
            _buildSuggestionsList(searchState.autocompleteSuggestions),
          if (searchState.autocompleteLoading &&
              searchState.autocompleteSuggestions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          Expanded(child: _buildBody(searchState)),
        ],
      ),
    );
  }

  Widget _buildSuggestionsList(List<String> suggestions) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final s = suggestions[index];
          return ListTile(
            leading: const Icon(
              Iconsax.search_normal_copy,
              size: 20,
              color: AppColors.textSecondary,
            ),
            title: Text(
              s,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
            onTap: () => _onSuggestionTap(s),
          );
        },
      ),
    );
  }

  Widget _buildBody(UserSearchState searchState) {
    if (searchState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (!searchState.hasSearched && searchState.results.isEmpty) {
      return const Center(
        child: Text(
          'Search for people, videos, and hashtags',
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
      );
    }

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

    if (searchState.results.isEmpty) {
      return const Center(
        child: Text(
          'No results found',
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: searchState.results.length,
      itemBuilder: (context, index) {
        final item = searchState.results[index];
        return switch (item) {
          DiscoverResultUser(:final user) => _UserTile(
            user: user,
            isFollowing: searchState.followingIds.contains(user.id),
            isLoading: searchState.followLoadingIds.contains(user.id),
            onFollowTap: () {
              ref.read(userSearchProvider.notifier).toggleFollow(user);
            },
          ),
          DiscoverResultVideo(:final video) => _VideoTile(
            video: video,
            onTap: () =>
                context.push(AppRoutes.viewProfileWithUser(video.userId)),
          ),
          DiscoverResultHashtag(:final hashtag) => _HashtagTile(
            hashtag: hashtag,
            onTap: () => _onHashtagTap(hashtag),
          ),
        };
      },
    );
  }
}

class _UserTile extends StatelessWidget {
  final UserSearchResult user;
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
    final fullName = [
      user.firstName,
      user.lastName,
    ].where((s) => s.isNotEmpty).join(' ');

    return InkWell(
      onTap: () => context.push(AppRoutes.viewProfileWithUser(user.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _buildAvatar(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username.isNotEmpty ? username : 'user',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (fullName.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      fullName,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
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

  Widget _buildAvatar() {
    final rawUrl = user.avatarUrl;
    final avatarUrl = rawUrl != null && rawUrl.isNotEmpty
        ? SafeUrl.sanitizeNetworkUrl(rawUrl)
        : null;
    if (avatarUrl != null) {
      return Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: CachedNetworkImage(
          imageUrl: avatarUrl,
          cacheKey: mediaCacheKey(avatarUrl),
          cacheManager: AppMediaCacheManager.instance,
          fit: BoxFit.cover,
          placeholder: (_, __) => const Icon(
            Iconsax.user_copy,
            size: 28,
            color: AppColors.textSecondary,
          ),
          errorWidget: (_, _, _) => const Icon(
            Iconsax.user_copy,
            size: 28,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: const Icon(
        Iconsax.user_copy,
        size: 28,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  final VideoSearchResult video;
  final VoidCallback onTap;

  const _VideoTile({required this.video, required this.onTap});

  static String _videoStatsLine(VideoSearchResult v) {
    final parts = <String>[
      '${v.viewCount} views',
      '${v.likeCount} likes',
    ];
    if (v.commentCount > 0) parts.add('${v.commentCount} comments');
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final description = video.description.length > 80
        ? '${video.description.substring(0, 80)}...'
        : video.description;

    final thumbUrl = SafeUrl.sanitizeNetworkUrl(video.thumbnailUrl);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: thumbUrl != null
                  ? CachedNetworkImage(
                      imageUrl: thumbUrl,
                      cacheKey: mediaCacheKey(thumbUrl),
                      cacheManager: AppMediaCacheManager.instance,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: (_, url) => Container(
                        width: 80,
                        height: 80,
                        color: AppColors.backgroundSecondary,
                        child: const Icon(
                          Iconsax.play_circle_copy,
                          color: AppColors.textSecondary,
                          size: 32,
                        ),
                      ),
                      errorWidget: (_, _, _) => Container(
                        width: 80,
                        height: 80,
                        color: AppColors.backgroundSecondary,
                        child: const Icon(
                          Iconsax.play_circle_copy,
                          color: AppColors.textSecondary,
                          size: 32,
                        ),
                      ),
                    )
                  : Container(
                      width: 80,
                      height: 80,
                      color: AppColors.backgroundSecondary,
                      child: const Icon(
                        Iconsax.play_circle_copy,
                        color: AppColors.textSecondary,
                        size: 32,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (description.isNotEmpty)
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 4),
                  if (video.creatorUsername.isNotEmpty)
                    Text(
                      video.creatorUsername,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    _videoStatsLine(video),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HashtagTile extends StatelessWidget {
  final HashtagSearchResult hashtag;
  final VoidCallback onTap;

  const _HashtagTile({required this.hashtag, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Iconsax.hashtag_copy,
                size: 24,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#${hashtag.name}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (hashtag.useCount > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${hashtag.useCount} uses',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
