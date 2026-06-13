import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';

import '../../../interaction/presentation/content_interaction_overrides.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/util/server_convergence.dart';
import '../../../../core/util/currency_format.dart';

import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../quotes/data/quotes_cache.dart';
import '../../../localized_content/domain/localized_text_for_mode.dart';
import '../../../localized_content/presentation/providers/localized_content_display_mode_provider.dart';
import '../../../localized_content/presentation/widgets/localized_translation_edge_tag.dart';
import '../../data/repositories/gig_repository.dart';
import '../providers/gig_providers.dart';
import 'gig_type_visuals.dart';
import '../screens/quote_sent_screen.dart';

/// Shows a bottom sheet with gig information and a form to place a quote.
/// Displays quota (quotes left today) and disables submit when quota is 0 or user is the poster.
void showPlaceQuoteBottomSheet(
  BuildContext context,
  WidgetRef ref,
  String gigId, {
  String? contentId,
  String? recipientName,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useRootNavigator: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: _PlaceQuoteSheetScaffold(
          gigId: gigId,
          contentId: contentId,
          recipientName: recipientName,
        ),
      ),
    ),
  );
}

class _PlaceQuoteSheetScaffold extends StatefulWidget {
  const _PlaceQuoteSheetScaffold({
    required this.gigId,
    this.contentId,
    this.recipientName,
  });

  final String gigId;
  final String? contentId;
  final String? recipientName;

  @override
  State<_PlaceQuoteSheetScaffold> createState() =>
      _PlaceQuoteSheetScaffoldState();
}

class _PlaceQuoteSheetScaffoldState extends State<_PlaceQuoteSheetScaffold> {
  bool _isQuoteSent = false;

  void _handleQuoteSentStateChanged(bool value) {
    if (_isQuoteSent == value) return;
    setState(() => _isQuoteSent = value);
  }

  @override
  Widget build(BuildContext context) {
    return _PlaceQuoteSheetFrame(
      gigId: widget.gigId,
      forceDarkMode: true,
      showTranslationTag: !_isQuoteSent,
      child: _PlaceQuoteSheetContent(
        gigId: widget.gigId,
        contentId: widget.contentId,
        recipientName: widget.recipientName,
        onQuoteSentStateChanged: _handleQuoteSentStateChanged,
      ),
    );
  }
}

class _PlaceQuoteSheetFrame extends ConsumerWidget {
  const _PlaceQuoteSheetFrame({
    required this.gigId,
    required this.child,
    this.forceDarkMode = false,
    this.showTranslationTag = true,
  });

  final String gigId;
  final Widget child;
  final bool forceDarkMode;
  final bool showTranslationTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark =
        forceDarkMode || Theme.of(context).brightness == Brightness.dark;
    final hasTranslatedGigText = ref
        .watch(gigDetailProvider(gigId))
        .maybeWhen(
          data: (result) {
            if (result == null ||
                !result.isSuccess ||
                result.data?.gig == null) {
              return false;
            }
            final response = result.data as gigv1.GetGigResponse;
            final gig = response.gig;
            return (gig.hasTitle() && localizedHasTranslatedText(gig.title)) ||
                (gig.hasDescription() &&
                    localizedHasTranslatedText(gig.description));
          },
          orElse: () => false,
        );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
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
                Flexible(
                  fit: FlexFit.loose,
                  child: forceDarkMode
                      ? Theme(
                          data: AppTheme.darkTheme(
                            Localizations.localeOf(context),
                          ),
                          child: child,
                        )
                      : child,
                ),
              ],
            ),
            if (showTranslationTag && hasTranslatedGigText)
              const Positioned(
                top: 34,
                right: 0,
                child: LocalizedTranslationEdgeTag(visible: true),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlaceQuoteSheetContent extends ConsumerStatefulWidget {
  const _PlaceQuoteSheetContent({
    required this.gigId,
    this.contentId,
    this.recipientName,
    this.onQuoteSentStateChanged,
  });

  final String gigId;
  final String? contentId;
  final String? recipientName;
  final ValueChanged<bool>? onQuoteSentStateChanged;

  @override
  ConsumerState<_PlaceQuoteSheetContent> createState() =>
      _PlaceQuoteSheetContentState();
}

class _PlaceQuoteSheetContentState
    extends ConsumerState<_PlaceQuoteSheetContent> {
  static const int _maxPitchLength = 1000;
  final _amountController = TextEditingController();
  final _pitchController = TextEditingController();
  bool _isSubmitting = false;
  QuoteSentArguments? _successArguments;

  @override
  void dispose() {
    _amountController.dispose();
    _pitchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final successArguments = _successArguments;
    if (successArguments != null) {
      return QuoteSentSheetBody(
        arguments: successArguments,
        primaryButtonLabel: context.l10n.close,
        showHandle: false,
        darkSurface: true,
        onPrimaryPressed: () =>
            Navigator.of(context, rootNavigator: true).pop(),
        onSeePost: successArguments.contentId == null
            ? null
            : () {
                final router = GoRouter.of(context);
                Navigator.of(context, rootNavigator: true).pop();
                router.push(
                  AppRoutes.videoShareWith(successArguments.contentId!),
                );
              },
      );
    }

    final gigAsync = ref.watch(gigDetailProvider(widget.gigId));
    final quotaAsync = ref.watch(quoteQuotaProvider);
    final auth = ref.watch(authStateProvider).value;
    final localizedContentMode = ref.watch(
      localizedContentDisplayModeValueProvider,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: gigAsync.when(
        data: (result) {
          if (result == null || !result.isSuccess || result.data?.gig == null) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                result?.error ?? context.l10n.gigNotFound,
                textAlign: TextAlign.center,
              ),
            );
          }
          final response = result.data as gigv1.GetGigResponse;
          final gig = response.gig;
          final gigTitle = gig.hasTitle()
              ? localizedTextForMode(gig.title, localizedContentMode)
              : '';
          final gigDescription = gig.hasDescription()
              ? localizedTextForMode(gig.description, localizedContentMode)
              : '';
          final gigTypeStyle = gigTypeVisualStyle(gig.gigType);
          final isClient = auth?.user?.id == gig.clientId;
          final isOpen = gig.status == gigv1.GigStatus.GIG_STATUS_OPEN;
          // Verification gate is server-authoritative (GetGigResponse.quote_block_reason)
          // so the client no longer re-derives the selfie/Aadhaar policy. Falls back to
          // the quote form when the server didn't signal a verification block (older
          // server, or eligible pro).
          final blockReason = response.quoteBlockReason;
          final verificationKind = _verificationKindFromReason(blockReason);
          final remaining =
              quotaAsync.hasValue &&
                  quotaAsync.value!.isSuccess &&
                  quotaAsync.value!.data != null
              ? (quotaAsync.value!.data as gigv1.GetMyQuoteQuotaResponse)
                    .quota
                    .remaining
              : 0;

          final sheetContent = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                gigTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (gigDescription.isNotEmpty &&
                  gigDescription.trim() != gigTitle.trim()) ...[
                const SizedBox(height: 8),
                Text(
                  gigDescription,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(label: context.l10n.gigQuoteCount(gig.totalQuoteCount)),
                  if (gigTypeStyle != null)
                    _Chip(
                      label: gigTypeStyle.label(context.l10n),
                      icon: gigTypeStyle.icon,
                      backgroundColor: gigTypeStyle.color.withValues(
                        alpha: 0.08,
                      ),
                      foregroundColor: gigTypeStyle.color,
                      borderColor: gigTypeStyle.color.withValues(alpha: 0.3),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              if (isClient)
                Text(
                  context.l10n.gigPostedByYou,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else if (!isOpen)
                Text(
                  context.l10n.gigQuotedingClosed,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else if (blockReason ==
                  gigv1
                      .QuoteBlockReason
                      .QUOTE_BLOCK_REASON_ALREADY_QUOTED)
                Text(
                  context.l10n.quoteAlreadyPlacedNotice,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else if (verificationKind != null)
                _QuoteVerificationRequiredPanel(
                  kind: verificationKind,
                  onVerify: () {
                    final router = GoRouter.of(context);
                    Navigator.of(context, rootNavigator: true).pop();
                    ref.invalidate(gigDetailProvider(widget.gigId));
                    router.push(_verificationRouteFor(verificationKind));
                  },
                )
              else ...[
                if (quotaAsync.hasValue && quotaAsync.value!.isSuccess)
                  Text(
                    context.l10n.quotesLeftToday(remaining),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (remaining <= 0 && quotaAsync.hasValue) ...[
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.noQuotesLeftToday,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: context.l10n.quoteAmountLabel,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pitchController,
                  maxLines: 3,
                  maxLength: _maxPitchLength,
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: context.l10n.quotePitchLabel,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: remaining <= 0 || !isOpen || _isSubmitting
                        ? null
                        : _submitQuote,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(context.l10n.submitQuoteAction),
                  ),
                ),
              ],
            ],
          );
          return sheetContent;
        },
        loading: () => const Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: VihiSkeletonGroup(child: VihiSkeletonQuoteCard()),
        ),
        error: (err, _) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(err.toString(), textAlign: TextAlign.center),
        ),
      ),
    );
  }

  Future<void> _submitQuote() async {
    if (_isSubmitting) return;
    final pitch = _pitchController.text.trim();
    final amountWholeUnits = int.tryParse(_amountController.text.trim());
    if (amountWholeUnits == null || amountWholeUnits <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.enterValidAmount)));
      return;
    }
    if (pitch.length > _maxPitchLength) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.pitchTooLong)));
      return;
    }

    HapticFeedback.lightImpact();

    final gigSnapshot = ref.read(gigDetailProvider(widget.gigId));
    final gigResult = gigSnapshot.asData?.value;
    final gigResponse = gigResult?.data is gigv1.GetGigResponse
        ? gigResult!.data as gigv1.GetGigResponse
        : null;
    final currencyCode = canonicalCurrencyCode(gigResponse?.gig.currency);
    if (currencyCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.gigCurrencyUnavailable)),
      );
      return;
    }
    final amountMinorUnits = wholeUnitsToMinorUnits(
      amountWholeUnits,
      currency: currencyCode,
    );
    final formattedAmount = formatMinorCurrencyAmount(
      amountMinorUnits,
      currencyCode,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => _ConfirmQuoteDialog(
        formattedAmount: formattedAmount,
        currencyCode: currencyCode,
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSubmitting = true);

    final repo = ref.read(gigRepositoryProvider);
    final res = await repo.placeQuote(
      gigId: widget.gigId,
      amount: amountMinorUnits,
      pitch: pitch.isEmpty ? null : pitch,
    );
    if (!mounted) return;
    if (res.isSuccess) {
      final placedQuoteId = res.data is gigv1.PlaceQuoteResponse
          ? (res.data as gigv1.PlaceQuoteResponse).quote.id.trim()
          : '';
      await invalidateQuotesCacheForCurrentViewer(ref, gigId: widget.gigId);
      ref.invalidate(gigDetailProvider(widget.gigId));
      ref.invalidate(gigQuotesProvider(widget.gigId));
      ref.invalidate(quoteQuotaProvider);
      ref.invalidate(myQuotesProvider);
      final convergence = placedQuoteId.isEmpty
          ? const ServerConvergenceResult<gigv1.Quote>(
              value: null,
              converged: true,
              attempts: 0,
            )
          : await _waitForQuoteVisibility(repo, placedQuoteId);
      if (!mounted) return;
      if (widget.contentId != null && convergence.converged) {
        final gigAsync = ref.read(gigDetailProvider(widget.gigId));
        final currentQuoteCount = gigAsync.value?.data is gigv1.GetGigResponse
            ? (gigAsync.value!.data as gigv1.GetGigResponse).gig.totalQuoteCount
            : 0;
        ref
            .read(contentInteractionOverridesProvider.notifier)
            .incrementQuoteCount(
              widget.contentId!,
              currentCount: currentQuoteCount,
            );
      }
      setState(() {
        _isSubmitting = false;
        _successArguments = QuoteSentArguments(
          formattedAmount: formattedAmount,
          recipientName: widget.recipientName ?? 'the user',
          contentId: widget.contentId,
        );
      });
      widget.onQuoteSentStateChanged?.call(true);
      return;
    }

    final err = res.error ?? 'Failed to place quote';
    if (res.isVerificationRequired) {
      // Server tells us which verification is needed (x-vihi-required-verification);
      // default to selfie if the type is unrecognised.
      await _showVerificationRequiredDialog(
        _verificationKindFromRequired(res.requiredVerification) ??
            _QuoteVerificationKind.selfie,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      return;
    }
    await _showResultDialog(
      err.toLowerCase().contains('not found')
          ? context.l10n.quoteSourceUnavailable
          : context.l10n.quotePlaceError,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
  }

  Future<ServerConvergenceResult<gigv1.Quote>> _waitForQuoteVisibility(
    GigRepository repo,
    String quoteId,
  ) {
    return waitForServerConvergence<gigv1.Quote>(
      timeout: const Duration(seconds: 6),
      pollInterval: const Duration(milliseconds: 700),
      fetch: () async {
        final result = await repo.getMyQuotes(page: 1, pageSize: 20);
        if (!result.isSuccess || result.data == null) {
          return null;
        }
        for (final quote in result.data!.quotes) {
          if (quote.id == quoteId) return quote;
        }
        return null;
      },
      isConverged: (quote) => quote.id == quoteId,
    );
  }

  Future<void> _showVerificationRequiredDialog(_QuoteVerificationKind kind) {
    final isGovernmentId = kind == _QuoteVerificationKind.governmentId;
    final title = isGovernmentId
        ? context.l10n.quoteAadhaarVerificationRequiredTitle
        : context.l10n.quoteSelfieVerificationRequiredTitle;
    final body = isGovernmentId
        ? context.l10n.quoteAadhaarVerificationRequiredMessage
        : context.l10n.quoteSelfieVerificationRequiredMessage;

    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.ok),
          ),
          FilledButton(
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.of(dialogContext).pop();
              Navigator.of(context, rootNavigator: true).pop();
              ref.invalidate(gigDetailProvider(widget.gigId));
              router.push(_verificationRouteFor(kind));
            },
            child: Text(context.l10n.verifyNow),
          ),
        ],
      ),
    );
  }

  Future<void> _showResultDialog(String message) {
    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final resolvedBackgroundColor =
        backgroundColor ??
        Theme.of(context).colorScheme.surfaceContainerHighest;
    final resolvedForegroundColor =
        foregroundColor ?? Theme.of(context).textTheme.labelMedium?.color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: resolvedBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: resolvedForegroundColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: resolvedForegroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Which identity verification the server says a pro must complete before
/// quoting. The verification *policy* lives server-side (GetGigResponse and the
/// PlaceQuote error metadata); the client only maps the signal to copy + route.
enum _QuoteVerificationKind { selfie, governmentId }

_QuoteVerificationKind? _verificationKindFromReason(gigv1.QuoteBlockReason reason) {
  switch (reason) {
    case gigv1.QuoteBlockReason.QUOTE_BLOCK_REASON_SELFIE_VERIFICATION_REQUIRED:
      return _QuoteVerificationKind.selfie;
    case gigv1
        .QuoteBlockReason
        .QUOTE_BLOCK_REASON_GOVERNMENT_ID_VERIFICATION_REQUIRED:
      return _QuoteVerificationKind.governmentId;
    default:
      return null;
  }
}

_QuoteVerificationKind? _verificationKindFromRequired(String? requiredVerification) {
  switch (requiredVerification) {
    case 'government_id':
      return _QuoteVerificationKind.governmentId;
    case 'selfie_liveness':
      return _QuoteVerificationKind.selfie;
    default:
      return null;
  }
}

String _verificationRouteFor(_QuoteVerificationKind kind) =>
    kind == _QuoteVerificationKind.governmentId
    ? AppRoutes.governmentIdVerification
    : AppRoutes.selfieVerification;

class _QuoteVerificationRequiredPanel extends StatelessWidget {
  const _QuoteVerificationRequiredPanel({
    required this.kind,
    required this.onVerify,
  });

  final _QuoteVerificationKind kind;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isGovernmentId = kind == _QuoteVerificationKind.governmentId;
    final title = isGovernmentId
        ? l10n.quoteAadhaarVerificationRequiredTitle
        : l10n.quoteSelfieVerificationRequiredTitle;
    final message = isGovernmentId
        ? l10n.quoteAadhaarVerificationRequiredMessage
        : l10n.quoteSelfieVerificationPanelMessage;
    final icon = isGovernmentId
        ? Icons.badge_outlined
        : Icons.face_retouching_natural_outlined;
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onVerify,
              child: Text(context.l10n.verifyNow),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmQuoteDialog extends StatelessWidget {
  final String formattedAmount;
  final String currencyCode;

  const _ConfirmQuoteDialog({
    required this.formattedAmount,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final maxDialogHeight = MediaQuery.sizeOf(context).height * 0.85;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 340, maxHeight: maxDialogHeight),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(false),
                    child: const Icon(
                      Icons.close,
                      color: Colors.grey,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF16D34),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      currencySymbolForCode(currencyCode),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    context.l10n.confirmYourQuote,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF212529),
                      height: 1.4,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.titleLarge?.fontFamily,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 16,
                        color: const Color(0xFF6C757D),
                        height: 1.6,
                        letterSpacing: 16 * 0.02,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.titleLarge?.fontFamily,
                      ),
                      children: [
                        TextSpan(text: context.l10n.quoteConfirmPrefix),
                        TextSpan(
                          text: ' $formattedAmount ',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF212529),
                          ),
                        ),
                        TextSpan(text: context.l10n.quoteConfirmSuffix),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF16D34),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      context.l10n.submitQuoteAction,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(
                    context.l10n.cancel,
                    style: TextStyle(
                      color: const Color(0xFFF16D34),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                      letterSpacing: 16 * 0.05,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.titleLarge?.fontFamily,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
