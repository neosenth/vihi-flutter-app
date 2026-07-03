import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../provider_account/domain/service_categories.dart';
import '../../../search/domain/entities/discover_home_data.dart';
import '../../../search/presentation/discover_route_args.dart';

/// Category Browse (§5A.4) — the client-side entry into provider discovery for
/// the launch categories. Tapping a category opens search (people tab) scoped to
/// that category. A dedicated by-category provider listing is a follow-up once
/// the backend exposes it; for now this funnels into the existing search.
class CategoryBrowseScreen extends StatelessWidget {
  const CategoryBrowseScreen({super.key});

  void _openCategory(BuildContext context, String query) {
    context.push(
      AppRoutes.search,
      extra: DiscoverSearchOverlayArgs(
        initialQuery: query,
        initialTab: DiscoverTab.people,
        submitOnOpen: true,
      ),
    );
  }

  String _label(BuildContext context, ServiceCategory category) {
    final l10n = context.l10n;
    return switch (category) {
      ServiceCategory.hair => l10n.categoryHair,
      ServiceCategory.salon => l10n.categorySalon,
      ServiceCategory.spa => l10n.categorySpa,
      ServiceCategory.makeup => l10n.categoryMakeup,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: Text(l10n.categoryBrowseTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              l10n.categoryBrowseSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            for (final category in ServiceCategory.values) ...[
              _CategoryTile(
                icon: category.icon,
                label: _label(context, category),
                onTap: () => _openCategory(context, _label(context, category)),
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.backgroundSecondary,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, size: 30, color: colors.primary),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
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
