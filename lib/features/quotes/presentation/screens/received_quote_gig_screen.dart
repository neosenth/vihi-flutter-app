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
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../../gig/presentation/widgets/gig_urgency_badge.dart';
import '../providers/quotes_hub_providers.dart';

class ReceivedQuoteGigScreen extends ConsumerWidget {
  const ReceivedQuoteGigScreen({super.key, required this.gigId});

  final String gigId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewAsync = ref.watch(receivedQuoteGigViewProvider(gigId));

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
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => _ReceivedQuoteGigError(
          message: error.toString(),
          onRetry: () => ref.invalidate(receivedQuoteGigViewProvider(gigId)),
        ),
        data: (result) {
          if (result == null) {
            return _ReceivedQuoteGigError(
              message: 'Unable to load gig',
              onRetry: () =>
                  ref.invalidate(receivedQuoteGigViewProvider(gigId)),
            );
          }
          if (!result.isSuccess || result.data == null) {
            return _ReceivedQuoteGigError(
              message: result.error ?? 'Unable to load gig',
              onRetry: () =>
                  ref.invalidate(receivedQuoteGigViewProvider(gigId)),
            );
          }

          final data = result.data!;
          final gig = data.gig;
          final quotes = data.quotes;
          final description = _cleanGigDescription(gig);
          final canOpenOriginal = gig.contentId.trim().isNotEmpty;

          return Stack(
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
                            gig.title.trim().isEmpty
                                ? 'Untitled Gig'
                                : gig.title,
                            style: context.appTypography.h4.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.12,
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
                                child: _GigMediaThumb(contentId: gig.contentId),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Container(height: 1, color: AppColors.divider),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _QuoteAvatarsStack(quotes: quotes),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _professionalsLabel(quotes.length),
                                  style: context.appTypography.bodyLarge
                                      .copyWith(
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
                          child: _InfoChip(
                            icon: Iconsax.location_copy,
                            label: gig.locationName.trim().isEmpty
                                ? '-'
                                : gig.locationName,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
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
                        Text(
                          'Quotes Received',
                          style: context.appTypography.h5.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Sort by: Newest',
                          style: context.appTypography.bodyLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (quotes.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: _cardDecoration(),
                        child: const VihiEmptyState(
                          title: 'No active quotes yet',
                          message:
                              'Quotes from professionals will show up here when they come in.',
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
              if (canOpenOriginal)
                Positioned(
                  top: 198,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => context.push(
                      AppRoutes.chatSharedVideoFeedWith(gig.contentId),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2F333A),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        'See Original',
                        style: context.appTypography.bodyLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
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
    final name = quoter.displayName.trim().isNotEmpty
        ? quoter.displayName
        : (quoter.username.trim().isNotEmpty
              ? quoter.username
              : 'Professional');
    final amountLabel = formatMinorCurrencyAmount(
      quote.amount.toInt(),
      quote.currency,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          _Avatar(url: quoter.avatarUrl, size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: context.appTypography.h6.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      amountLabel,
                      style: context.appTypography.h5.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    if (quoter.hasAvgRating() && quoter.avgRating > 0) ...[
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFF4B400),
                        size: 18,
                      ),
                      Text(
                        quoter.avgRating.toStringAsFixed(1),
                        style: context.appTypography.bodyMedium.copyWith(
                          color: const Color(0xFF5F6368),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (quoter.hasCompletedGigs() && quoter.completedGigs > 0)
                      Text(
                        '• ${quoter.completedGigs} jobs completed',
                        style: context.appTypography.bodyMedium.copyWith(
                          color: const Color(0xFF5F6368),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: () => context.push(AppRoutes.viewQuoteWith(quote.id)),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(118, 42),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text('View Quote'),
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
          Icon(icon, size: 18, color: const Color(0xFF202124)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.appTypography.bodyMedium.copyWith(
                color: const Color(0xFF202124),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GigMediaThumb extends ConsumerWidget {
  const _GigMediaThumb({required this.contentId});

  final String contentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thumbAsync = contentId.trim().isEmpty
        ? null
        : ref.watch(singleVideoForShareProvider(contentId));
    final safeUrl = thumbAsync?.maybeWhen(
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
    borderRadius: BorderRadius.circular(28),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

bool _showsUrgencyBadge(gigv1.GigUrgency urgency) {
  return urgency == gigv1.GigUrgency.GIG_URGENCY_URGENT ||
      urgency == gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY;
}

String _cleanGigDescription(gigv1.Gig gig) {
  final title = gig.title.trim();
  final description = gig.description.trim();
  if (title.isNotEmpty &&
      description.startsWith(title) &&
      description.length > title.length) {
    final cleaned = description.substring(title.length).trim();
    if (cleaned.isNotEmpty) {
      return cleaned;
    }
  }
  if (description.isNotEmpty) {
    return description;
  }
  return 'No description provided.';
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
