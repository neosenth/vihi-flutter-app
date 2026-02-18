import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../data/repositories/job_repository.dart';

/// Fetches a single job by ID.
final jobDetailProvider = FutureProvider.autoDispose
    .family<JobResult<jobv1.GetJobResponse>?, String>((ref, jobId) async {
  if (jobId.isEmpty) return null;
  final repo = ref.watch(jobRepositoryProvider);
  return repo.getJob(jobId);
});

/// Fetches current user's bid quota (bids left today).
final bidQuotaProvider =
    FutureProvider.autoDispose<JobResult<jobv1.GetMyBidQuotaResponse>?>((ref) async {
  final repo = ref.watch(jobRepositoryProvider);
  return repo.getMyBidQuota();
});

/// Fetches bids for a job (for poster: list of bids with Accept/Reject/Hire).
final jobBidsProvider = FutureProvider.autoDispose
    .family<JobResult<jobv1.GetJobBidsResponse>?, String>((ref, jobId) async {
  if (jobId.isEmpty) return null;
  final repo = ref.watch(jobRepositoryProvider);
  return repo.getJobBids(jobId);
});
