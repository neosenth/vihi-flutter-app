import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_search_field.dart';
import '../../../../shared/widgets/vihi_tab_count_badge.dart';
import '../../domain/entities/discover_home_data.dart';
import '../../domain/entities/discover_result_item.dart';
import '../../domain/entities/hashtag_search_result.dart';
import '../../domain/entities/user_search_result.dart';
import '../discover_route_args.dart';
import '../providers/search_overlay_provider.dart';
import '../widgets/discover_common_widgets.dart';

class DiscoverSearchOverlayScreen extends ConsumerStatefulWidget {
  const DiscoverSearchOverlayScreen({
    super.key,
    this.args = const DiscoverSearchOverlayArgs(),
  });

  final DiscoverSearchOverlayArgs args;

  @override
  ConsumerState<DiscoverSearchOverlayScreen> createState() =>
      _DiscoverSearchOverlayScreenState();
}

class _DiscoverSearchOverlayScreenState
    extends ConsumerState<DiscoverSearchOverlayScreen> {
  static const _autocompleteDebounce = Duration(milliseconds: 250);

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _autocompleteTimer;
  bool _isOpeningResult = false;

  @override
  void initState() {
    super.initState();
    final initialQuery = widget.args.initialQuery.trim();
    if (initialQuery.isNotEmpty) {
      _controller.text = initialQuery;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _focusNode.requestFocus();
      final notifier = ref.read(searchOverlayProvider.notifier);
      await notifier.updateQuery(initialQuery);
      if (widget.args.submitOnOpen && initialQuery.isNotEmpty) {
        // The overlay always lands on the blended "For You" tab; callers that
        // want a specific type can still switch tabs after results render.
        await notifier.submitSearch(query: initialQuery);
      }
    });
  }

  @override
  void dispose() {
    _autocompleteTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchOverlayProvider);
    final notifier = ref.read(searchOverlayProvider.notifier);
    final filteredRecents = _filteredRecents(state);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: VihiSearchBar(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                hintText: context.l10n.searchHintShort,
                prefixIcon: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Iconsax.arrow_left_2_copy, size: 22),
                ),
                suffixIcon: IconButton(
                  onPressed: _submitCurrentQuery,
                  icon: const Icon(Iconsax.search_normal_copy, size: 22),
                ),
                textInputAction: TextInputAction.search,
                onChanged: _handleQueryChanged,
                onSubmitted: (_) => _submitCurrentQuery(),
              ),
            ),
            Expanded(
              child:
                  state.mode == DiscoverSearchMode.results &&
                      state.submittedQuery.trim().isNotEmpty
                  ? _SearchResultsView(
                      state: state,
                      onTabChanged: notifier.setActiveTab,
                      onLoadMore: notifier.loadMoreActiveTab,
                      onSeeAllAccounts: () =>
                          notifier.setActiveTab(SearchResultsTab.people),
                      onOpenUser: _openUserResult,
                      onOpenVideo: _openVideoResult,
                      onOpenTopic: _openTopicResult,
                    )
                  : _SearchSuggestionsView(
                      query: state.query,
                      recentSearches: filteredRecents,
                      autocompleteSuggestions: state.autocompleteSuggestions,
                      isAutocompleteLoading: state.autocompleteLoading,
                      userSuggestions: state.userSuggestions,
                      isUserSuggestionsLoading: state.userSuggestionsLoading,
                      onOpenUser: _openUserResult,
                      onTapRecent: (query) async {
                        _controller.text = query;
                        await notifier.updateQuery(query);
                        await notifier.submitSearch(query: query);
                      },
                      onRemoveRecent: notifier.removeRecentSearch,
                      onTapSuggestion: (query) async {
                        _controller.text = query;
                        await notifier.updateQuery(query);
                        await notifier.submitSearch(query: query);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleQueryChanged(String value) {
    _autocompleteTimer?.cancel();
    unawaited(ref.read(searchOverlayProvider.notifier).updateQuery(value));
    if (value.trim().length < 2) {
      return;
    }
    _autocompleteTimer = Timer(_autocompleteDebounce, () {
      final notifier = ref.read(searchOverlayProvider.notifier);
      // Autocomplete suggestions + matching accounts share the same debounce.
      notifier.fetchAutocomplete(value);
      notifier.fetchUserSuggestions(value);
    });
  }

  Future<void> _submitCurrentQuery() async {
    await ref
        .read(searchOverlayProvider.notifier)
        .submitSearch(query: _controller.text);
  }

  Future<void> _openTopicResult(String hashtag) async {
    final query = '#$hashtag';
    _controller.text = query;
    final notifier = ref.read(searchOverlayProvider.notifier);
    await notifier.updateQuery(query);
    await notifier.submitSearch(query: query, tab: SearchResultsTab.videos);
  }

  void _openUserResult(String rawUserId) {
    final userId = rawUserId.trim();
    if (userId.isEmpty || _isOpeningResult) {
      return;
    }

    final currentUserId = ref.read(authStateProvider).value?.user?.id;
    if (currentUserId != null && currentUserId == userId) {
      _isOpeningResult = true;
      _focusNode.unfocus();
      context.go(AppRoutes.profile);
      return;
    }

    unawaited(_pushResultRoute(AppRoutes.viewProfileWithUser(userId)));
  }

  void _openVideoResult(String rawContentId) {
    final contentId = rawContentId.trim();
    if (contentId.isEmpty) {
      return;
    }
    unawaited(_pushResultRoute(AppRoutes.videoShareWith(contentId)));
  }

  Future<void> _pushResultRoute(String route) async {
    if (_isOpeningResult) {
      return;
    }
    _isOpeningResult = true;
    _focusNode.unfocus();
    try {
      await context.push(route);
    } finally {
      if (mounted) {
        _isOpeningResult = false;
      }
    }
  }

  List<String> _filteredRecents(SearchOverlayState state) {
    final trimmed = state.query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return state.recentSearches;
    }
    return state.recentSearches
        .where((item) {
          return item.toLowerCase().contains(trimmed);
        })
        .toList(growable: false);
  }
}

class _SearchSuggestionsView extends StatelessWidget {
  const _SearchSuggestionsView({
    required this.query,
    required this.recentSearches,
    required this.autocompleteSuggestions,
    required this.isAutocompleteLoading,
    required this.userSuggestions,
    required this.isUserSuggestionsLoading,
    required this.onOpenUser,
    required this.onTapRecent,
    required this.onRemoveRecent,
    required this.onTapSuggestion,
  });

  final String query;
  final List<String> recentSearches;
  final List<String> autocompleteSuggestions;
  final bool isAutocompleteLoading;
  final List<DiscoverResultUser> userSuggestions;
  final bool isUserSuggestionsLoading;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<String> onTapRecent;
  final ValueChanged<String> onRemoveRecent;
  final ValueChanged<String> onTapSuggestion;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final showSuggestions = query.trim().length >= 2;
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      children: [
        if (showSuggestions && autocompleteSuggestions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              context.l10n.suggestionsTitle,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          ...autocompleteSuggestions.map(
            (suggestion) => _RecentSearchTile(
              label: suggestion,
              leadingIcon: Iconsax.search_normal_copy,
              onTap: () => onTapSuggestion(suggestion),
            ),
          ),
        ],
        if (isAutocompleteLoading && autocompleteSuggestions.isEmpty)
          const _SearchSuggestionSkeletonList(),
        if (showSuggestions && userSuggestions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              context.l10n.peopleTabLabel,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          ...userSuggestions.map(
            (item) => _CompactUserTile(
              user: item.user,
              onTap: () => onOpenUser(item.user.id),
            ),
          ),
        ],
        if (recentSearches.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              context.l10n.recentSearchesTitle,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          ...recentSearches.map(
            (recent) => _RecentSearchTile(
              label: recent,
              leadingIcon: Iconsax.clock_copy,
              onTap: () => onTapRecent(recent),
              trailing: IconButton(
                onPressed: () => onRemoveRecent(recent),
                icon: const Icon(Icons.close, size: 18),
              ),
            ),
          ),
        ],
        if (!showSuggestions &&
            query.trim().isNotEmpty &&
            recentSearches.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Text(
              context.l10n.continueTypingPrompt,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
        if (query.trim().isEmpty && recentSearches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Text(
              context.l10n.searchOverlayEmptyMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

/// Maps the results-only [SearchResultsTab] onto the shared [DiscoverTab] used
/// for per-type tab data. Returns null for the composed "For You" tab.
DiscoverTab? _discoverTabForResultsTab(SearchResultsTab tab) {
  switch (tab) {
    case SearchResultsTab.forYou:
      return null;
    case SearchResultsTab.videos:
      return DiscoverTab.videos;
    case SearchResultsTab.people:
      return DiscoverTab.people;
    case SearchResultsTab.topics:
      return DiscoverTab.topics;
  }
}

Widget _buildResultTile(
  DiscoverResultItem item, {
  required ValueChanged<String> onOpenUser,
  required ValueChanged<String> onOpenVideo,
  required ValueChanged<String> onOpenTopic,
}) {
  return switch (item) {
    DiscoverResultVideo(:final video) => DiscoverSearchVideoTile(
      video: video,
      onTap: () => onOpenVideo(video.id),
    ),
    DiscoverResultUser(:final user) => _CompactUserTile(
      user: user,
      onTap: () => onOpenUser(user.id),
    ),
    DiscoverResultHashtag(:final hashtag) => _CompactHashtagTile(
      hashtag: hashtag,
      onTap: () => onOpenTopic(hashtag.name),
    ),
  };
}

class _SearchResultsView extends StatelessWidget {
  const _SearchResultsView({
    required this.state,
    required this.onTabChanged,
    required this.onLoadMore,
    required this.onSeeAllAccounts,
    required this.onOpenUser,
    required this.onOpenVideo,
    required this.onOpenTopic,
  });

  final SearchOverlayState state;
  final ValueChanged<SearchResultsTab> onTabChanged;
  final Future<void> Function() onLoadMore;
  final VoidCallback onSeeAllAccounts;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<String> onOpenVideo;
  final ValueChanged<String> onOpenTopic;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: _SearchResultsTabs(
            activeTab: state.activeTab,
            tabCounts: state.tabCounts,
            onChanged: onTabChanged,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: state.activeTab == SearchResultsTab.forYou
              ? _ForYouResultsBody(
                  state: state,
                  onLoadMore: onLoadMore,
                  onSeeAllAccounts: onSeeAllAccounts,
                  onOpenUser: onOpenUser,
                  onOpenVideo: onOpenVideo,
                )
              : _TypeTabResultsBody(
                  state: state,
                  tab: state.activeTab,
                  onLoadMore: onLoadMore,
                  onOpenUser: onOpenUser,
                  onOpenVideo: onOpenVideo,
                  onOpenTopic: onOpenTopic,
                ),
        ),
      ],
    );
  }
}

/// Single-type results list (videos/people/topics) — unchanged behaviour, now
/// driven by [SearchResultsTab] mapped onto the shared [DiscoverTab].
class _TypeTabResultsBody extends StatelessWidget {
  const _TypeTabResultsBody({
    required this.state,
    required this.tab,
    required this.onLoadMore,
    required this.onOpenUser,
    required this.onOpenVideo,
    required this.onOpenTopic,
  });

  final SearchOverlayState state;
  final SearchResultsTab tab;
  final Future<void> Function() onLoadMore;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<String> onOpenVideo;
  final ValueChanged<String> onOpenTopic;

  @override
  Widget build(BuildContext context) {
    final discoverTab = _discoverTabForResultsTab(tab) ?? DiscoverTab.videos;
    final tabState = state.tabState(discoverTab);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 200 &&
            tabState.hasMore &&
            !tabState.isLoading &&
            !tabState.isLoadingMore) {
          unawaited(onLoadMore());
        }
        return false;
      },
      child: Builder(
        builder: (context) {
          if (tabState.isLoading && tabState.items.isEmpty) {
            return _SearchResultsSkeleton(tab: discoverTab);
          }
          if (tabState.error != null && tabState.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  tabState.error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.textSecondary),
                ),
              ),
            );
          }
          if (tabState.items.isEmpty) {
            return Center(
              child: VihiEmptyState(
                title: context.l10n.noResultsFoundLabel,
                message: context.l10n.searchOverlayEmptyMessage,
                icon: Iconsax.search_normal_copy,
              ),
            );
          }
          if (discoverTab == DiscoverTab.videos) {
            return _SearchVideoGrid(
              videos: tabState.items.whereType<DiscoverResultVideo>().toList(
                growable: false,
              ),
              onOpenVideo: onOpenVideo,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 4, bottom: 24),
            itemCount:
                tabState.items.length + (tabState.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= tabState.items.length) {
                return _SearchResultsTailSkeleton(tab: discoverTab);
              }
              return _buildResultTile(
                tabState.items[index],
                onOpenUser: onOpenUser,
                onOpenVideo: onOpenVideo,
                onOpenTopic: onOpenTopic,
              );
            },
          );
        },
      ),
    );
  }
}

/// Tight 3-column video grid (matches the Discover home grid). Used by the
/// Videos tab (scrollable) and embedded inside For You (non-scrollable).
class _SearchVideoGrid extends StatelessWidget {
  const _SearchVideoGrid({
    required this.videos,
    required this.onOpenVideo,
    this.scrollable = true,
    this.padding = const EdgeInsets.fromLTRB(2, 4, 2, 24),
  });

  final List<DiscoverResultVideo> videos;
  final ValueChanged<String> onOpenVideo;
  final bool scrollable;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      shrinkWrap: !scrollable,
      physics: scrollable ? null : const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: kDiscoverGridSpacing,
        crossAxisSpacing: kDiscoverGridSpacing,
        childAspectRatio: 3 / 4,
      ),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index].video;
        return DiscoverSearchGridVideoTile(
          video: video,
          onTap: () => onOpenVideo(video.id),
        );
      },
    );
  }
}

/// Blended "For You" body: a compact Accounts section, then matching videos.
/// Pagination/load-more applies to the videos portion only.
class _ForYouResultsBody extends StatelessWidget {
  const _ForYouResultsBody({
    required this.state,
    required this.onLoadMore,
    required this.onSeeAllAccounts,
    required this.onOpenUser,
    required this.onOpenVideo,
  });

  static const _accountsPreview = 3;

  final SearchOverlayState state;
  final Future<void> Function() onLoadMore;
  final VoidCallback onSeeAllAccounts;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<String> onOpenVideo;

  @override
  Widget build(BuildContext context) {
    final videos = state.forYouVideos;
    final accounts = state.forYouAccounts;
    final accountsLoading = state.forYouAccountsLoading;
    final showAccounts = accounts.isNotEmpty || accountsLoading;
    final videosLoading = videos.isLoading && videos.items.isEmpty;

    // Fully empty + done loading on both strips → single empty state.
    if (!showAccounts &&
        videos.items.isEmpty &&
        !videos.isLoading &&
        videos.error == null) {
      return Center(
        child: VihiEmptyState(
          title: context.l10n.noResultsFoundLabel,
          message: context.l10n.searchOverlayEmptyMessage,
          icon: Iconsax.search_normal_copy,
        ),
      );
    }
    if (!showAccounts && videos.error != null && videos.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            videos.error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.textSecondary),
          ),
        ),
      );
    }

    final children = <Widget>[];
    if (showAccounts) {
      children.add(_buildAccountsSection(context, accounts, accountsLoading));
    }
    if (videos.items.isNotEmpty) {
      children.add(_sectionHeader(context, context.l10n.videosTabLabel));
      children.add(
        _SearchVideoGrid(
          videos: videos.items.whereType<DiscoverResultVideo>().toList(
            growable: false,
          ),
          onOpenVideo: onOpenVideo,
          scrollable: false,
          padding: const EdgeInsets.fromLTRB(2, 4, 2, 0),
        ),
      );
      if (videos.isLoadingMore) {
        children.add(const _SearchResultsTailSkeleton(tab: DiscoverTab.videos));
      }
    } else if (videosLoading) {
      children.add(_sectionHeader(context, context.l10n.videosTabLabel));
      children.add(const _SearchResultsSkeleton(tab: DiscoverTab.videos));
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 200 &&
            videos.hasMore &&
            !videos.isLoading &&
            !videos.isLoadingMore) {
          unawaited(onLoadMore());
        }
        return false;
      },
      child: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        children: children,
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: context.colors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildAccountsSection(
    BuildContext context,
    List<DiscoverResultUser> accounts,
    bool loading,
  ) {
    final colors = context.colors;
    final preview = accounts.take(_accountsPreview).toList(growable: false);
    final hasMore =
        state.tabCount(DiscoverTab.people) > preview.length ||
        accounts.length > preview.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.peopleTabLabel,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              if (hasMore)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onSeeAllAccounts,
                  child: Text(
                    context.l10n.seeAllLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (preview.isEmpty && loading)
          const _SearchSuggestionSkeletonList()
        else
          ...preview.map(
            (item) => _CompactUserTile(
              user: item.user,
              onTap: () => onOpenUser(item.user.id),
            ),
          ),
      ],
    );
  }
}

/// Flat, compact account row for the typeahead + For You accounts sections —
/// avatar + name + @handle, no card border/shadow (unlike DiscoverUserTile).
class _CompactUserTile extends StatelessWidget {
  const _CompactUserTile({required this.user, required this.onTap});

  final UserSearchResult user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fullName = user.displayName.trim().isNotEmpty
        ? user.displayName.trim()
        : [
            user.firstName,
            user.lastName,
          ].where((value) => value.trim().isNotEmpty).join(' ');
    final title = fullName.isNotEmpty ? fullName : user.username;
    final handle = user.username.trim();
    final safeAvatar = SafeUrl.sanitizeNetworkUrl(user.avatarUrl);

    return ListTile(
      onTap: onTap,
      visualDensity: const VisualDensity(vertical: -1),
      minVerticalPadding: 7,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      horizontalTitleGap: 12,
      leading: SizedBox(
        width: 46,
        height: 46,
        child: ClipOval(
          child: safeAvatar == null
              ? Container(
                  color: colors.backgroundSecondary,
                  child: Icon(
                    Iconsax.user_copy,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                )
              : VihiImage(url: safeAvatar, fit: BoxFit.cover),
        ),
      ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              height: 1.1,
            ),
          ),
          if (handle.isNotEmpty) const SizedBox(height: 2),
          if (handle.isNotEmpty)
            Text(
              '@${handle.replaceFirst(RegExp(r'^@'), '')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: colors.textSecondary,
                height: 1.1,
              ),
            ),
        ],
      ),
    );
  }
}

/// Flat, compact topic row matching [_CompactUserTile] — hashtag glyph, #name,
/// and a subtle post count. No card border/shadow.
class _CompactHashtagTile extends StatelessWidget {
  const _CompactHashtagTile({required this.hashtag, required this.onTap});

  final HashtagSearchResult hashtag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      onTap: onTap,
      visualDensity: const VisualDensity(vertical: -1),
      minVerticalPadding: 7,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      horizontalTitleGap: 12,
      leading: const SizedBox(
        width: 46,
        height: 46,
        child: CircleAvatar(
          backgroundColor: Color(0xFF67737D),
          child: Icon(Iconsax.hashtag_copy, color: Colors.white, size: 20),
        ),
      ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '#${hashtag.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.l10n.postsCountLabel(discoverCompactCount(hashtag.useCount)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: colors.textSecondary,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchSuggestionSkeletonList extends StatelessWidget {
  const _SearchSuggestionSkeletonList();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: Column(
        children: List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const VihiSkeleton(
                  width: 36,
                  height: 36,
                  shape: BoxShape.circle,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: VihiSkeletonLine(
                    widthFactor: index.isEven ? 0.62 : 0.46,
                    height: 15,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _SearchResultsSkeleton extends StatelessWidget {
  const _SearchResultsSkeleton({required this.tab});

  final DiscoverTab tab;

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        children: [
          if (tab == DiscoverTab.people)
            for (var i = 0; i < 7; i++) const VihiSkeletonUserRow()
          else if (tab == DiscoverTab.topics)
            for (var i = 0; i < 8; i++)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: VihiSkeletonCard(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      VihiSkeleton(
                        width: 42,
                        height: 42,
                        shape: BoxShape.circle,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: VihiSkeletonLine(widthFactor: 0.58, height: 16),
                      ),
                    ],
                  ),
                ),
              )
          else
            for (var i = 0; i < 5; i++)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: VihiSkeletonMediaCard(),
              ),
        ],
      ),
    );
  }
}

class _SearchResultsTailSkeleton extends StatelessWidget {
  const _SearchResultsTailSkeleton({required this.tab});

  final DiscoverTab tab;

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: Column(
        children: List.generate(2, (index) {
          if (tab == DiscoverTab.people) {
            return const VihiSkeletonUserRow();
          }
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: VihiSkeletonMediaCard(),
          );
        }),
      ),
    );
  }
}

class _SearchResultsTabs extends StatelessWidget {
  const _SearchResultsTabs({
    required this.activeTab,
    required this.tabCounts,
    required this.onChanged,
  });

  final SearchResultsTab activeTab;
  final Map<DiscoverTab, int> tabCounts;
  final ValueChanged<SearchResultsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SearchResultTabButton(
            label: context.l10n.feedForYou,
            isSelected: activeTab == SearchResultsTab.forYou,
            onTap: () => onChanged(SearchResultsTab.forYou),
          ),
        ),
        Expanded(
          child: _SearchResultTabButton(
            label: context.l10n.videosTabLabel,
            badgeCount: tabCounts[DiscoverTab.videos] ?? 0,
            isSelected: activeTab == SearchResultsTab.videos,
            onTap: () => onChanged(SearchResultsTab.videos),
          ),
        ),
        Expanded(
          child: _SearchResultTabButton(
            label: context.l10n.peopleTabLabel,
            badgeCount: tabCounts[DiscoverTab.people] ?? 0,
            isSelected: activeTab == SearchResultsTab.people,
            onTap: () => onChanged(SearchResultsTab.people),
          ),
        ),
        Expanded(
          child: _SearchResultTabButton(
            label: context.l10n.topicsTabLabel,
            badgeCount: tabCounts[DiscoverTab.topics] ?? 0,
            isSelected: activeTab == SearchResultsTab.topics,
            onTap: () => onChanged(SearchResultsTab.topics),
          ),
        ),
      ],
    );
  }
}

class _SearchResultTabButton extends StatelessWidget {
  const _SearchResultTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? colors.primary
                          : colors.textSecondary,
                    ),
                  ),
                ),
                if (badgeCount > 0) ...[
                  const SizedBox(width: 6),
                  VihiTabCountBadge(count: badgeCount),
                ],
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            height: 2.5,
            width: isSelected ? 44 : 0,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentSearchTile extends StatelessWidget {
  const _RecentSearchTile({
    required this.label,
    required this.leadingIcon,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final IconData leadingIcon;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      onTap: onTap,
      leading: Icon(leadingIcon, color: colors.textSecondary),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 15, color: colors.textPrimary),
      ),
      trailing: trailing,
    );
  }
}
