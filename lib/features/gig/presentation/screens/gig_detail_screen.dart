import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/router/app_routes.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/util/currency_format.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../localized_content/domain/localized_text_for_mode.dart';
import '../../../localized_content/presentation/providers/localized_content_display_mode_provider.dart';
import '../../../localized_content/presentation/widgets/localized_translation_edge_tag.dart';
import '../../data/repositories/gig_repository.dart';
import '../widgets/gig_urgency_badge.dart';
import '../providers/gig_providers.dart';
import '../../../../app.dart';

/// Gig detail screen: shows gig info and allows placing a quote (or viewing quotes if poster).
class GigDetailScreen extends ConsumerStatefulWidget {
  const GigDetailScreen({
    super.key,
    required this.gigId,
    this.isBottomSheet = false,
    this.forceDarkMode = false,
  });

  final String gigId;
  final bool isBottomSheet;
  final bool forceDarkMode;

  static void showSheet(
    BuildContext context,
    String gigId, {
    bool forceDarkMode = false,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (context) =>
          _GigDetailSheet(gigId: gigId, forceDarkMode: forceDarkMode),
    );
  }

  @override
  ConsumerState<GigDetailScreen> createState() => _GigDetailScreenState();
}

class _GigDetailScreenState extends ConsumerState<GigDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final gigAsync = ref.watch(gigDetailProvider(widget.gigId));
    final quotesAsync = ref.watch(gigQuotesProvider(widget.gigId));
    final auth = ref.watch(authStateProvider).value;
    final localizedContentMode = ref.watch(
      localizedContentDisplayModeValueProvider,
    );

    final isDark =
        widget.forceDarkMode || Theme.of(context).brightness == Brightness.dark;

    Widget content = Scaffold(
      backgroundColor: widget.isBottomSheet ? Colors.transparent : null,
      appBar: widget.isBottomSheet
          ? null
          : AppBar(
              leading: IconButton(
                icon: const Icon(Iconsax.arrow_left_2_copy),
                onPressed: () => context.pop(),
              ),
              title: Text(context.l10n.gigDetailTitle),
            ),
      body: gigAsync.when(
        data: (result) {
          if (result == null || !result.isSuccess || result.data?.gig == null) {
            return Center(
              child: Text(
                result?.error ?? context.l10n.gigNotFound,
                textAlign: TextAlign.center,
              ),
            );
          }
          final response = result.data as gigv1.GetGigResponse;
          final gig = response.gig;
          final hasTranslatedGigText =
              (gig.hasTitle() && localizedHasTranslatedText(gig.title)) ||
              (gig.hasDescription() &&
                  localizedHasTranslatedText(gig.description));
          final gigTitle = gig.hasTitle()
              ? localizedTextForMode(gig.title, localizedContentMode)
              : '';
          final gigDescription = gig.hasDescription()
              ? localizedTextForMode(gig.description, localizedContentMode)
              : '';
          final isClient = auth?.user?.id == gig.clientId;
          final hasPriorityUrgency =
              gig.urgency != gigv1.GigUrgency.GIG_URGENCY_REGULAR;

          final scrollContent = SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Urgency Badge
                Text(
                  gigTitle,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.titleLarge?.fontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    height: 1.4,
                  ),
                ),
                if (hasPriorityUrgency) ...[
                  const SizedBox(height: 12),
                  GigUrgencyBadge(urgency: gig.urgency),
                ],
                const SizedBox(height: 32),

                // Gig Description Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.quoteDetailsGigDescription.toUpperCase(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF374151),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  gigDescription,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.white : const Color(0xFF6B7280),
                    height: 1.6,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 32),

                // Location and Time
                Row(
                  children: [
                    Expanded(
                      child: _InfoTag(
                        icon: Iconsax.location_copy,
                        label: gig.locationName.isNotEmpty
                            ? gig.locationName
                            : 'N/A',
                      ),
                    ),
                    const SizedBox(width: 12),
                    _InfoTag(
                      icon: Iconsax.clock_copy,
                      label: _relativeTime(gig.createdAt.toInt()),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Quotes Summary Box (for professionals) or Quotes List (for posters)
                if (!isClient) ...[
                  _QuotesSummaryBox(
                    quoteCount: gig.totalQuoteCount,
                    quoters: quotesAsync.maybeWhen(
                      data: (r) =>
                          r?.data?.quotes
                              .map((b) => b.quoter)
                              .take(3)
                              .toList() ??
                          [],
                      orElse: () => [],
                    ),
                  ),
                ] else ...[
                  Text(
                    context.l10n.quotesSectionTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 16),
                  quotesAsync.when(
                    data: (quotesResult) {
                      if (quotesResult == null || !quotesResult.isSuccess) {
                        return Text(
                          quotesResult?.error ??
                              context.l10n.couldNotLoadQuotes,
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }
                      final quotes =
                          (quotesResult.data as gigv1.GetGigQuotesResponse)
                              .quotes;
                      if (quotes.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: VihiEmptyState(
                            icon: Iconsax.note_2_copy,
                            title: context.l10n.quotesNoQuotes,
                            message:
                                context.l10n.quotesFromProfessionalsMessage,
                            contentPadding: EdgeInsets.zero,
                          ),
                        );
                      }
                      return Column(
                        children: quotes
                            .map(
                              (quote) => _QuoteTile(
                                quote: quote,
                                acceptedPrice: gig.acceptedPrice.toInt(),
                                quoteCurrency: gig.currency,
                                onAccept: () => _acceptQuote(quote.id),
                                onReject: () => _confirmAndRejectQuote(quote.id),
                                onHire: () =>
                                    _confirmAndHireQuoter(quote.id, quote),
                                onChat: quote.conversationId.isNotEmpty
                                    ? () => _openChat(quote)
                                    : null,
                              ),
                            )
                            .toList(),
                      );
                    },
                    loading: () => const VihiSkeletonGroup(
                      child: Column(
                        children: [
                          VihiSkeletonQuoteCard(),
                          VihiSkeletonQuoteCard(),
                        ],
                      ),
                    ),
                    error: (e, _) => Text(e.toString()),
                  ),
                ],
                const SizedBox(height: 48),
              ],
            ),
          );
          if (!widget.isBottomSheet || !hasTranslatedGigText) {
            return scrollContent;
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              scrollContent,
              const Positioned(
                top: -4,
                right: 0,
                child: LocalizedTranslationEdgeTag(visible: true),
              ),
            ],
          );
        },
        loading: () => VihiSkeletonDetailPage(
          tone: isDark ? VihiSkeletonTone.dark : VihiSkeletonTone.light,
        ),
        error: (err, _) => Center(child: Text(err.toString())),
      ),
    );

    if (widget.forceDarkMode) {
      return Theme(
        data: AppTheme.darkTheme(Localizations.localeOf(context)),
        child: content,
      );
    }
    return content;
  }

  String _relativeTime(int timestampMs) {
    if (timestampMs <= 0) return 'now';
    return formatCompactRelativeOrDateForContext(
      context,
      DateTime.fromMillisecondsSinceEpoch(timestampMs, isUtc: true),
    );
  }

  Future<void> _acceptQuote(String quoteId) async {
    final repo = ref.read(gigRepositoryProvider);
    final result = await repo.acceptQuote(quoteId: quoteId);
    if (!mounted) return;
    if (result.isSuccess && result.data != null) {
      final response = result.data as gigv1.AcceptQuoteResponse;
      await invalidateGigMutationCaches(ref, widget.gigId);
      if (!mounted) return;
      if (response.conversationId.isNotEmpty && response.quote.hasQuoter()) {
        context.push(
          AppRoutes.chat,
          extra: {
            'conversationId': response.conversationId,
            'otherUserId': response.quote.quoterId,
            'userName': userFullNameOrUsername(
              displayName: response.quote.quoter.displayName,
              username: response.quote.quoter.username,
            ),
            'userAvatar': response.quote.quoter.avatarUrl,
            'gigId': widget.gigId,
          },
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.quoteAcceptedMessage)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? context.l10n.failedToAcceptQuote),
        ),
      );
    }
  }

  Future<void> _confirmAndRejectQuote(String quoteId) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.declineQuoteConfirmTitle),
        content: Text(l10n.declineQuoteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.gigDetailsReject),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _rejectQuote(quoteId);
  }

  Future<void> _confirmAndHireQuoter(String quoteId, gigv1.Quote quote) async {
    final l10n = context.l10n;
    final quoterName = quote.hasQuoter()
        ? userFullNameOrUsername(
            displayName: quote.quoter.displayName,
            username: quote.quoter.username,
          )
        : l10n.quoterLabel;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmHiringTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.areYouSureWantToHire(quoterName)),
            const SizedBox(height: 12),
            Text(
              l10n.hireConfirmSafetyNote,
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                color: Theme.of(dialogContext).colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.yesHire),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _hireQuoter(quoteId, quote);
  }

  Future<void> _rejectQuote(String quoteId) async {
    final repo = ref.read(gigRepositoryProvider);
    final result = await repo.rejectQuote(quoteId: quoteId);
    if (!mounted) return;
    await invalidateGigMutationCaches(ref, widget.gigId);
    if (!mounted) return;
    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.quoteRejectedMessage)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? context.l10n.failedToRejectQuote),
        ),
      );
    }
  }

  Future<void> _hireQuoter(String quoteId, gigv1.Quote quote) async {
    final repo = ref.read(gigRepositoryProvider);
    final result = await repo.hireQuoter(quoteId: quoteId);
    if (!mounted) return;
    if (result.isSuccess && result.data != null) {
      final response = result.data as gigv1.HireQuoterResponse;
      await invalidateGigMutationCaches(ref, widget.gigId);
      if (!mounted) return;
      if (response.conversationId.isNotEmpty) {
        context.push(
          AppRoutes.chat,
          extra: {
            'conversationId': response.conversationId,
            'otherUserId': response.quote.quoterId,
            'userName': response.quote.hasQuoter()
                ? userFullNameOrUsername(
                    displayName: response.quote.quoter.displayName,
                    username: response.quote.quoter.username,
                  )
                : null,
            'userAvatar': response.quote.hasQuoter()
                ? response.quote.quoter.avatarUrl
                : null,
            'gigId': widget.gigId,
          },
        );
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.hiredSuccessMessage)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? context.l10n.failedToHire)),
      );
    }
  }

  void _openChat(gigv1.Quote quote) {
    context.push(
      AppRoutes.chat,
      extra: {
        'conversationId': quote.conversationId,
        'otherUserId': quote.quoterId,
        'userName': quote.hasQuoter()
            ? userFullNameOrUsername(
                displayName: quote.quoter.displayName,
                username: quote.quoter.username,
              )
            : null,
        'userAvatar': quote.hasQuoter() ? quote.quoter.avatarUrl : null,
        'gigId': widget.gigId,
      },
    );
  }
}

class _QuoteTile extends StatelessWidget {
  const _QuoteTile({
    required this.quote,
    required this.acceptedPrice,
    required this.quoteCurrency,
    required this.onAccept,
    required this.onReject,
    required this.onHire,
    this.onChat,
  });

  final gigv1.Quote quote;
  final int acceptedPrice;
  final String quoteCurrency;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onHire;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final status = quote.status;
    final isPending = status == gigv1.QuoteStatus.QUOTE_STATUS_PENDING;
    final isAccepted = status == gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED;
    final isHired = status == gigv1.QuoteStatus.QUOTE_STATUS_HIRED;

    final quoterName = quote.hasQuoter()
        ? userFullNameOrUsername(
            displayName: quote.quoter.displayName,
            username: quote.quoter.username,
          )
        : context.l10n.quoterLabel;

    final effectiveAmount = (isHired && acceptedPrice > 0)
        ? acceptedPrice
        : quote.amount.toInt();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  backgroundImage:
                      quote.hasQuoter() && quote.quoter.avatarUrl.isNotEmpty
                      ? VihiImage.provider(
                          SafeUrl.sanitizeNetworkUrl(quote.quoter.avatarUrl) ??
                              '',
                        )
                      : null,
                  child:
                      !(quote.hasQuoter() && quote.quoter.avatarUrl.isNotEmpty)
                      ? const Icon(
                          Iconsax.user_copy,
                          color: Color(0xFF9CA3AF),
                          size: 20,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quoterName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatMinorCurrencyAmount(
                          effectiveAmount,
                          quote.currency.isNotEmpty
                              ? quote.currency
                              : quoteCurrency,
                        ),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (_trustSignalLabel(context, quote) != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            _trustSignalLabel(context, quote)!,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _quoteStatusLabel(context, status),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            if (quote.pitch.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                quote.pitch,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (isPending || isAccepted || isHired) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (isPending) ...[
                    OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: Text(context.l10n.gigDetailsReject),
                    ),
                    FilledButton(
                      onPressed: onAccept,
                      child: Text(context.l10n.quoteActionShortlist),
                    ),
                  ],
                  if (isAccepted)
                    FilledButton(
                      onPressed: onHire,
                      child: Text(context.l10n.gigDetailsHire),
                    ),
                  if ((isAccepted || isHired) && onChat != null)
                    FilledButton.icon(
                      onPressed: onChat,
                      icon: const Icon(Iconsax.message_text_1_copy, size: 18),
                      label: Text(context.l10n.chatAction),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _quoteStatusLabel(BuildContext context, gigv1.QuoteStatus status) {
    switch (status) {
      case gigv1.QuoteStatus.QUOTE_STATUS_PENDING:
        return context.l10n.quotesStatusPending;
      case gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED:
        return context.l10n.quotesStatusAccepted;
      case gigv1.QuoteStatus.QUOTE_STATUS_REJECTED:
        return context.l10n.quotesStatusRejected;
      case gigv1.QuoteStatus.QUOTE_STATUS_HIRED:
        return context.l10n.quotesStatusHired;
      case gigv1.QuoteStatus.QUOTE_STATUS_WITHDRAWN:
        return context.l10n.quotesStatusWithdrawn;
      default:
        return '—';
    }
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white12 : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: isDark ? Colors.white70 : const Color(0xFF4B5563),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuotesSummaryBox extends StatelessWidget {
  const _QuotesSummaryBox({required this.quoteCount, required this.quoters});
  final int quoteCount;
  final List<dynamic> quoters;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFFFFF7F2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white38 : const Color(0xFFFFEAD9),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (quoters.isNotEmpty) ...[
                _AvatarsStack(quoters: quoters, totalCount: quoteCount),
                const SizedBox(width: 12),
              ],
              if (quoters.isEmpty && quoteCount > 0)
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF7A51),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Iconsax.tag, color: Colors.white, size: 16),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            quoteCount > 0
                ? '$quoteCount professionals have placed quotes'
                : 'No quotes placed yet',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF111827),
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarsStack extends StatelessWidget {
  const _AvatarsStack({required this.quoters, required this.totalCount});
  final List<dynamic> quoters;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayQuoters = quoters.take(3).toList();
    final extra = totalCount - displayQuoters.length;
    final double stackWidth = displayQuoters.isEmpty
        ? 0
        : displayQuoters.length * 28.0 + (extra > 0 ? 40.0 : 12.0);

    return SizedBox(
      height: 40,
      width: stackWidth,
      child: Stack(
        children: [
          for (int i = 0; i < displayQuoters.length; i++)
            Positioned(
              left: i * 28.0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child:
                      (displayQuoters[i].avatarUrl != null &&
                          displayQuoters[i].avatarUrl.isNotEmpty)
                      ? VihiImage(
                          url:
                              SafeUrl.sanitizeNetworkUrl(
                                displayQuoters[i].avatarUrl,
                              ) ??
                              '',
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 36,
                          height: 36,
                          color: isDark
                              ? Colors.white24
                              : const Color(0xFFF3F4F6),
                          child: Center(
                            child: Icon(
                              Iconsax.user_copy,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF9CA3AF),
                              size: 20,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          if (extra > 0)
            Positioned(
              left: displayQuoters.length * 28.0,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    '+$extra',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white70 : const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GigDetailSheet extends ConsumerWidget {
  const _GigDetailSheet({required this.gigId, this.forceDarkMode = false});
  final String gigId;
  final bool forceDarkMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark =
        forceDarkMode || Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: GigDetailScreen(
              gigId: gigId,
              isBottomSheet: true,
              forceDarkMode: forceDarkMode,
            ),
          ),
        ],
      ),
    );
  }
}

String? _trustSignalLabel(BuildContext context, gigv1.Quote quote) {
  if (!quote.hasQuoter()) return null;
  final quoter = quote.quoter;
  final parts = <String>[];
  if (quoter.hasAvgRating() && quoter.avgRating > 0) {
    parts.add(
      context.l10n.quoteRatingLabel(quoter.avgRating.toStringAsFixed(1)),
    );
  }
  if (quoter.hasCompletedGigs() && quoter.completedGigs > 0) {
    parts.add(context.l10n.completedGigsCount(quoter.completedGigs));
  }
  if (parts.isEmpty) return null;
  return parts.join(' · ');
}
