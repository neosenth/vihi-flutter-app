import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/network/media_token_provider.dart';
import 'package:vihi/core/network/media_url.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/router/chat_route_args.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/util/currency_format.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../data/repositories/gig_repository.dart';
import '../widgets/gig_urgency_badge.dart';
import '../../../quotes/data/quotes_cache.dart';
import '../../../quotes/presentation/providers/quotes_hub_providers.dart';
import '../providers/gig_providers.dart';

class ViewQuoteScreen extends ConsumerStatefulWidget {
  const ViewQuoteScreen({super.key, required this.quoteId});

  final String quoteId;

  @override
  ConsumerState<ViewQuoteScreen> createState() => _ViewQuoteScreenState();
}

class _ViewQuoteScreenState extends ConsumerState<ViewQuoteScreen> {
  late Future<_QuoteViewData> _future;
  bool _actionInFlight = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_QuoteViewData> _load() async {
    final repo = ref.read(gigRepositoryProvider);
    final result = await repo.getQuoteDetailView(widget.quoteId);
    if (!result.isSuccess || result.data?.view == null) {
      throw _QuoteLoadError(result.error ?? 'Unable to load quote');
    }
    return _QuoteViewData(result.data!.view);
  }

  Future<void> _reload() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_QuoteViewData>(
      future: _future,
      builder: (context, snapshot) {
        final view = snapshot.data?.view;
        return Scaffold(
          backgroundColor: AppColors.backgroundSecondary,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text(
              context.l10n.viewQuoteTitle,
              style: context.appTypography.h6.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          bottomNavigationBar: view == null
              ? null
              : _buildBottomBar(context, view),
          body: Builder(
            builder: (context) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              }
              if (snapshot.hasError || view == null) {
                final error = snapshot.error;
                final message = error is _QuoteLoadError
                    ? error.message
                    : 'Unable to load quote';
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
                          onPressed: () {
                            setState(() {
                              _future = _load();
                            });
                          },
                          child: Text(context.l10n.tryAgain),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      18,
                      16,
                      _bottomBarHeight(view.actionState) + 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                view.gigTitle,
                                style: context.appTypography.h4.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  height: 1.15,
                                ),
                              ),
                            ),
                            if (_showsUrgencyBadge(view))
                              _urgencyPill(view.urgency),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _descriptionCard(context, view),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _infoPill(
                                icon: Icons.location_on_outlined,
                                label: view.locationLabel.trim().isEmpty
                                    ? '-'
                                    : view.locationLabel,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _infoPill(
                                icon: Icons.schedule_outlined,
                                label:
                                    formatCompactRelativeOrDateFromUnixSecondsForContext(
                                      context,
                                      view.createdAt.toInt(),
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        _quoteCard(context, view),
                      ],
                    ),
                  ),
                  if (view.contentId.trim().isNotEmpty)
                    Positioned(
                      top: 150,
                      right: 16,
                      child: GestureDetector(
                        onTap: () => _openOriginal(view.contentId),
                        child: _overlayPill(context.l10n.viewQuoteSeeOriginal),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _descriptionCard(BuildContext context, gigv1.QuoteDetailView view) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.quoteDetailsGigDescription.toUpperCase(),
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
                  view.gigDescription,
                  style: context.appTypography.bodyLarge.copyWith(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    height: 1.55,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: view.contentId.trim().isEmpty
                    ? null
                    : () => _openOriginal(view.contentId),
                child: _gigMediaThumb(view.gigMediaUrl),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quoteCard(BuildContext context, gigv1.QuoteDetailView view) {
    final quoter = view.quoter;
    final rating = view.quoterRatingSummary;
    final completedGigs = rating.completedGigsAsPro.toInt();

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _quoterAvatar(quoter.avatarUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quoter.displayName.trim().isNotEmpty
                          ? quoter.displayName
                          : quoter.username,
                      style: context.appTypography.h6.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final badge in view.badges)
                          _quoteBadge(context, badge),
                        if (completedGigs > 0)
                          _metaPill('${completedGigs.toString()} gigs'),
                      ],
                    ),
                  ],
                ),
              ),
              if (rating.totalRatings > 0) _ratingPill(rating.avgRating),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  view.quote.pitch.trim().isEmpty ? '-' : view.quote.pitch,
                  style: context.appTypography.bodyMedium.copyWith(
                    fontSize: 14,
                    height: 1.45,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _priceLabel(view.quote.amount.toInt(), view.quote.currency),
                    style: context.appTypography.h4.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.viewQuoteQuotedPrice,
                    style: context.appTypography.bodySmall.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget? _buildBottomBar(BuildContext context, gigv1.QuoteDetailView view) {
    switch (view.actionState) {
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_PENDING:
        return SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _actionInFlight
                      ? null
                      : () => _handleReject(view.quoteId, view.gigId),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 54),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(context.l10n.reject),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: FilledButton(
                  onPressed: _actionInFlight
                      ? null
                      : () => _handleAccept(view.quoteId, view.gigId),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 54),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(context.l10n.accept),
                ),
              ),
            ],
          ),
        );
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_MESSAGE:
        return SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: FilledButton(
            onPressed: _actionInFlight ? null : () => _handleMessage(view),
            style: FilledButton.styleFrom(
              minimumSize: const Size(64, 54),
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: Text(context.l10n.alertActionMessage),
          ),
        );
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_REJECTED:
        return _bottomStateBar(context.l10n.quoteHistoryRejected);
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_WITHDRAWN:
        return _bottomStateBar(context.l10n.viewQuoteWithdrawn);
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_UNSPECIFIED:
        return null;
    }
    return null;
  }

  Widget _bottomStateBar(String label) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: context.appTypography.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  double _bottomBarHeight(gigv1.QuoteDetailActionState actionState) {
    switch (actionState) {
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_PENDING:
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_MESSAGE:
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_REJECTED:
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_WITHDRAWN:
        return 92;
      case gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_UNSPECIFIED:
        return 0;
    }
    return 0;
  }

  Future<void> _handleAccept(String quoteId, String gigId) async {
    await _runAction(() async {
      final repo = ref.read(gigRepositoryProvider);
      final result = await repo.acceptQuote(quoteId: quoteId);
      if (!mounted) return;
      if (!result.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? context.l10n.failedToAcceptQuote),
          ),
        );
        return;
      }
      await _invalidateQuotesHubData(gigId);
      await _reload();
    });
  }

  Future<void> _handleReject(String quoteId, String gigId) async {
    await _runAction(() async {
      final repo = ref.read(gigRepositoryProvider);
      final result = await repo.rejectQuote(quoteId: quoteId);
      if (!mounted) return;
      if (!result.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? context.l10n.failedToRejectQuote),
          ),
        );
        return;
      }
      await _invalidateQuotesHubData(gigId);
      await _reload();
    });
  }

  Future<void> _handleMessage(gigv1.QuoteDetailView view) async {
    final conversationId = view.conversationId.trim();
    final otherUserId = view.quoter.userId.trim();
    if (conversationId.isEmpty && otherUserId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.chatPeerLoadFailed)));
      return;
    }
    context.push(
      AppRoutes.chat,
      extra: ChatRouteArgs(
        conversationId: conversationId.isEmpty ? null : conversationId,
        otherUserId: otherUserId.isEmpty ? null : otherUserId,
        hintDisplayName: view.quoter.displayName.trim().isNotEmpty
            ? view.quoter.displayName
            : view.quoter.username,
        hintAvatarUrl: view.quoter.avatarUrl.trim().isEmpty
            ? null
            : view.quoter.avatarUrl,
      ),
    );
  }

  void _openOriginal(String contentId) {
    final trimmed = contentId.trim();
    if (trimmed.isEmpty) return;
    context.push(AppRoutes.chatSharedVideoFeedWith(trimmed));
  }

  Future<void> _runAction(Future<void> Function() action) async {
    if (_actionInFlight) return;
    setState(() => _actionInFlight = true);
    try {
      await action();
    } finally {
      if (mounted) {
        setState(() => _actionInFlight = false);
      }
    }
  }

  Future<void> _invalidateQuotesHubData(String gigId) async {
    await invalidateQuotesCacheForCurrentViewer(ref, gigId: gigId);
    if (gigId.trim().isNotEmpty) {
      ref.invalidate(gigDetailProvider(gigId));
      ref.invalidate(gigQuotesProvider(gigId));
      ref.invalidate(receivedQuoteGigViewProvider(gigId));
    }
    ref.invalidate(receivedQuoteGigsProvider);
  }

  bool _showsUrgencyBadge(gigv1.QuoteDetailView view) {
    return view.urgency == gigv1.GigUrgency.GIG_URGENCY_URGENT ||
        view.urgency == gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY;
  }

  Widget _urgencyPill(gigv1.GigUrgency urgency) {
    return GigUrgencyBadge(
      urgency: urgency,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      fontSize: 13,
      iconSize: 15,
    );
  }

  Widget _overlayPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoPill({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gigMediaThumb(String rawUrl) {
    return _networkThumb(rawUrl, width: 86, height: 86);
  }

  Widget _quoterAvatar(String rawUrl) {
    final mediaToken = ref.watch(mediaTokenProvider);
    final sanitized = SafeUrl.sanitizeNetworkUrl(rawUrl);
    final resolved = sanitized == null
        ? null
        : _resolveMediaUrl(sanitized, mediaToken);
    return CircleAvatar(
      radius: 26,
      backgroundColor: AppColors.border,
      backgroundImage: resolved == null ? null : VihiImage.provider(resolved),
      child: resolved == null
          ? const Icon(Icons.person_outline, color: Colors.white)
          : null,
    );
  }

  Widget _networkThumb(
    String rawUrl, {
    required double width,
    required double height,
  }) {
    final mediaToken = ref.watch(mediaTokenProvider);
    final sanitized = SafeUrl.sanitizeNetworkUrl(rawUrl);
    final resolved = sanitized == null
        ? null
        : _resolveMediaUrl(sanitized, mediaToken);
    if (resolved == null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: Colors.white),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: width,
        height: height,
        child: VihiImage(
          url: resolved,
          fit: BoxFit.cover,
          placeholder: (_, _) => Container(color: AppColors.border),
          errorWidget: (_, _, _) => Container(
            color: AppColors.border,
            alignment: Alignment.center,
            child: const Icon(Icons.image_not_supported_outlined),
          ),
        ),
      ),
    );
  }

  String _priceLabel(int amount, String currency) {
    return formatMinorCurrencyAmount(amount, currency);
  }

  Widget _quoteBadge(BuildContext context, gigv1.QuoteBadge badge) {
    switch (badge) {
      case gigv1.QuoteBadge.QUOTE_BADGE_BEST_MATCH:
        return _metaPill(
          context.l10n.alertQuoteBestMatch,
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFF22424), Color(0xFF5D7DFF)],
          ),
          textColor: Colors.white,
        );
      case gigv1.QuoteBadge.QUOTE_BADGE_HIGHLY_RATED:
        return _metaPill(
          context.l10n.alertQuoteHighlyRated,
          backgroundColor: const Color(0xFFFFF4D6),
          textColor: const Color(0xFF7A5A00),
        );
      case gigv1.QuoteBadge.QUOTE_BADGE_UNSPECIFIED:
        return const SizedBox.shrink();
    }
    return const SizedBox.shrink();
  }

  Widget _metaPill(
    String label, {
    Color backgroundColor = const Color(0xFFF4F6F8),
    Color textColor = AppColors.textSecondary,
    Gradient? gradient,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: gradient == null ? backgroundColor : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _ratingPill(double rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7DA),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 18, color: Color(0xFFF7B500)),
          const SizedBox(width: 6),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  String? _resolveMediaUrl(String url, String? mediaToken) {
    if (!isMediaCdnUrl(url)) {
      return url;
    }
    if (mediaToken == null || mediaToken.isEmpty) {
      return null;
    }
    return addMediaTokenToCdnUrl(url, mediaToken);
  }
}

class _QuoteViewData {
  const _QuoteViewData(this.view);

  final gigv1.QuoteDetailView view;
}

class _QuoteLoadError implements Exception {
  const _QuoteLoadError(this.message);

  final String message;
}
