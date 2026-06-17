import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/util/currency_format.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../../gig/presentation/widgets/gig_urgency_badge.dart';
import '../../../localized_content/domain/localized_content_display_mode.dart';
import '../../../localized_content/domain/localized_text_for_mode.dart';
import '../../../localized_content/presentation/providers/localized_content_display_mode_provider.dart';
import '../../../localized_content/presentation/widgets/localized_translation_edge_tag.dart';
import '../providers/quotes_hub_providers.dart';

enum _QuoteSort { newest, oldest, priceLowToHigh, priceHighToLow }

class ReceivedQuoteGigScreen extends ConsumerStatefulWidget {
  const ReceivedQuoteGigScreen({
    super.key,
    required this.gigId,
    this.gigMediaUrl,
  });

  final String gigId;

  /// Optional thumbnail URL passed from the hub card so the media preview
  /// renders immediately without waiting on the content/video lookup.
  final String? gigMediaUrl;

  @override
  ConsumerState<ReceivedQuoteGigScreen> createState() =>
      _ReceivedQuoteGigScreenState();
}

class _ReceivedQuoteGigScreenState
    extends ConsumerState<ReceivedQuoteGigScreen> {
  _QuoteSort _sort = _QuoteSort.newest;

  @override
  Widget build(BuildContext context) {
    final gigId = widget.gigId;
    final gigMediaUrl = widget.gigMediaUrl;
    final viewAsync = ref.watch(receivedQuoteGigViewProvider(gigId));
    final localizedContentMode = ref.watch(
      localizedContentDisplayModeValueProvider,
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: Colors.black,
            size: 22,
          ),
          onPressed: () => context.pop(),
        ),
      ),
      body: viewAsync.when(
        loading: () => const VihiSkeletonDetailPage(),
        error: (error, _) => _ReceivedQuoteGigError(
          message: error.toString(),
          onRetry: () => ref.invalidate(receivedQuoteGigViewProvider(gigId)),
        ),
        data: (result) {
          if (result == null) {
            return _ReceivedQuoteGigError(
              message: context.l10n.unableToLoadGig,
              onRetry: () =>
                  ref.invalidate(receivedQuoteGigViewProvider(gigId)),
            );
          }
          if (!result.isSuccess || result.data == null) {
            return _ReceivedQuoteGigError(
              message: result.error ?? context.l10n.unableToLoadGig,
              onRetry: () =>
                  ref.invalidate(receivedQuoteGigViewProvider(gigId)),
            );
          }

          final data = result.data!;
          final gig = data.gig;
          final quotes = _sortedQuotes(data.quotes);
          final gigTitle = _localizedGigTitle(gig, localizedContentMode);
          final description = _gigDescriptionOrFallback(
            context,
            gig,
            localizedContentMode,
          );
          final canOpenOriginal = gig.contentId.trim().isNotEmpty;
          final hasTranslatedGigText =
              (gig.hasTitle() && localizedHasTranslatedText(gig.title)) ||
              (gig.hasDescription() &&
                  localizedHasTranslatedText(gig.description));

          return Stack(
            clipBehavior: Clip.none,
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            gigTitle.trim().isEmpty
                                ? context.l10n.untitledGig
                                : gigTitle,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: context.appTypography.h5.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (_showsUrgencyBadge(gig.urgency))
                          GigUrgencyBadge(
                            urgency: gig.urgency,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      decoration: _cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.quoteDetailsGigDescription
                                .toUpperCase(),
                            style: context.appTypography.labelMedium.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  description,
                                  style: context.appTypography.bodyLarge
                                      .copyWith(
                                        fontSize: 14,
                                        fontStyle: FontStyle.italic,
                                        height: 1.55,
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              GestureDetector(
                                onTap: canOpenOriginal
                                    ? () => context.push(
                                        AppRoutes.chatSharedVideoFeedWith(
                                          gig.contentId,
                                        ),
                                      )
                                    : null,
                                child: _GigMediaThumb(
                                  contentId: gig.contentId,
                                  preferredUrl: gigMediaUrl,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _QuoteAvatarsStack(quotes: quotes),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _professionalsLabel(quotes.length),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.appTypography.bodyMedium
                                      .copyWith(
                                        fontSize: 15,
                                        color: const Color(0xFF0B57D0),
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: _InfoChip(
                            icon: Iconsax.location_copy,
                            label: gig.locationName.trim().isEmpty
                                ? '-'
                                : gig.locationName,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: _InfoChip(
                            icon: Iconsax.clock_copy,
                            label: _formatGigCreatedAt(
                              context,
                              gig.createdAt.toInt(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.quotesReceived,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.appTypography.h6.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: InkWell(
                            onTap: _showSortSheet,
                            borderRadius: BorderRadius.circular(999),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.swap_vert_rounded,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 2),
                                  Flexible(
                                    child: Text(
                                      _sortLabel(context, _sort),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.appTypography.bodySmall
                                          .copyWith(
                                            fontSize: 13.5,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (quotes.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: _cardDecoration(),
                        child: VihiEmptyState(
                          title: context.l10n.noActiveQuotesYet,
                          message: context.l10n.quotesFromProfessionalsMessage,
                          contentPadding: EdgeInsets.zero,
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (final quote in quotes) ...[
                            _ReceivedQuoteRow(quote: quote),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
              if (hasTranslatedGigText)
                const Positioned(
                  top: 80,
                  right: 0,
                  child: LocalizedTranslationEdgeTag(visible: true),
                ),
            ],
          );
        },
      ),
    );
  }

  List<gigv1.Quote> _sortedQuotes(List<gigv1.Quote> quotes) {
    final list = List<gigv1.Quote>.from(quotes);
    switch (_sort) {
      case _QuoteSort.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _QuoteSort.oldest:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case _QuoteSort.priceLowToHigh:
        list.sort((a, b) => a.amount.compareTo(b.amount));
      case _QuoteSort.priceHighToLow:
        list.sort((a, b) => b.amount.compareTo(a.amount));
    }
    return list;
  }

  String _sortLabel(BuildContext context, _QuoteSort sort) {
    switch (sort) {
      case _QuoteSort.newest:
        return context.l10n.reviewsSortNewest;
      case _QuoteSort.oldest:
        return context.l10n.reviewsSortOldest;
      case _QuoteSort.priceLowToHigh:
        return context.l10n.quoteSortLowestPrice;
      case _QuoteSort.priceHighToLow:
        return context.l10n.quoteSortHighestPrice;
    }
  }

  Future<void> _showSortSheet() async {
    final selected = await showModalBottomSheet<_QuoteSort>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    sheetContext.l10n.sortByLabel,
                    style: sheetContext.appTypography.h6.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              for (final option in _QuoteSort.values)
                ListTile(
                  onTap: () => Navigator.of(sheetContext).pop(option),
                  title: Text(
                    _sortLabel(sheetContext, option),
                    style: sheetContext.appTypography.bodyMedium.copyWith(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                      fontWeight: option == _sort
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: option == _sort
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.primary,
                        )
                      : null,
                ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
    if (selected != null && selected != _sort) {
      setState(() => _sort = selected);
    }
  }
}

class _ReceivedQuoteGigError extends StatelessWidget {
  const _ReceivedQuoteGigError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.appTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceivedQuoteRow extends StatelessWidget {
  const _ReceivedQuoteRow({required this.quote});

  final gigv1.Quote quote;

  @override
  Widget build(BuildContext context) {
    final quoter = quote.hasQuoter() ? quote.quoter : gigv1.UserSummary();
    final name = userFullNameOrUsername(
      displayName: quoter.displayName,
      username: quoter.username,
      fallback: context.l10n.reviewProfessionalFallback,
    );
    final hasUsername = quoter.username.trim().isNotEmpty;
    final usernameLabel = userUsernameLabel(username: quoter.username);
    final amountLabel = formatMinorCurrencyAmount(
      quote.amount.toInt(),
      quote.currency,
    );
    final hasRating = quoter.hasAvgRating() && quoter.avgRating > 0;
    final hasGigs = quoter.hasCompletedGigs() && quoter.completedGigs > 0;
    final pitch = quote.pitch.trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Avatar(url: quoter.avatarUrl, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.appTypography.bodyLarge.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (hasUsername) ...[
                      const SizedBox(height: 1),
                      Text(
                        usernameLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTypography.bodySmall.copyWith(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    if (hasRating || hasGigs) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          if (hasRating) ...[
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFF4B400),
                              size: 15,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              quoter.avgRating.toStringAsFixed(1),
                              style: context.appTypography.bodySmall.copyWith(
                                fontSize: 12.5,
                                color: const Color(0xFF5F6368),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (hasRating && hasGigs)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                '·',
                                style: context.appTypography.bodySmall.copyWith(
                                  color: const Color(0xFF9CA3AF),
                                ),
                              ),
                            ),
                          if (hasGigs)
                            Flexible(
                              child: Text(
                                context.l10n.completedGigsCount(
                                  quoter.completedGigs,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.appTypography.bodySmall.copyWith(
                                  fontSize: 12.5,
                                  color: const Color(0xFF5F6368),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                amountLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appTypography.h6.copyWith(
                  fontSize: 17,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (pitch.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                pitch,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.appTypography.bodySmall.copyWith(
                  fontSize: 13.5,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                  color: const Color(0xFF424242),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => context.push(AppRoutes.viewQuoteWith(quote.id)),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                textStyle: context.appTypography.buttonMedium,
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(context.l10n.viewQuoteAction),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF202124)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.appTypography.bodySmall.copyWith(
                fontSize: 13.5,
                color: const Color(0xFF202124),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GigMediaThumb extends ConsumerWidget {
  const _GigMediaThumb({required this.contentId, this.preferredUrl});

  final String contentId;
  final String? preferredUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferred = SafeUrl.sanitizeNetworkUrl(preferredUrl ?? '');
    // Use the thumbnail handed in from the hub card when present; only fall
    // back to the (slower, sometimes-empty) content lookup otherwise.
    final thumbAsync = (preferred != null || contentId.trim().isEmpty)
        ? null
        : ref.watch(singleVideoForShareProvider(contentId));
    final safeUrl =
        preferred ??
        thumbAsync?.maybeWhen(
          data: (videos) {
            if (videos.isEmpty) return null;
            return SafeUrl.sanitizeNetworkUrl(videos.first.thumbnailUrl);
          },
          orElse: () => null,
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 86,
        height: 106,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (safeUrl != null)
              VihiImage(url: safeUrl, fit: BoxFit.cover)
            else
              Container(color: const Color(0xFFE9ECEF)),
            Center(
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteAvatarsStack extends StatelessWidget {
  const _QuoteAvatarsStack({required this.quotes});

  final List<gigv1.Quote> quotes;

  @override
  Widget build(BuildContext context) {
    final visible = quotes.take(3).toList();
    final extra = quotes.length - visible.length;
    final width = visible.isEmpty
        ? 0.0
        : visible.length * 28.0 + (extra > 0 ? 42.0 : 12.0);

    return SizedBox(
      width: width,
      height: 40,
      child: Stack(
        children: [
          for (var i = 0; i < visible.length; i++)
            Positioned(
              left: i * 28.0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: _Avatar(
                  url: visible[i].hasQuoter()
                      ? visible[i].quoter.avatarUrl
                      : '',
                  size: 36,
                ),
              ),
            ),
          if (extra > 0)
            Positioned(
              left: visible.length * 28.0,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$extra',
                  style: context.appTypography.bodyMedium.copyWith(
                    color: const Color(0xFF4B5563),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.size});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final safeUrl = SafeUrl.sanitizeNetworkUrl(url);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: size,
        height: size,
        color: const Color(0xFFF3F4F6),
        child: safeUrl == null
            ? const Icon(Iconsax.user_copy, color: Color(0xFF9CA3AF), size: 18)
            : VihiImage(url: safeUrl, fit: BoxFit.cover),
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFFEEEEEE)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ],
  );
}

bool _showsUrgencyBadge(gigv1.GigUrgency urgency) {
  return urgency == gigv1.GigUrgency.GIG_URGENCY_URGENT ||
      urgency == gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY;
}

String _gigDescriptionOrFallback(
  BuildContext context,
  gigv1.Gig gig,
  LocalizedContentDisplayMode mode,
) {
  final description = gig.hasDescription()
      ? localizedTextForMode(gig.description, mode).trim()
      : '';
  return description.isNotEmpty
      ? description
      : context.l10n.noDescriptionProvided;
}

String _localizedGigTitle(gigv1.Gig gig, LocalizedContentDisplayMode mode) {
  return gig.hasTitle() ? localizedTextForMode(gig.title, mode) : '';
}

String _professionalsLabel(int count) {
  if (count == 1) return '1 professional has placed a quote';
  return '$count professionals have placed quotes';
}

String _formatGigCreatedAt(BuildContext context, int createdAt) {
  if (createdAt <= 0) return 'now';
  return formatCompactRelativeOrDateFromUnixSecondsForContext(
    context,
    createdAt,
  );
}
