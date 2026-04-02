import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_search_field.dart';
import '../../../chat/domain/presence_state.dart';
import '../../../chat/presentation/providers/presence_store.dart';
import '../../../presence/presentation/providers/global_presence_providers.dart';
import '../../../presence/presentation/widgets/presence_status_text.dart';
import '../../domain/entities/discover_result_item.dart';
import '../../domain/entities/user_search_result.dart';
import '../../domain/entities/content_search_result.dart';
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
  static const String _presenceScopeId = 'discover';
  List<String> _pendingPresenceUserIds = const <String>[];
  bool _presenceSyncScheduled = false;
  bool _presenceCallbacksEnabled = true;
  PresenceViewportDemandNotifier? _presenceViewportDemandNotifier;

  static const _searchDebounceMs = 400;
  static const _autocompleteDebounceMs = 250;

  @override
  void dispose() {
    _presenceCallbacksEnabled = false;
    _presenceViewportDemandNotifier = null;
    _pendingPresenceUserIds = const <String>[];
    _searchDebounce?.cancel();
    _autocompleteDebounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void activate() {
    super.activate();
    _presenceCallbacksEnabled = true;
  }

  @override
  void deactivate() {
    _presenceCallbacksEnabled = false;
    super.deactivate();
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

  void _schedulePresenceDemandSync(List<String> orderedUserIds) {
    if (!_presenceCallbacksEnabled) return;
    if (listEquals(_pendingPresenceUserIds, orderedUserIds)) return;
    _pendingPresenceUserIds = List<String>.unmodifiable(orderedUserIds);
    if (_presenceSyncScheduled) return;
    _presenceSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _presenceSyncScheduled = false;
      if (!mounted || !_presenceCallbacksEnabled) return;
      _presenceViewportDemandNotifier?.setOrderedUserIds(
        _pendingPresenceUserIds,
      );
    });
  }

  void _capturePresenceViewportDemandNotifier() {
    _presenceViewportDemandNotifier = ref.read(
      presenceViewportDemandProvider(_presenceScopeId).notifier,
    );
  }

  void _setPresenceIndexVisible(int index, bool isVisible) {
    if (!_presenceCallbacksEnabled) return;
    _presenceViewportDemandNotifier?.setIndexVisible(index, isVisible);
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(userSearchProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: AppSpacing.pagePaddingHorizontal,
        toolbarHeight: 64,
        title: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SizedBox(
            height: 48,
            child: VihiSearchBar(
              controller: _searchController,
              focusNode: _focusNode,
              hintText: context.l10n.searchGigsPeopleOrServices,
              onChanged: _onQueryChanged,
              textInputAction: TextInputAction.search,
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
        separatorBuilder: (_, _) => const Divider(height: 1),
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
      return Center(
        child: Text(
          context.l10n.searchGigsPeopleOrServices,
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

    final orderedUserIds = <String>[];
    final seenUserIds = <String>{};
    for (final item in searchState.results) {
      switch (item) {
        case DiscoverResultUser(:final user):
          final userId = user.id.trim();
          if (userId.isEmpty || !seenUserIds.add(userId)) continue;
          orderedUserIds.add(userId);
        default:
          continue;
      }
    }
    final presenceIndexByUserId = <String, int>{
      for (var i = 0; i < orderedUserIds.length; i++) orderedUserIds[i]: i,
    };

    ref.watch(presenceViewportDemandProvider(_presenceScopeId));
    _capturePresenceViewportDemandNotifier();
    _schedulePresenceDemandSync(orderedUserIds);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: searchState.results.length,
      itemBuilder: (context, index) {
        final item = searchState.results[index];
        return switch (item) {
          DiscoverResultUser(:final user) => VisibilityDetector(
            key: ValueKey('discover-presence-${user.id}'),
            onVisibilityChanged: (info) {
              final presenceIndex = presenceIndexByUserId[user.id];
              if (presenceIndex == null) return;
              _setPresenceIndexVisible(
                presenceIndex,
                info.visibleFraction > 0.01,
              );
            },
            child: _UserTile(user: user),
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

class _UserTile extends ConsumerWidget {
  final UserSearchResult user;

  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = user.username;
    final fullName = [
      user.firstName,
      user.lastName,
    ].where((s) => s.isNotEmpty).join(' ');
    final presence = ref.watch(presenceForUserProvider(user.id));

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
                    fullName.isNotEmpty
                        ? fullName
                        : (username.isNotEmpty ? username : 'user'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    username.isNotEmpty ? '@$username' : '',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (PresenceStatusText.isVisible(presence)) ...[
                    const SizedBox(height: 2),
                    PresenceStatusText(
                      presence: presence,
                      showDot: true,
                      style: TextStyle(
                        fontSize: 12,
                        color: presence is PresenceOnline
                            ? AppColors.success
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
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
        child: VihiImage(
          url: avatarUrl,
          fit: BoxFit.cover,
          placeholder: (_, _) => const Icon(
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
  final ContentSearchResult video;
  final VoidCallback onTap;

  const _VideoTile({required this.video, required this.onTap});

  static String _videoStatsLine(ContentSearchResult v) {
    final parts = <String>['${v.viewCount} views', '${v.likeCount} likes'];
    if (v.commentCount > 0) parts.add('${v.commentCount} comments');
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final captionPreview = video.caption.length > 80
        ? '${video.caption.substring(0, 80)}...'
        : video.caption;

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
                  ? VihiImage(
                      url: thumbUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(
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
                  if (captionPreview.isNotEmpty)
                    Text(
                      captionPreview,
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
