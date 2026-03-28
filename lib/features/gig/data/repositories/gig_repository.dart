import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as commonv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/gig/v1/gig.connect.client.dart';

import '../../../../core/network/api_client.dart';

/// Result wrapper for gig operations.
class GigResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  GigResult.success(this.data) : error = null, isSuccess = true;

  GigResult.failure(this.error) : data = null, isSuccess = false;
}

/// Repository for gig service (CreateGig, GetGig, PlaceQuote, GetGigQuotes, etc.).
class GigRepository {
  GigRepository(this._transport);

  final connect.Transport _transport;

  GigServiceClient get _client => GigServiceClient(_transport);

  Future<GigResult<gigv1.GetGigResponse>> getGig(String gigId) async {
    try {
      final response = await _client.getGig(gigv1.GetGigRequest(gigId: gigId));
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.PlaceQuoteResponse>> placeQuote({
    required String gigId,
    required int amount,
    String? pitch,
    int? startDate,
    int? completionDate,
  }) async {
    try {
      final request = gigv1.PlaceQuoteRequest(
        gigId: gigId,
        amount: Int64(amount),
        pitch: pitch ?? '',
        startDate: Int64(startDate ?? 0),
        completionDate: Int64(completionDate ?? 0),
      );
      final response = await _client.placeQuote(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetMyQuoteQuotaResponse>> getMyQuoteQuota() async {
    try {
      final response = await _client.getMyQuoteQuota(
        gigv1.GetMyQuoteQuotaRequest(),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetMyGigPostingQuotaResponse>>
  getMyGigPostingQuota() async {
    try {
      final response = await _client.getMyGigPostingQuota(
        gigv1.GetMyGigPostingQuotaRequest(),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ReserveGigPostSlotResponse>>
  reserveGigPostSlot() async {
    try {
      final response = await _client.reserveGigPostSlot(
        gigv1.ReserveGigPostSlotRequest(),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ReleaseGigPostSlotResponse>> releaseGigPostSlot(
    String reservationId,
  ) async {
    try {
      final response = await _client.releaseGigPostSlot(
        gigv1.ReleaseGigPostSlotRequest(reservationId: reservationId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetGigQuotesResponse>> getGigQuotes(
    String gigId, {
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final request = gigv1.GetGigQuotesRequest(
        gigId: gigId,
        pagination: commonv1.PaginationRequest(page: page, pageSize: pageSize),
      );
      if (statusFilter != null && statusFilter.isNotEmpty) {
        request.statusFilter = _parseQuoteStatus(statusFilter);
      }
      final response = await _client.getGigQuotes(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetMyQuotesResponse>> getMyQuotes({
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final request = gigv1.GetMyQuotesRequest(
        pagination: commonv1.PaginationRequest(page: page, pageSize: pageSize),
      );
      if (statusFilter != null && statusFilter.isNotEmpty) {
        request.statusFilter = _parseQuoteStatus(statusFilter);
      }
      final response = await _client.getMyQuotes(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.WithdrawQuoteResponse>> withdrawQuote({
    required String quoteId,
  }) async {
    try {
      final response = await _client.withdrawQuote(
        gigv1.WithdrawQuoteRequest(quoteId: quoteId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.AcceptQuoteResponse>> acceptQuote({
    required String quoteId,
  }) async {
    try {
      final response = await _client.acceptQuote(
        gigv1.AcceptQuoteRequest(quoteId: quoteId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.RejectQuoteResponse>> rejectQuote({
    required String quoteId,
  }) async {
    try {
      final response = await _client.rejectQuote(
        gigv1.RejectQuoteRequest(quoteId: quoteId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.HireQuoterResponse>> hireQuoter({
    required String quoteId,
  }) async {
    try {
      final response = await _client.hireQuoter(
        gigv1.HireQuoterRequest(quoteId: quoteId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.CreateGigResponse>> createGig({
    required String contentId,
    required String title,
    String? description,
    List<String>? tags,
    String? gigType,
    String? urgency,
    int? estimatedPrice,
    String? currency,
    required double locationLat,
    required double locationLng,
    String? locationName,
    double? serviceRadiusKm,
    int? deadline,
    int? gigStartBy,
    int? gigEndBy,
    String? estimatedDuration,
    String? reservationId,
  }) async {
    try {
      if (locationLat < -90 ||
          locationLat > 90 ||
          locationLng < -180 ||
          locationLng > 180) {
        return GigResult.failure('Invalid location coordinates.');
      }

      final request = gigv1.CreateGigRequest(
        contentId: contentId,
        title: title,
        description: description ?? '',
        tags: tags ?? [],
        gigType: gigType != null
            ? _parseGigType(gigType)
            : gigv1.GigType.GIG_TYPE_UNSPECIFIED,
        urgency: urgency != null
            ? _parseUrgency(urgency)
            : gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED,
        estimatedPrice: Int64(estimatedPrice ?? 0),
        currency: currency ?? 'INR',
        locationLat: locationLat,
        locationLng: locationLng,
        locationName: locationName ?? '',
        serviceRadiusKm: serviceRadiusKm ?? 0,
        deadline: Int64(deadline ?? 0),
        gigStartBy: Int64(gigStartBy ?? 0),
        gigEndBy: Int64(gigEndBy ?? 0),
        estimatedDuration: estimatedDuration ?? '',
        reservationId: reservationId ?? '',
      );
      final response = await _client.createGig(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.UpdateGigResponse>> updateGig({
    required String gigId,
    String? title,
    String? description,
    List<String>? tags,
    String? gigType,
    String? urgency,
    int? estimatedPrice,
    String? currency,
    double? locationLat,
    double? locationLng,
    String? locationName,
    double? serviceRadiusKm,
    int? deadline,
    int? gigStartBy,
    int? gigEndBy,
    String? estimatedDuration,
  }) async {
    try {
      final request = gigv1.UpdateGigRequest(gigId: gigId);
      if (title != null) request.title = title;
      if (description != null) request.description = description;
      if (tags != null) {
        request.tags.clear();
        request.tags.addAll(tags);
      }
      if (gigType != null) request.gigType = _parseGigType(gigType);
      if (urgency != null) request.urgency = _parseUrgency(urgency);
      if (estimatedPrice != null) request.estimatedPrice = Int64(estimatedPrice);
      if (currency != null) request.currency = currency;
      if (locationLat != null) request.locationLat = locationLat;
      if (locationLng != null) request.locationLng = locationLng;
      if (locationName != null) request.locationName = locationName;
      if (serviceRadiusKm != null) request.serviceRadiusKm = serviceRadiusKm;
      if (deadline != null) request.deadline = Int64(deadline);
      if (gigStartBy != null) request.gigStartBy = Int64(gigStartBy);
      if (gigEndBy != null) request.gigEndBy = Int64(gigEndBy);
      if (estimatedDuration != null) request.estimatedDuration = estimatedDuration;
      final response = await _client.updateGig(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ListActiveGigsForConversationResponse>>
  listActiveGigsForConversation(String conversationId) async {
    try {
      final response = await _client.listActiveGigsForConversation(
        gigv1.ListActiveGigsForConversationRequest(
          conversationId: conversationId,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.StartGigResponse>> startGig({
    required String workflowInstanceId,
    required String gigId,
    required int expectedVersion,
  }) async {
    try {
      final response = await _client.startGig(
        gigv1.StartGigRequest(
          workflowInstanceId: workflowInstanceId,
          gigId: gigId,
          expectedVersion: Int64(expectedVersion),
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.RequestGigCompletionResponse>> requestGigCompletion({
    required String workflowInstanceId,
    required String gigId,
    required int expectedVersion,
    String summary = '',
  }) async {
    try {
      final response = await _client.requestGigCompletion(
        gigv1.RequestGigCompletionRequest(
          workflowInstanceId: workflowInstanceId,
          gigId: gigId,
          expectedVersion: Int64(expectedVersion),
          summary: summary,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.RequestGigCancellationResponse>>
  requestGigCancellation({
    required String workflowInstanceId,
    required String gigId,
    required int expectedVersion,
    String reason = '',
  }) async {
    try {
      final response = await _client.requestGigCancellation(
        gigv1.RequestGigCancellationRequest(
          workflowInstanceId: workflowInstanceId,
          gigId: gigId,
          expectedVersion: Int64(expectedVersion),
          reason: reason,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ExecuteGigWorkflowActionResponse>>
  executeWorkflowAction({
    required String workflowInstanceId,
    required String gigId,
    String? quoteId,
    required gigv1.GigWorkflowActionType actionType,
    required int expectedVersion,
    String happyCode = '',
    String reason = '',
    bool reopenGig = false,
  }) async {
    try {
      final response = await _client.executeGigWorkflowAction(
        gigv1.ExecuteGigWorkflowActionRequest(
          workflowInstanceId: workflowInstanceId,
          gigId: gigId,
          quoteId: quoteId ?? '',
          actionType: actionType,
          expectedVersion: Int64(expectedVersion),
          happyCode: happyCode,
          reason: reason,
          reopenGig: reopenGig,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ListMyPostedGigsResponse>> listMyPostedGigs({
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final request = gigv1.ListMyPostedGigsRequest(
        pagination: commonv1.PaginationRequest(page: page, pageSize: pageSize),
      );
      if (statusFilter != null && statusFilter.isNotEmpty) {
        request.statusFilter = _parseGigStatus(statusFilter);
      }
      final response = await _client.listMyPostedGigs(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.CancelGigResponse>> cancelGig(String gigId) async {
    try {
      final response = await _client.cancelGig(
        gigv1.CancelGigRequest(gigId: gigId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.CompleteGigResponse>> completeGig(
    String gigId, {
    String? summary,
  }) async {
    try {
      final response = await _client.completeGig(
        gigv1.CompleteGigRequest(gigId: gigId, summary: summary ?? ''),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.AcknowledgeHireResponse>> acknowledgeHire(
    String gigId,
  ) async {
    try {
      final response = await _client.acknowledgeHire(
        gigv1.AcknowledgeHireRequest(gigId: gigId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.IssueHappyCodeResponse>> issueHappyCode(
    String gigId,
  ) async {
    try {
      final response = await _client.issueHappyCode(
        gigv1.IssueHappyCodeRequest(gigId: gigId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetHappyCodeForPosterResponse>> getHappyCodeForPoster(
    String gigId,
  ) async {
    try {
      final response = await _client.getHappyCodeForPoster(
        gigv1.GetHappyCodeForPosterRequest(gigId: gigId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ResendHappyCodeResponse>> resendHappyCode(
    String gigId,
  ) async {
    try {
      final response = await _client.resendHappyCode(
        gigv1.ResendHappyCodeRequest(gigId: gigId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.RegenerateHappyCodeResponse>> regenerateHappyCode(
    String gigId,
  ) async {
    try {
      final response = await _client.regenerateHappyCode(
        gigv1.RegenerateHappyCodeRequest(gigId: gigId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.CompleteGigWithHappyCodeResponse>>
  completeGigWithHappyCode(
    String gigId, {
    required String happyCode,
    String? summary,
  }) async {
    try {
      final response = await _client.completeGigWithHappyCode(
        gigv1.CompleteGigWithHappyCodeRequest(
          gigId: gigId,
          happyCode: happyCode,
          summary: summary ?? '',
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.CancelHiringResponse>> cancelHiring(
    String gigId, {
    String? reason,
    bool reopenGig = true,
  }) async {
    try {
      final response = await _client.cancelHiring(
        gigv1.CancelHiringRequest(
          gigId: gigId,
          reason: reason ?? '',
          reopenGig: reopenGig,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.WorkerCancelAfterHireResponse>> workerCancelAfterHire(
    String gigId, {
    String? reason,
  }) async {
    try {
      final response = await _client.workerCancelAfterHire(
        gigv1.WorkerCancelAfterHireRequest(gigId: gigId, reason: reason ?? ''),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.SubmitRatingResponse>> submitRating({
    required String gigId,
    required int score,
    String reviewText = '',
    List<String> photoUrls = const [],
    List<String> videoUrls = const [],
  }) async {
    try {
      final req = gigv1.SubmitRatingRequest(
        gigId: gigId,
        score: score,
        reviewText: reviewText,
        photoUrls: photoUrls,
        videoUrls: videoUrls,
      );
      final response = await _client.submitRating(req);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetUserRatingSummaryResponse>> getUserRatingSummary(
    String userId,
  ) async {
    try {
      final response = await _client.getUserRatingSummary(
        gigv1.GetUserRatingSummaryRequest(userId: userId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetGigRatingsResponse>> getGigRatings(
    String gigId,
  ) async {
    try {
      final response = await _client.getGigRatings(
        gigv1.GetGigRatingsRequest(gigId: gigId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetRatingByIdResponse>> getRatingById(
    String ratingId,
  ) async {
    try {
      final response = await _client.getRatingById(
        gigv1.GetRatingByIdRequest(ratingId: ratingId),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.InitiateReviewMediaUploadResponse>>
  initiateReviewMediaUpload({
    required String filename,
    required int fileSize,
    required String contentType,
    required bool isVideo,
  }) async {
    try {
      final req = gigv1.InitiateReviewMediaUploadRequest(
        filename: filename,
        fileSize: Int64(fileSize),
        contentType: contentType,
        mediaKind: isVideo
            ? gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_VIDEO
            : gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_IMAGE,
      );
      final response = await _client.initiateReviewMediaUpload(req);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ConfirmReviewMediaUploadResponse>>
  confirmReviewMediaUpload({
    required String uploadId,
    required String etag,
  }) async {
    try {
      final response = await _client.confirmReviewMediaUpload(
        gigv1.ConfirmReviewMediaUploadRequest(uploadId: uploadId, etag: etag),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return GigResult.failure(e.message);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  gigv1.GigStatus _parseGigStatus(String s) {
    switch (s.toLowerCase()) {
      case 'open':
        return gigv1.GigStatus.GIG_STATUS_OPEN;
      case 'hired':
        return gigv1.GigStatus.GIG_STATUS_HIRED;
      case 'completed':
        return gigv1.GigStatus.GIG_STATUS_COMPLETED;
      case 'cancelled':
        return gigv1.GigStatus.GIG_STATUS_CANCELLED;
      case 'expired':
        return gigv1.GigStatus.GIG_STATUS_EXPIRED;
      default:
        return gigv1.GigStatus.GIG_STATUS_UNSPECIFIED;
    }
  }

  gigv1.QuoteStatus _parseQuoteStatus(String s) {
    switch (s.toLowerCase()) {
      case 'pending':
        return gigv1.QuoteStatus.QUOTE_STATUS_PENDING;
      case 'accepted':
        return gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED;
      case 'rejected':
        return gigv1.QuoteStatus.QUOTE_STATUS_REJECTED;
      case 'hired':
        return gigv1.QuoteStatus.QUOTE_STATUS_HIRED;
      case 'withdrawn':
        return gigv1.QuoteStatus.QUOTE_STATUS_WITHDRAWN;
      default:
        return gigv1.QuoteStatus.QUOTE_STATUS_UNSPECIFIED;
    }
  }

  gigv1.GigType _parseGigType(String s) {
    switch (s.toLowerCase()) {
      case 'on_site':
        return gigv1.GigType.GIG_TYPE_ON_SITE;
      case 'remote':
        return gigv1.GigType.GIG_TYPE_REMOTE;
      case 'hybrid':
        return gigv1.GigType.GIG_TYPE_HYBRID;
      default:
        return gigv1.GigType.GIG_TYPE_UNSPECIFIED;
    }
  }

  gigv1.GigUrgency _parseUrgency(String s) {
    switch (s.toLowerCase()) {
      case 'normal':
        return gigv1.GigUrgency.GIG_URGENCY_NORMAL;
      case 'urgent':
        return gigv1.GigUrgency.GIG_URGENCY_URGENT;
      case 'flexible':
        return gigv1.GigUrgency.GIG_URGENCY_FLEXIBLE;
      default:
        return gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED;
    }
  }
}

final gigRepositoryProvider = Provider<GigRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return GigRepository(transport);
});
