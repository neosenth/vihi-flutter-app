import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/user_display_name.dart';
import '../../data/repositories/client_account_repository.dart';

/// The client's saved/favourited providers (§5A.4). Each entry opens that
/// provider's storefront.
class SavedProvidersScreen extends ConsumerWidget {
  const SavedProvidersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final saved = ref.watch(savedProvidersProvider);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.clientAccountSavedProviders)),
      body: SafeArea(
        child: saved.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _Message(
            icon: Iconsax.warning_2_copy,
            text: l10n.savedProvidersError,
          ),
          data: (providers) {
            if (providers.isEmpty) {
              return _Message(
                icon: Iconsax.heart_copy,
                text: l10n.savedProvidersEmpty,
              );
            }
            return RefreshIndicator(
              color: colors.primary,
              onRefresh: () async => ref.invalidate(savedProvidersProvider),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: providers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) =>
                    _SavedProviderTile(provider: providers[i]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SavedProviderTile extends StatelessWidget {
  const _SavedProviderTile({required this.provider});

  final userv1.PublicUser provider;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = userFirstNameOrUsername(
      firstName: provider.firstName,
      username: provider.username,
      userId: provider.id,
    );
    final headline = provider.providerProfile.headline.trim();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () =>
            context.push(AppRoutes.providerStorefrontWith(provider.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: provider.avatarUrl.trim().isEmpty
                      ? Container(
                          color: colors.primary.withValues(alpha: 0.14),
                          alignment: Alignment.center,
                          child: Text(
                            initial,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: colors.primary,
                            ),
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: provider.avatarUrl,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (headline.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colors.textSecondary),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
