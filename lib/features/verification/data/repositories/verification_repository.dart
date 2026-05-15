import 'dart:async';
import 'dart:io';

import 'package:connectrpc/connect.dart';
import 'package:crypto/crypto.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;
import 'package:vihi_api/verification/v1/verification.connect.client.dart';

import '../../../../core/network/api_client.dart';

class VerificationResult<T> {
  const VerificationResult.success(this.data) : error = null, isSuccess = true;

  const VerificationResult.failure(this.error) : data = null, isSuccess = false;

  final T? data;
  final String? error;
  final bool isSuccess;
}

class VerificationRepository {
  VerificationRepository(this._transport, {http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final Transport _transport;
  final http.Client _httpClient;

  VerificationServiceClient get _client =>
      VerificationServiceClient(_transport);

  void dispose() {
    _httpClient.close();
  }

  Future<VerificationResult<verificationv1.UserVerificationSummary>>
  getMyVerificationSummary() async {
    try {
      final response = await _client.getMyVerificationSummary(
        verificationv1.GetMyVerificationSummaryRequest(),
      );
      if (!response.hasSummary()) {
        return const VerificationResult.failure(
          'Verification status is not available yet',
        );
      }
      return VerificationResult.success(response.summary);
    } on ConnectException catch (e) {
      return VerificationResult.failure(e.message);
    } catch (e) {
      return VerificationResult.failure(e.toString());
    }
  }

  Future<VerificationResult<verificationv1.PublicUserVerification>>
  getUserPublicVerification(String userId) async {
    try {
      final response = await _client.getUserPublicVerification(
        verificationv1.GetUserPublicVerificationRequest(userId: userId),
      );
      if (!response.hasVerification()) {
        return const VerificationResult.failure(
          'Verification status is not available yet',
        );
      }
      return VerificationResult.success(response.verification);
    } on ConnectException catch (e) {
      return VerificationResult.failure(e.message);
    } catch (e) {
      return VerificationResult.failure(e.toString());
    }
  }

  Future<VerificationResult<verificationv1.InitiateSelfieVerificationResponse>>
  initiateSelfieVerification(
    verificationv1.InitiateSelfieVerificationRequest request,
  ) async {
    try {
      final response = await _client.initiateSelfieVerification(request);
      if (!response.hasAttempt() || response.attempt.id.trim().isEmpty) {
        return const VerificationResult.failure(
          'Selfie verification could not be started',
        );
      }
      return VerificationResult.success(response);
    } on ConnectException catch (e) {
      return VerificationResult.failure(e.message);
    } catch (e) {
      return VerificationResult.failure(e.toString());
    }
  }

  Future<
    VerificationResult<verificationv1.InitiateGovernmentIdVerificationResponse>
  >
  initiateGovernmentIdVerification(
    verificationv1.InitiateGovernmentIdVerificationRequest request,
  ) async {
    try {
      final response = await _client.initiateGovernmentIdVerification(request);
      if (!response.hasAttempt() || response.gatewayUrl.trim().isEmpty) {
        return const VerificationResult.failure(
          'Aadhaar verification could not be started',
        );
      }
      return VerificationResult.success(response);
    } on ConnectException catch (e) {
      return VerificationResult.failure(e.message);
    } catch (e) {
      return VerificationResult.failure(e.toString());
    }
  }

  Future<VerificationResult<verificationv1.UploadedVerificationArtifact>>
  uploadVerificationArtifact({
    required File file,
    required verificationv1.VerificationArtifactUpload upload,
    required verificationv1.GeoEvidence geoEvidence,
    void Function(double progress)? onProgress,
  }) async {
    try {
      if (!await file.exists()) {
        return const VerificationResult.failure(
          'Verification file is unavailable',
        );
      }

      final fileSize = await file.length();
      final maxBytes = upload.maxBytes.toInt();
      if (maxBytes > 0 && fileSize > maxBytes) {
        return VerificationResult.failure(
          'Verification file is too large. Please try again.',
        );
      }

      final headers = Map<String, String>.from(upload.requiredHeaders);
      if (!headers.keys.any((key) => key.toLowerCase() == 'content-type') &&
          upload.contentType.trim().isNotEmpty) {
        headers['Content-Type'] = upload.contentType;
      }

      final sha256Hex = await _sha256Hex(file);
      onProgress?.call(0.08);

      final response = await _putFile(
        file: file,
        uploadUrl: upload.uploadUrl,
        headers: headers,
        fileSize: fileSize,
        onProgress: onProgress == null
            ? null
            : (progress) => onProgress(0.08 + progress * 0.92),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return VerificationResult.failure(
          'Verification upload failed (${response.statusCode})',
        );
      }
      onProgress?.call(1);

      return VerificationResult.success(
        verificationv1.UploadedVerificationArtifact(
          artifactType: upload.artifactType,
          objectKey: upload.objectKey,
          contentType: upload.contentType,
          byteSize: Int64(fileSize),
          sha256Hex: sha256Hex,
          geoEvidence: geoEvidence,
        ),
      );
    } on TimeoutException {
      return const VerificationResult.failure(
        'Verification upload timed out. Please try again.',
      );
    } catch (e) {
      return VerificationResult.failure(e.toString());
    }
  }

  Future<VerificationResult<verificationv1.SubmitSelfieVerificationResponse>>
  submitSelfieVerification(
    verificationv1.SubmitSelfieVerificationRequest request,
  ) async {
    try {
      final response = await _client.submitSelfieVerification(request);
      if (!response.hasAttempt()) {
        return const VerificationResult.failure(
          'Selfie verification could not be submitted',
        );
      }
      return VerificationResult.success(response);
    } on ConnectException catch (e) {
      return VerificationResult.failure(e.message);
    } catch (e) {
      return VerificationResult.failure(e.toString());
    }
  }

  Future<VerificationResult<verificationv1.RefreshVerificationAttemptResponse>>
  refreshVerificationAttempt(String attemptId) async {
    try {
      final response = await _client.refreshVerificationAttempt(
        verificationv1.RefreshVerificationAttemptRequest(attemptId: attemptId),
      );
      if (!response.hasAttempt()) {
        return const VerificationResult.failure(
          'Verification result is not available yet',
        );
      }
      return VerificationResult.success(response);
    } on ConnectException catch (e) {
      return VerificationResult.failure(e.message);
    } catch (e) {
      return VerificationResult.failure(e.toString());
    }
  }

  Future<String> _sha256Hex(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  Future<http.StreamedResponse> _putFile({
    required File file,
    required String uploadUrl,
    required Map<String, String> headers,
    required int fileSize,
    void Function(double progress)? onProgress,
  }) async {
    final request = http.StreamedRequest('PUT', Uri.parse(uploadUrl));
    request.headers.addAll(headers);
    request.contentLength = fileSize;

    final responseFuture = _httpClient
        .send(request)
        .timeout(const Duration(minutes: 2));
    var uploadedBytes = 0;
    try {
      await for (final chunk in file.openRead()) {
        request.sink.add(chunk);
        uploadedBytes += chunk.length;
        if (fileSize > 0) {
          onProgress?.call((uploadedBytes / fileSize).clamp(0.0, 1.0));
        }
      }
      await request.sink.close();
    } catch (error) {
      request.sink.addError(error);
      await request.sink.close();
      rethrow;
    }
    return responseFuture;
  }
}

final verificationRepositoryProvider = Provider<VerificationRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final repository = VerificationRepository(transport);
  ref.onDispose(repository.dispose);
  return repository;
});
