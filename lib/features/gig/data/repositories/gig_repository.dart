import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/common/v1/pagination.pb.dart' as commonv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/gig/v1/gig.connect.client.dart';

import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/network/api_client.dart';

/// Result wrapper for gig operations.
class GigResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;
  final String? errorCode;
  final String? requiredVerification;

  GigResult.success(this.data)
    : error = null,
      isSuccess = true,
      errorCode = null,
      requiredVerification = null;

  GigResult.failure(this.error, {this.errorCode, this.requiredVerification})
    : data = null,
      isSuccess = false;

  bool get isVerificationRequired =>
      errorCode == 'selfie_verification_required' ||
      errorCode == 'government_id_verification_required' ||
      requiredVerification == 'selfie_liveness' ||
      requiredVerification == 'government_id';
}

GigResult<T> _gigFailureFromConnectException<T>(connect.ConnectException e) {
  return GigResult.failure(
    e.message,
    errorCode: e.metadata['x-vihi-error-code'],
    requiredVerification: e.metadata['x-vihi-required-verification'],
  );
}

/// Repository for gig service (CreateGig, GetGig, PlaceQuote, GetGigQuotes, etc.).
class GigRepository {
  GigRepository(this._transport, {String locale = defaultAppLocaleTag})
    : _locale = canonicalLocaleTagFromString(locale);

  final connect.Transport _transport;
  final String _locale;

  GigServiceClient get _client => GigServiceClient(_transport);

  localizationv1.LocaleContext get _localeContext =>
      localizationv1.LocaleContext(locale: _locale);

  Future<GigResult<gigv1.GetGigResponse>> getGig(String gigId) async {
    try {
      final response = await _client.getGig(
        gigv1.GetGigRequest(gigId: gigId, localeContext: _localeContext),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetQuoteDetailViewResponse>> getQuoteDetailView(
    String quoteId,
  ) async {
    try {
      final response = await _client.getQuoteDetailView(
        gigv1.GetQuoteDetailViewRequest(
          quoteId: quoteId,
          localeContext: _localeContext,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ListMyReceivedQuoteGigsResponse>>
  listMyReceivedQuoteGigs({
    gigv1.ReceivedQuoteGigState? stateFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final request = gigv1.ListMyReceivedQuoteGigsRequest(
        pagination: commonv1.PaginationRequest(page: page, pageSize: pageSize),
        localeContext: _localeContext,
      );
      if (stateFilter != null &&
          stateFilter !=
              gigv1
                  .ReceivedQuoteGigState
                  .RECEIVED_QUOTE_GIG_STATE_UNSPECIFIED) {
        request.stateFilter = stateFilter;
      }
      final response = await _client.listMyReceivedQuoteGigs(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.CreateGigResponse>> createGig({
    required String contentId,
    required String title,
    String? description,
    String? gigType,
    String? urgency,
    int? estimatedPrice,
    String? currency,
    required double locationLat,
    required double locationLng,
    String? locationName,
    String? estimatedDuration,
    String? reservationId,
    // Event-request (celebrations pivot) fields.
    String? categoryId,
    String? subcategoryId,
    String? eventType,
    int? eventStart,
    int? eventEnd,
    int? budgetMin,
    int? budgetMax,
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
        gigType: gigType != null
            ? _parseGigType(gigType)
            : gigv1.GigType.GIG_TYPE_UNSPECIFIED,
        urgency: urgency != null
            ? _parseUrgency(urgency)
            : gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED,
        estimatedPrice: Int64(estimatedPrice ?? 0),
        currency: currency ?? '',
        locationLat: locationLat,
        locationLng: locationLng,
        locationName: locationName ?? '',
        estimatedDuration: estimatedDuration ?? '',
        reservationId: reservationId ?? '',
        sourceLocale: _locale,
      );
      if (categoryId != null) request.categoryId = categoryId;
      if (subcategoryId != null) request.subcategoryId = subcategoryId;
      if (eventType != null) request.eventType = eventType;
      if (eventStart != null) request.eventStart = Int64(eventStart);
      if (eventEnd != null) request.eventEnd = Int64(eventEnd);
      if (budgetMin != null) request.budgetMin = Int64(budgetMin);
      if (budgetMax != null) request.budgetMax = Int64(budgetMax);
      final response = await _client.createGig(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.UpdateGigResponse>> updateGig({
    required String gigId,
    String? title,
    String? description,
    String? gigType,
    String? urgency,
    int? estimatedPrice,
    String? currency,
    double? locationLat,
    double? locationLng,
    String? locationName,
    String? estimatedDuration,
    // Event-request (celebrations pivot) fields.
    String? categoryId,
    String? subcategoryId,
    String? eventType,
    int? eventStart,
    int? eventEnd,
    int? budgetMin,
    int? budgetMax,
  }) async {
    try {
      final request = gigv1.UpdateGigRequest(gigId: gigId);
      request.sourceLocale = _locale;
      if (title != null) request.title = title;
      if (description != null) request.description = description;
      if (gigType != null) request.gigType = _parseGigType(gigType);
      if (urgency != null) request.urgency = _parseUrgency(urgency);
      if (estimatedPrice != null) {
        request.estimatedPrice = Int64(estimatedPrice);
      }
      if (currency != null) request.currency = currency;
      if (locationLat != null) request.locationLat = locationLat;
      if (locationLng != null) request.locationLng = locationLng;
      if (locationName != null) request.locationName = locationName;
      if (estimatedDuration != null) {
        request.estimatedDuration = estimatedDuration;
      }
      if (categoryId != null) request.categoryId = categoryId;
      if (subcategoryId != null) request.subcategoryId = subcategoryId;
      if (eventType != null) request.eventType = eventType;
      if (eventStart != null) request.eventStart = Int64(eventStart);
      if (eventEnd != null) request.eventEnd = Int64(eventEnd);
      if (budgetMin != null) request.budgetMin = Int64(budgetMin);
      if (budgetMax != null) request.budgetMax = Int64(budgetMax);
      final response = await _client.updateGig(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.GetWorkflowSnapshotResponse>> getWorkflowSnapshot(
    String workflowInstanceId,
  ) async {
    try {
      final response = await _client.getWorkflowSnapshot(
        gigv1.GetWorkflowSnapshotRequest(
          workflowInstanceId: workflowInstanceId,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ExecuteWorkflowActionResponse>> executeWorkflowAction({
    required String workflowInstanceId,
    required String gigId,
    String? quoteId,
    required gigv1.GigWorkflowActionType actionType,
    required int expectedVersion,
    String reason = '',
    bool reopenGig = false,
    String completionOtp = '',
    List<String> completionProofUrls = const [],
    int proposedPrice = 0,
    gigv1.PaymentMethod paymentMethod =
        gigv1.PaymentMethod.PAYMENT_METHOD_UNSPECIFIED,
    String idempotencyKey = '',
    String paymentIntentId = '',
    int advanceAmount = 0,
    String checkoutReturnToken = '',
  }) async {
    try {
      final response = await _client.executeWorkflowAction(
        gigv1.ExecuteWorkflowActionRequest(
          workflowInstanceId: workflowInstanceId,
          gigId: gigId,
          quoteId: quoteId ?? '',
          actionType: actionType,
          expectedVersion: Int64(expectedVersion),
          reason: reason,
          reopenGig: reopenGig,
          completionOtp: completionOtp,
          completionProofUrls: completionProofUrls,
          proposedPrice: Int64(proposedPrice),
          paymentMethod: paymentMethod,
          idempotencyKey: idempotencyKey,
          paymentIntentId: paymentIntentId,
          advanceAmount: Int64(advanceAmount),
          checkoutReturnToken: checkoutReturnToken,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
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
        localeContext: _localeContext,
      );
      if (statusFilter != null && statusFilter.isNotEmpty) {
        request.statusFilter = _parseGigStatus(statusFilter);
      }
      final response = await _client.listMyPostedGigs(request);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.SubmitRatingResponse>> submitRating({
    required String gigId,
    required int score,
    String reviewText = '',
    List<String> confirmedUploadIds = const [],
  }) async {
    try {
      final req = gigv1.SubmitRatingRequest(
        gigId: gigId,
        score: score,
        reviewText: reviewText,
        confirmedUploadIds: confirmedUploadIds,
      );
      final response = await _client.submitRating(req);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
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
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.InitiateReviewMediaUploadResponse>>
  initiateReviewMediaUpload({
    required String sourceFilename,
    required int sourceFileSize,
    required String sourceContentType,
    required String thumbnailFilename,
    required int thumbnailFileSize,
    required String thumbnailContentType,
    required bool isVideo,
  }) async {
    try {
      final req = gigv1.InitiateReviewMediaUploadRequest(
        mediaKind: isVideo
            ? gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_VIDEO
            : gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_IMAGE,
        sourceSpec: gigv1.ReviewUploadAssetSpec(
          filename: sourceFilename,
          fileSize: Int64(sourceFileSize),
          contentType: sourceContentType,
        ),
        thumbnailSpec: gigv1.ReviewUploadAssetSpec(
          filename: thumbnailFilename,
          fileSize: Int64(thumbnailFileSize),
          contentType: thumbnailContentType,
        ),
      );
      final response = await _client.initiateReviewMediaUpload(req);
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
    } catch (e) {
      return GigResult.failure(e.toString());
    }
  }

  Future<GigResult<gigv1.ConfirmReviewMediaUploadResponse>>
  confirmReviewMediaUpload({
    required bool isVideo,
    required String sourceUploadId,
    required String sourceEtag,
    required String thumbnailUploadId,
    required String thumbnailEtag,
  }) async {
    try {
      final response = await _client.confirmReviewMediaUpload(
        gigv1.ConfirmReviewMediaUploadRequest(
          mediaKind: isVideo
              ? gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_VIDEO
              : gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_IMAGE,
          sourceUploadId: sourceUploadId,
          sourceEtag: sourceEtag,
          thumbnailUploadId: thumbnailUploadId,
          thumbnailEtag: thumbnailEtag,
        ),
      );
      return GigResult.success(response);
    } on connect.ConnectException catch (e) {
      return _gigFailureFromConnectException(e);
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
      case 'onsite':
        return gigv1.GigType.GIG_TYPE_ONSITE;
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
      case 'regular':
        return gigv1.GigUrgency.GIG_URGENCY_REGULAR;
      case 'high_priority':
        return gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY;
      case 'urgent':
        return gigv1.GigUrgency.GIG_URGENCY_URGENT;
      default:
        return gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED;
    }
  }
}

final gigRepositoryProvider = Provider<GigRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final locale = canonicalLocaleTag(ref.watch(currentLocaleProvider));
  return GigRepository(transport, locale: locale);
});
