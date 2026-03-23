import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as commonv1;
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;
import 'package:vihi_api/job/v1/job.connect.client.dart';

import '../../../../core/network/api_client.dart';

/// Result wrapper for job operations.
class JobResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  JobResult.success(this.data) : error = null, isSuccess = true;

  JobResult.failure(this.error) : data = null, isSuccess = false;
}

/// Repository for job service (CreateJob, GetJob, PlaceBid, GetJobBids, etc.).
class JobRepository {
  JobRepository(this._transport);

  final connect.Transport _transport;

  JobServiceClient get _client => JobServiceClient(_transport);

  Future<JobResult<jobv1.GetJobResponse>> getJob(String jobId) async {
    try {
      final response = await _client.getJob(jobv1.GetJobRequest(jobId: jobId));
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.PlaceBidResponse>> placeBid({
    required String jobId,
    required int amount,
    String? pitch,
    int? startDate,
    int? completionDate,
  }) async {
    try {
      final request = jobv1.PlaceBidRequest(
        jobId: jobId,
        amount: Int64(amount),
        pitch: pitch ?? '',
        startDate: Int64(startDate ?? 0),
        completionDate: Int64(completionDate ?? 0),
      );
      final response = await _client.placeBid(request);
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.GetMyBidQuotaResponse>> getMyBidQuota() async {
    try {
      final response = await _client.getMyBidQuota(
        jobv1.GetMyBidQuotaRequest(),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.GetMyJobPostingQuotaResponse>>
  getMyJobPostingQuota() async {
    try {
      final response = await _client.getMyJobPostingQuota(
        jobv1.GetMyJobPostingQuotaRequest(),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.ReserveJobPostSlotResponse>>
  reserveJobPostSlot() async {
    try {
      final response = await _client.reserveJobPostSlot(
        jobv1.ReserveJobPostSlotRequest(),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.ReleaseJobPostSlotResponse>> releaseJobPostSlot(
    String reservationId,
  ) async {
    try {
      final response = await _client.releaseJobPostSlot(
        jobv1.ReleaseJobPostSlotRequest(reservationId: reservationId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.GetJobBidsResponse>> getJobBids(
    String jobId, {
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final request = jobv1.GetJobBidsRequest(
        jobId: jobId,
        pagination: commonv1.PaginationRequest(page: page, pageSize: pageSize),
      );
      if (statusFilter != null && statusFilter.isNotEmpty) {
        request.statusFilter = _parseBidStatus(statusFilter);
      }
      final response = await _client.getJobBids(request);
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.GetMyBidsResponse>> getMyBids({
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final request = jobv1.GetMyBidsRequest(
        pagination: commonv1.PaginationRequest(page: page, pageSize: pageSize),
      );
      if (statusFilter != null && statusFilter.isNotEmpty) {
        request.statusFilter = _parseBidStatus(statusFilter);
      }
      final response = await _client.getMyBids(request);
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.WithdrawBidResponse>> withdrawBid({
    required String bidId,
  }) async {
    try {
      final response = await _client.withdrawBid(
        jobv1.WithdrawBidRequest(bidId: bidId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.AcceptBidResponse>> acceptBid({
    required String bidId,
  }) async {
    try {
      final response = await _client.acceptBid(
        jobv1.AcceptBidRequest(bidId: bidId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.RejectBidResponse>> rejectBid({
    required String bidId,
  }) async {
    try {
      final response = await _client.rejectBid(
        jobv1.RejectBidRequest(bidId: bidId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.HireBidderResponse>> hireBidder({
    required String bidId,
  }) async {
    try {
      final response = await _client.hireBidder(
        jobv1.HireBidderRequest(bidId: bidId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.CreateJobResponse>> createJob({
    required String videoId,
    required String title,
    String? description,
    List<String>? tags,
    String? jobType,
    String? urgency,
    int? estimatedPrice,
    String? currency,
    required double locationLat,
    required double locationLng,
    String? locationName,
    double? serviceRadiusKm,
    int? deadline,
    int? jobStartBy,
    int? jobEndBy,
    String? estimatedDuration,
    String? reservationId,
  }) async {
    try {
      if (locationLat < -90 ||
          locationLat > 90 ||
          locationLng < -180 ||
          locationLng > 180) {
        return JobResult.failure('Invalid location coordinates.');
      }

      final request = jobv1.CreateJobRequest(
        videoId: videoId,
        title: title,
        description: description ?? '',
        tags: tags ?? [],
        jobType: jobType != null
            ? _parseJobType(jobType)
            : jobv1.JobType.JOB_TYPE_UNSPECIFIED,
        urgency: urgency != null
            ? _parseUrgency(urgency)
            : jobv1.JobUrgency.JOB_URGENCY_UNSPECIFIED,
        estimatedPrice: Int64(estimatedPrice ?? 0),
        currency: currency ?? 'INR',
        locationLat: locationLat,
        locationLng: locationLng,
        locationName: locationName ?? '',
        serviceRadiusKm: serviceRadiusKm ?? 0,
        deadline: Int64(deadline ?? 0),
        jobStartBy: Int64(jobStartBy ?? 0),
        jobEndBy: Int64(jobEndBy ?? 0),
        estimatedDuration: estimatedDuration ?? '',
        reservationId: reservationId ?? '',
      );
      final response = await _client.createJob(request);
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.ListActiveJobsForConversationResponse>>
  listActiveJobsForConversation(String conversationId) async {
    try {
      final response = await _client.listActiveJobsForConversation(
        jobv1.ListActiveJobsForConversationRequest(
          conversationId: conversationId,
        ),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.ListMyPostedJobsResponse>> listMyPostedJobs({
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final request = jobv1.ListMyPostedJobsRequest(
        pagination: commonv1.PaginationRequest(page: page, pageSize: pageSize),
      );
      if (statusFilter != null && statusFilter.isNotEmpty) {
        request.statusFilter = _parseJobStatus(statusFilter);
      }
      final response = await _client.listMyPostedJobs(request);
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.CancelJobResponse>> cancelJob(String jobId) async {
    try {
      final response = await _client.cancelJob(
        jobv1.CancelJobRequest(jobId: jobId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.CompleteJobResponse>> completeJob(
    String jobId, {
    String? summary,
  }) async {
    try {
      final response = await _client.completeJob(
        jobv1.CompleteJobRequest(jobId: jobId, summary: summary ?? ''),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.AcknowledgeHireResponse>> acknowledgeHire(
    String jobId,
  ) async {
    try {
      final response = await _client.acknowledgeHire(
        jobv1.AcknowledgeHireRequest(jobId: jobId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.IssueHappyCodeResponse>> issueHappyCode(
    String jobId,
  ) async {
    try {
      final response = await _client.issueHappyCode(
        jobv1.IssueHappyCodeRequest(jobId: jobId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.GetHappyCodeForPosterResponse>> getHappyCodeForPoster(
    String jobId,
  ) async {
    try {
      final response = await _client.getHappyCodeForPoster(
        jobv1.GetHappyCodeForPosterRequest(jobId: jobId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.ResendHappyCodeResponse>> resendHappyCode(
    String jobId,
  ) async {
    try {
      final response = await _client.resendHappyCode(
        jobv1.ResendHappyCodeRequest(jobId: jobId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.RegenerateHappyCodeResponse>> regenerateHappyCode(
    String jobId,
  ) async {
    try {
      final response = await _client.regenerateHappyCode(
        jobv1.RegenerateHappyCodeRequest(jobId: jobId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.CompleteJobWithHappyCodeResponse>>
  completeJobWithHappyCode(
    String jobId, {
    required String happyCode,
    String? summary,
  }) async {
    try {
      final response = await _client.completeJobWithHappyCode(
        jobv1.CompleteJobWithHappyCodeRequest(
          jobId: jobId,
          happyCode: happyCode,
          summary: summary ?? '',
        ),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.CancelHiringResponse>> cancelHiring(
    String jobId, {
    String? reason,
    bool reopenJob = true,
  }) async {
    try {
      final response = await _client.cancelHiring(
        jobv1.CancelHiringRequest(
          jobId: jobId,
          reason: reason ?? '',
          reopenJob: reopenJob,
        ),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.WorkerCancelAfterHireResponse>> workerCancelAfterHire(
    String jobId, {
    String? reason,
  }) async {
    try {
      final response = await _client.workerCancelAfterHire(
        jobv1.WorkerCancelAfterHireRequest(jobId: jobId, reason: reason ?? ''),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.SubmitRatingResponse>> submitRating({
    required String jobId,
    required int score,
    String reviewText = '',
    List<String> photoUrls = const [],
    List<String> videoUrls = const [],
  }) async {
    try {
      final req = jobv1.SubmitRatingRequest(
        jobId: jobId,
        score: score,
        reviewText: reviewText,
        photoUrls: photoUrls,
        videoUrls: videoUrls,
      );
      final response = await _client.submitRating(req);
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.GetUserRatingSummaryResponse>> getUserRatingSummary(
    String userId,
  ) async {
    try {
      final response = await _client.getUserRatingSummary(
        jobv1.GetUserRatingSummaryRequest(userId: userId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.GetJobRatingsResponse>> getJobRatings(
    String jobId,
  ) async {
    try {
      final response = await _client.getJobRatings(
        jobv1.GetJobRatingsRequest(jobId: jobId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.GetRatingByIdResponse>> getRatingById(
    String ratingId,
  ) async {
    try {
      final response = await _client.getRatingById(
        jobv1.GetRatingByIdRequest(ratingId: ratingId),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.InitiateReviewMediaUploadResponse>>
  initiateReviewMediaUpload({
    required String filename,
    required int fileSize,
    required String contentType,
    required bool isVideo,
  }) async {
    try {
      final req = jobv1.InitiateReviewMediaUploadRequest(
        filename: filename,
        fileSize: Int64(fileSize),
        contentType: contentType,
        mediaKind: isVideo
            ? jobv1.ReviewMediaKind.REVIEW_MEDIA_KIND_VIDEO
            : jobv1.ReviewMediaKind.REVIEW_MEDIA_KIND_IMAGE,
      );
      final response = await _client.initiateReviewMediaUpload(req);
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  Future<JobResult<jobv1.ConfirmReviewMediaUploadResponse>>
  confirmReviewMediaUpload({
    required String uploadId,
    required String etag,
  }) async {
    try {
      final response = await _client.confirmReviewMediaUpload(
        jobv1.ConfirmReviewMediaUploadRequest(uploadId: uploadId, etag: etag),
      );
      return JobResult.success(response);
    } on connect.ConnectException catch (e) {
      return JobResult.failure(e.message);
    } catch (e) {
      return JobResult.failure(e.toString());
    }
  }

  jobv1.JobStatus _parseJobStatus(String s) {
    switch (s.toLowerCase()) {
      case 'open':
        return jobv1.JobStatus.JOB_STATUS_OPEN;
      case 'hired':
        return jobv1.JobStatus.JOB_STATUS_HIRED;
      case 'completed':
        return jobv1.JobStatus.JOB_STATUS_COMPLETED;
      case 'cancelled':
        return jobv1.JobStatus.JOB_STATUS_CANCELLED;
      case 'expired':
        return jobv1.JobStatus.JOB_STATUS_EXPIRED;
      default:
        return jobv1.JobStatus.JOB_STATUS_UNSPECIFIED;
    }
  }

  jobv1.BidStatus _parseBidStatus(String s) {
    switch (s.toLowerCase()) {
      case 'pending':
        return jobv1.BidStatus.BID_STATUS_PENDING;
      case 'accepted':
        return jobv1.BidStatus.BID_STATUS_ACCEPTED;
      case 'rejected':
        return jobv1.BidStatus.BID_STATUS_REJECTED;
      case 'hired':
        return jobv1.BidStatus.BID_STATUS_HIRED;
      case 'withdrawn':
        return jobv1.BidStatus.BID_STATUS_WITHDRAWN;
      default:
        return jobv1.BidStatus.BID_STATUS_UNSPECIFIED;
    }
  }

  jobv1.JobType _parseJobType(String s) {
    switch (s.toLowerCase()) {
      case 'on_site':
        return jobv1.JobType.JOB_TYPE_ON_SITE;
      case 'remote':
        return jobv1.JobType.JOB_TYPE_REMOTE;
      case 'hybrid':
        return jobv1.JobType.JOB_TYPE_HYBRID;
      default:
        return jobv1.JobType.JOB_TYPE_UNSPECIFIED;
    }
  }

  jobv1.JobUrgency _parseUrgency(String s) {
    switch (s.toLowerCase()) {
      case 'normal':
        return jobv1.JobUrgency.JOB_URGENCY_NORMAL;
      case 'urgent':
        return jobv1.JobUrgency.JOB_URGENCY_URGENT;
      case 'flexible':
        return jobv1.JobUrgency.JOB_URGENCY_FLEXIBLE;
      default:
        return jobv1.JobUrgency.JOB_URGENCY_UNSPECIFIED;
    }
  }
}

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return JobRepository(transport);
});
