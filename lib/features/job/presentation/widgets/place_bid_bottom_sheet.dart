import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../interaction/presentation/video_interaction_overrides.dart';
import '../../../../core/network/action_queue_service.dart';

import '../../../../shared/widgets/vihi_text_field.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/job_repository.dart';
import '../providers/job_providers.dart';

/// Shows a bottom sheet with job information and a form to place a bid.
/// Displays quota (bids left today) and disables submit when quota is 0 or user is the poster.
void showPlaceBidBottomSheet(
  BuildContext context,
  WidgetRef ref,
  String jobId, {
  String? videoId,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: _PlaceBidSheetContent(jobId: jobId, videoId: videoId),
    ),
  );
}

class _PlaceBidSheetContent extends ConsumerStatefulWidget {
  const _PlaceBidSheetContent({required this.jobId, this.videoId});

  final String jobId;
  final String? videoId;

  @override
  ConsumerState<_PlaceBidSheetContent> createState() =>
      _PlaceBidSheetContentState();
}

class _PlaceBidSheetContentState extends ConsumerState<_PlaceBidSheetContent> {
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
    final jobAsync = ref.watch(jobDetailProvider(widget.jobId));
    final quotaAsync = ref.watch(bidQuotaProvider);
    final auth = ref.watch(authStateProvider).value;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: jobAsync.when(
        data: (result) {
          if (result == null || !result.isSuccess || result.data?.job == null) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                result?.error ?? 'Job not found',
                textAlign: TextAlign.center,
              ),
            );
          }
          final response = result.data as jobv1.GetJobResponse;
          final job = response.job;
          final isPoster = auth?.user?.id == job.posterId;
          final isOpen = job.status == jobv1.JobStatus.JOB_STATUS_OPEN;
          final remaining =
              quotaAsync.hasValue &&
                  quotaAsync.value!.isSuccess &&
                  quotaAsync.value!.data != null
              ? (quotaAsync.value!.data as jobv1.GetMyBidQuotaResponse)
                    .quota
                    .remaining
              : 0;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (job.description.isNotEmpty &&
                  job.description.trim() != job.title.trim()) ...[
                const SizedBox(height: 8),
                Text(
                  job.description.trim().startsWith(job.title.trim())
                      ? job.description
                          .trim()
                          .substring(job.title.trim().length)
                          .trim()
                      : job.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(
                    label:
                        '${job.totalBidCount} bid${job.totalBidCount == 1 ? '' : 's'}',
                  ),
                  if (job.currency.isNotEmpty && job.estimatedPrice.toInt() > 0)
                    _Chip(
                      label: '${job.currency} ${job.estimatedPrice.toInt()}',
                    ),
                ],
              ),
              const SizedBox(height: 20),
              if (isPoster)
                Text(
                  'You posted this job. View bids from the job detail.',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else if (!isOpen)
                Text(
                  'Bidding is closed for this job.',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else ...[
                if (quotaAsync.hasValue && quotaAsync.value!.isSuccess)
                  Text(
                    'Bids left today: $remaining',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (remaining <= 0 && quotaAsync.hasValue) ...[
                  const SizedBox(height: 8),
                  Text(
                    'You have no bids left today. Try again tomorrow.',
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
                    labelText: 'Amount (INR)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pitchController,
                  maxLines: 3,
                  maxLength: _maxPitchLength,
                  decoration: VihiInputDecorations.standard(
                    context,
                    labelText: 'Pitch (optional)',
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: remaining <= 0 || !isOpen
                        ? null
                        : () => _submitBid(context),
                    child: const Text('Submit bid'),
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

  Future<void> _submitBid(BuildContext context) async {
    final pitch = _pitchController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      }
      return;
    }
    if (pitch.length > _maxPitchLength) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Pitch is too long')));
      }
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();

    // Optimistic UI update
    if (widget.videoId != null) {
      final jobAsync = ref.read(jobDetailProvider(widget.jobId));
      final currentBidCount = jobAsync.value?.data is jobv1.GetJobResponse
          ? (jobAsync.value!.data as jobv1.GetJobResponse).job.totalBidCount
          : 0;
      ref
          .read(videoInteractionOverridesProvider.notifier)
          .incrementBidCount(widget.videoId!, currentCount: currentBidCount);
    }

    final connectivity = await Connectivity().checkConnectivity();
    final isOnline = connectivity.any((r) => r != ConnectivityResult.none);

    if (!isOnline) {
      // Offline: queue it
      await ref
          .read(actionQueueServiceProvider)
          .queueAction(
            videoId:
                widget.videoId ?? widget.jobId, // Use jobId if videoId missing
            actionType: 'place_bid',
            payload: {
              'jobId': widget.jobId,
              'amount': amount,
              'pitch': pitch.isEmpty ? null : pitch,
            },
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bid will be placed when online')),
        );
      }
      return;
    }

    final repo = ref.read(jobRepositoryProvider);
    final res = await repo.placeBid(
      jobId: widget.jobId,
      amount: amount,
      pitch: pitch.isEmpty ? null : pitch,
    );
    if (!context.mounted) return;
    if (res.isSuccess) {
      ref.invalidate(jobDetailProvider(widget.jobId));
      ref.invalidate(jobBidsProvider(widget.jobId));
      ref.invalidate(bidQuotaProvider);
      ref.invalidate(myBidsProvider);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Bid placed successfully')));
    } else {
      final err = res.error ?? 'Failed to place bid';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            err.toLowerCase().contains('not found')
                ? 'Source video is unavailable. This job can no longer accept bids.'
                : err,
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
