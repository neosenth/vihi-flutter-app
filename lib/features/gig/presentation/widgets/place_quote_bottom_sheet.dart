import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';

import '../../../interaction/presentation/content_interaction_overrides.dart';
import '../../../../core/network/action_queue_service.dart';

import '../../../../shared/widgets/vihi_text_field.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/gig_repository.dart';
import '../providers/gig_providers.dart';

/// Shows a bottom sheet with gig information and a form to place a quote.
/// Displays quota (quotes left today) and disables submit when quota is 0 or user is the poster.
void showPlaceQuoteBottomSheet(
  BuildContext context,
  WidgetRef ref,
  String gigId, {
  String? contentId,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: _PlaceQuoteSheetContent(gigId: gigId, contentId: contentId),
      ),
    ),
  );
}

class _PlaceQuoteSheetContent extends ConsumerStatefulWidget {
  const _PlaceQuoteSheetContent({required this.gigId, this.contentId});

  final String gigId;
  final String? contentId;

  @override
  ConsumerState<_PlaceQuoteSheetContent> createState() =>
      _PlaceQuoteSheetContentState();
}

class _PlaceQuoteSheetContentState extends ConsumerState<_PlaceQuoteSheetContent> {
  static const int _maxPitchLength = 1000;
  final _amountController = TextEditingController();
  final _pitchController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _pitchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gigAsync = ref.watch(gigDetailProvider(widget.gigId));
    final quotaAsync = ref.watch(quoteQuotaProvider);
    final auth = ref.watch(authStateProvider).value;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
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
          final isPoster = auth?.user?.id == gig.posterId;
          final isOpen = gig.status == gigv1.GigStatus.GIG_STATUS_OPEN;
          final remaining =
              quotaAsync.hasValue &&
                  quotaAsync.value!.isSuccess &&
                  quotaAsync.value!.data != null
              ? (quotaAsync.value!.data as gigv1.GetMyQuoteQuotaResponse)
                    .quota
                    .remaining
              : 0;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                gig.title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (gig.description.isNotEmpty &&
                  gig.description.trim() != gig.title.trim()) ...[
                const SizedBox(height: 8),
                Text(
                  gig.description.trim().startsWith(gig.title.trim())
                      ? gig.description
                            .trim()
                            .substring(gig.title.trim().length)
                            .trim()
                      : gig.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(label: context.l10n.gigQuoteCount(gig.totalQuoteCount)),
                  if (gig.currency.isNotEmpty && gig.estimatedPrice.toInt() > 0)
                    _Chip(
                      label: '${gig.currency} ${gig.estimatedPrice.toInt()}',
                    ),
                ],
              ),
              const SizedBox(height: 20),
              if (isPoster)
                Text(
                  context.l10n.gigPostedByYou,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else if (!isOpen)
                Text(
                  context.l10n.gigQuotedingClosed,
                  style: Theme.of(context).textTheme.bodyMedium,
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
                    onPressed: remaining <= 0 || !isOpen
                        ? null
                        : () => _submitQuote(context),
                    child: Text(context.l10n.submitQuoteAction),
                  ),
                ),
              ],
            ],
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (err, _) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(err.toString(), textAlign: TextAlign.center),
        ),
      ),
    );
  }

  Future<void> _submitQuote(BuildContext context) async {
    final pitch = _pitchController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.enterValidAmount)));
      }
      return;
    }
    if (pitch.length > _maxPitchLength) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.pitchTooLong)));
      }
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();

    // Optimistic UI update
    if (widget.contentId != null) {
      final gigAsync = ref.read(gigDetailProvider(widget.gigId));
      final currentQuoteCount = gigAsync.value?.data is gigv1.GetGigResponse
          ? (gigAsync.value!.data as gigv1.GetGigResponse).gig.totalQuoteCount
          : 0;
      ref
          .read(contentInteractionOverridesProvider.notifier)
          .incrementQuoteCount(widget.contentId!, currentCount: currentQuoteCount);
    }

    final connectivity = await Connectivity().checkConnectivity();
    final isOnline = connectivity.any((r) => r != ConnectivityResult.none);

    if (!isOnline) {
      // Offline: queue it
      await ref
          .read(actionQueueServiceProvider)
          .queueAction(
            subjectId:
                widget.contentId ??
                widget.gigId, // Use gigId if contentId missing
            actionType: 'place_quote',
            payload: {
              'gigId': widget.gigId,
              'amount': amount,
              'pitch': pitch.isEmpty ? null : pitch,
            },
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.quoteQueuedOffline)));
      }
      return;
    }

    final repo = ref.read(gigRepositoryProvider);
    final res = await repo.placeQuote(
      gigId: widget.gigId,
      amount: amount,
      pitch: pitch.isEmpty ? null : pitch,
    );
    if (!context.mounted) return;
    if (res.isSuccess) {
      ref.invalidate(gigDetailProvider(widget.gigId));
      ref.invalidate(gigQuotesProvider(widget.gigId));
      ref.invalidate(quoteQuotaProvider);
      ref.invalidate(myQuotesProvider);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.quotePlacedSuccess)));
    } else {
      final err = res.error ?? 'Failed to place quote';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            err.toLowerCase().contains('not found')
                ? context.l10n.quoteSourceUnavailable
                : context.l10n.quotePlaceError,
          ),
        ),
      );
    }
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
