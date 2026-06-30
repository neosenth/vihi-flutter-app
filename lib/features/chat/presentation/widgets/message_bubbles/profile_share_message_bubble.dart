import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/vihi_colors.dart';
import '../../../../../core/util/safe_url.dart';
import '../../../../../core/util/user_display_name.dart';
import '../../../../../shared/widgets/skeletons.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../../profile/presentation/providers/viewer_profile_provider.dart';
import '../../../domain/entities/chat_message.dart';

class ProfileShareMessageBubble extends ConsumerWidget {
  const ProfileShareMessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final userId =
        (message.data?['profile_share_user_id'] as String?)?.trim() ?? '';
    final hasValidId = userId.isNotEmpty;
    final profileAsync = hasValidId
        ? ref.watch(viewerProfileProvider(userId))
        : const AsyncValue.data(null);
    final profile = profileAsync.asData?.value;
    final username = profile?.username.trim() ?? '';
    final displayName = profile?.displayName.trim() ?? '';
    final avatarUrl = profile?.avatarUrl != null
        ? SafeUrl.sanitizeNetworkUrl(profile!.avatarUrl)
        : null;
    final title = userFullNameOrUsername(
      displayName: displayName,
      username: username,
      fallback: 'Shared profile',
    );
    final subtitle = profile != null
        ? (displayName.isNotEmpty && username.isNotEmpty
              ? '@$username'
              : 'Tap to view profile')
        : (hasValidId ? 'Tap to view profile' : 'Profile unavailable');
    final bio = profile?.bio?.trim();

    return VihiPressable(
      onTap: hasValidId
          ? () => context.push(AppRoutes.viewProfileWithUser(userId))
          : null,
      borderRadius: BorderRadius.circular(18),
      color: colors.surface,
      overlayAboveChild: true,
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.line),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipOval(
              child: SizedBox(
                width: 52,
                height: 52,
                child: avatarUrl != null
                    ? VihiImage(
                        url: avatarUrl,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) =>
                            _placeholderAvatar(context),
                      )
                    : _placeholderAvatar(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textSecondary,
                    ),
                  ),
                  if (bio != null && bio.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      bio,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                  if (profileAsync.isLoading) ...[
                    const SizedBox(height: 8),
                    const VihiSkeletonGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VihiSkeletonLine(widthFactor: 0.72, height: 10),
                          SizedBox(height: 6),
                          VihiSkeletonLine(widthFactor: 0.48, height: 10),
                        ],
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

  Widget _placeholderAvatar(BuildContext context) {
    final colors = context.colors;
    return Container(
      color: colors.surface2,
      child: Icon(Icons.person_outline, color: colors.textSecondary),
    );
  }
}
