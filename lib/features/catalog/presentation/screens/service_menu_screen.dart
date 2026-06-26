import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../catalog_visuals.dart';
import '../providers/catalog_providers.dart';

/// The curated "menu" for a subcategory: the admin-defined standardized
/// package-types + combos. Sits between the subcategory grid and the providers
/// list. When nothing is curated for the subcategory it forwards straight to
/// the providers who offer it (provider packages belong to the subcategory
/// directly), so browsing a subcategory always lands on its pros.
class ServiceMenuScreen extends ConsumerStatefulWidget {
  const ServiceMenuScreen({
    super.key,
    required this.subcategoryId,
    this.subcategoryName = '',
  });

  final String subcategoryId;
  final String subcategoryName;

  @override
  ConsumerState<ServiceMenuScreen> createState() => _ServiceMenuScreenState();
}

class _ServiceMenuScreenState extends ConsumerState<ServiceMenuScreen> {
  // Guards the one-shot auto-forward to the providers list so we don't push it
  // repeatedly across rebuilds.
  bool _forwarded = false;

  void _browsePros() {
    context.push(AppRoutes.serviceProsWith(widget.subcategoryId));
  }

  /// Replace this menu route with the providers list — used when there are no
  /// curated catalog items, so the user never sees a dead-end and back returns
  /// to the subcategory grid.
  void _forwardToPros() {
    if (_forwarded) return;
    _forwarded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.pushReplacement(AppRoutes.serviceProsWith(widget.subcategoryId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(catalogItemsForServiceProvider(widget.subcategoryId));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.subcategoryName.isEmpty
              ? l10n.catalogMenuHeading
              : widget.subcategoryName,
        ),
      ),
      body: SafeArea(
        top: false,
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          // On error keep the manual fallback (the providers list may still
          // load on its own screen); don't trap the user.
          error: (_, _) => _BrowseFallback(
            message: l10n.catalogItemsError,
            onBrowse: _browsePros,
            l10n: l10n,
          ),
          data: (items) {
            final active = items.where((it) => it.active).toList()
              ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
            if (active.isEmpty) {
              // No curated standardized packages. Provider packages bind to the
              // subcategory directly, so forward to the providers offering it —
              // unless none exist, in which case keep the browse-button
              // fallback (edge case: subcategory with no offered packages).
              final prosAsync =
                  ref.watch(prosForServiceProvider(widget.subcategoryId));
              return prosAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => _BrowseFallback(
                  message: l10n.catalogItemsError,
                  onBrowse: _browsePros,
                  l10n: l10n,
                ),
                data: (offers) {
                  if (offers.isEmpty) {
                    return _BrowseFallback(
                      message: l10n.catalogNoItems,
                      onBrowse: _browsePros,
                      l10n: l10n,
                    );
                  }
                  _forwardToPros();
                  return const Center(child: CircularProgressIndicator());
                },
              );
            }
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    children: [
                      VihiSectionHead(title: l10n.catalogMenuHeading),
                      const SizedBox(height: 12),
                      for (var i = 0; i < active.length; i++) ...[
                        _CatalogItemCard(
                          item: active[i],
                          index: i,
                          l10n: l10n,
                          onTap: _browsePros,
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: VihiButton(
                    text: l10n.catalogBrowseProviders,
                    variant: VihiButtonVariant.outlined,
                    onPressed: _browsePros,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BrowseFallback extends StatelessWidget {
  const _BrowseFallback({
    required this.message,
    required this.onBrowse,
    required this.l10n,
  });

  final String message;
  final VoidCallback onBrowse;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.menu_book_outlined, size: 48, color: AppColors.muted),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          VihiButton(
            text: l10n.catalogBrowseProviders,
            onPressed: onBrowse,
          ),
        ],
      ),
    );
  }
}

class _CatalogItemCard extends StatelessWidget {
  const _CatalogItemCard({
    required this.item,
    required this.index,
    required this.l10n,
    required this.onTap,
  });

  final bookingv1.CatalogItem item;
  final int index;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final isCombo = item.kind == 'combo';
    final hasCompare = item.compareAtMinor.toInt() > 0 &&
        item.compareAtMinor.toInt() > item.suggestedPriceMinor.toInt();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.line, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 104,
              child: VihiImageFill(
                gradient: serviceGradient(index),
                imageUrl: item.imageUrl,
                label: isCombo ? 'combo' : 'service',
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        if (isCombo)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.catalogComboBadge,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.gold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${l10n.fromPriceLabel} ${vihiFmtMinor(item.suggestedPriceMinor.toInt())}',
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.text,
                          ),
                        ),
                        if (hasCompare) ...[
                          const SizedBox(width: 6),
                          Text(
                            vihiFmtMinor(item.compareAtMinor.toInt()),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                        if (item.defaultDurationMinutes > 0) ...[
                          const Spacer(),
                          Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: AppColors.muted,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${item.defaultDurationMinutes} min',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
