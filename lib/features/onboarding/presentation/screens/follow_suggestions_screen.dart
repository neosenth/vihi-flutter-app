import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_progress_indicator.dart';
import '../providers/onboarding_provider.dart';

class FollowSuggestionsScreen extends ConsumerStatefulWidget {
  const FollowSuggestionsScreen({super.key});

  @override
  ConsumerState<FollowSuggestionsScreen> createState() =>
      _FollowSuggestionsScreenState();
}

class _FollowSuggestionsScreenState
    extends ConsumerState<FollowSuggestionsScreen> {
  @override
  void initState() {
    super.initState();
    // Load suggestions when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(onboardingProvider.notifier).loadSuggestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingProvider);

    ref.listen<AuthState>(authStateProvider, (previous, next) {
      if (next.status == AuthStatus.authenticated) {
        context.go(AppRoutes.feed);
      }
    });

    // Mock suggestions for demo (in production, this comes from API)
    final mockSuggestions = [
      _SuggestionItem(
        id: '1',
        name: 'Leo Messi',
        username: 'leo.messi',
        description: 'Football star',
        avatarUrl: 'https://ui-avatars.com/api/?name=Leo+Messi&background=random',
      ),
      _SuggestionItem(
        id: '2',
        name: 'National Geographic',
        username: 'ng',
        description: 'Nature and photos',
        avatarUrl: 'https://ui-avatars.com/api/?name=National+Geographic&background=random',
      ),
      _SuggestionItem(
        id: '3',
        name: 'BBC',
        username: 'bbc',
        description: 'World news',
        avatarUrl: 'https://ui-avatars.com/api/?name=BBC&background=random',
      ),
      _SuggestionItem(
        id: '4',
        name: 'CNN',
        username: 'cnn',
        description: 'World news',
        avatarUrl: 'https://ui-avatars.com/api/?name=CNN&background=random',
      ),
      _SuggestionItem(
        id: '5',
        name: 'CNBC',
        username: 'cnbc',
        description: 'World News',
        avatarUrl: 'https://ui-avatars.com/api/?name=CNBC&background=random',
      ),
    ];

    final followedCount = onboardingState.followedIds.length;
    final canContinue = followedCount >= 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: VihiProgressIndicator(
          totalSteps: 5,
          currentStep: 4,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePaddingHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              // Title
              Text(
                context.l10n.onboardingFollowTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.onboardingFollowSubtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Counter
              Text(
                'Follow 3 or more accounts',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: canContinue ? AppColors.success : AppColors.textPrimary,
                ),
              ),
              if (followedCount > 0)
                Text(
                  '$followedCount selected',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              // Suggestions list
              Expanded(
                child: onboardingState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: mockSuggestions.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final suggestion = mockSuggestions[index];
                          final isFollowed = onboardingState.followedIds
                              .contains(suggestion.id);

                          return _SuggestionTile(
                            suggestion: suggestion,
                            isFollowed: isFollowed,
                            onFollowToggle: () {
                              setState(() {
                                final currentIds =
                                    Set<String>.from(onboardingState.followedIds);
                                if (isFollowed) {
                                  currentIds.remove(suggestion.id);
                                } else {
                                  currentIds.add(suggestion.id);
                                }
                                // For mock data, just update local state
                                // In production, use provider's toggleFollow
                              });
                              // Toggle in the real implementation
                              ref
                                  .read(onboardingProvider.notifier)
                                  .toggleFollow(suggestion.id);
                            },
                          );
                        },
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Continue button
              VihiButton(
                text: context.l10n.continueButton,
                onPressed: canContinue
                    ? () {
                        ref.read(onboardingProvider.notifier).completeOnboarding();
                      }
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionItem {
  final String id;
  final String name;
  final String username;
  final String description;
  final String? avatarUrl;

  const _SuggestionItem({
    required this.id,
    required this.name,
    required this.username,
    required this.description,
    this.avatarUrl,
  });
}

class _SuggestionTile extends StatelessWidget {
  final _SuggestionItem suggestion;
  final bool isFollowed;
  final VoidCallback onFollowToggle;

  const _SuggestionTile({
    required this.suggestion,
    required this.isFollowed,
    required this.onFollowToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.backgroundSecondary,
              shape: BoxShape.circle,
              image: suggestion.avatarUrl != null
                  ? DecorationImage(
                      image: NetworkImage(suggestion.avatarUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: suggestion.avatarUrl == null
                ? const Icon(
                    Icons.person,
                    color: AppColors.textSecondary,
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.md),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '@${suggestion.username}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  suggestion.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          // Follow button
          SizedBox(
            width: 80,
            height: 32,
            child: ElevatedButton(
              onPressed: onFollowToggle,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isFollowed ? AppColors.background : AppColors.textPrimary,
                foregroundColor:
                    isFollowed ? AppColors.textPrimary : AppColors.textOnPrimary,
                side: isFollowed
                    ? const BorderSide(color: AppColors.border)
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                padding: EdgeInsets.zero,
                elevation: 0,
              ),
              child: Builder(
                builder: (context) => Text(
                  isFollowed ? context.l10n.following : context.l10n.follow,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

