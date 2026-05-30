import 'dart:io' as io;

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/ai/v1/ai.connect.client.dart';
import 'package:vihi_api/ai/v1/ai.pb.dart' as aiv1;

import '../../../../core/network/api_client.dart';
import '../../../create_post/domain/entities/create_post_flow.dart';
import '../../domain/ai_analysis_contract.dart';
import '../../domain/entities/ai_post_analysis.dart';

const int aiInlinePreviewMaxBytes = 20 * 1024 * 1024;
const List<Duration> _defaultAiPreviewRetryDelays = [
  Duration(seconds: 2),
  Duration(seconds: 4),
  Duration(seconds: 8),
  Duration(seconds: 12),
  Duration(seconds: 20),
  Duration(seconds: 30),
];

class AiPostAnalysisResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  AiPostAnalysisResult.success(this.data) : error = null, isSuccess = true;
  AiPostAnalysisResult.failure(this.error) : data = null, isSuccess = false;
}

class AiAnalysisJobResult {
  final String jobId;
  final AiPostAnalysisData analysis;
  final bool deduplicated;

  const AiAnalysisJobResult({
    required this.jobId,
    required this.analysis,
    required this.deduplicated,
  });
}

class AiPostAnalysisRepository {
  AiPostAnalysisRepository(
    this._transport, {
    List<Duration>? analysisRetryDelays,
  }) : _analysisRetryDelays =
           analysisRetryDelays ?? _defaultAiPreviewRetryDelays;

  final connect.Transport _transport;
  final List<Duration> _analysisRetryDelays;

  AIServiceClient get _client => AIServiceClient(_transport);

  Future<AiPostAnalysisResult<AiAnalysisJobResult>> analyzeVideo({
    required io.File file,
    required PostFlowKind flowKind,
    String? contentType,
    double? latitude,
    double? longitude,
    String? clientRequestId,
    bool forceRerun = false,
    Duration pollTimeout = const Duration(minutes: 2),
    Duration pollInterval = const Duration(seconds: 2),
    void Function(double progress, String stage)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(Duration delay, int attempt)? onRetryScheduled,
  }) async {
    if (!file.existsSync()) {
      return AiPostAnalysisResult.failure('AI export file not found.');
    }

    // Caller (Export & Analysis screen) holds the foreground service with phase
    // 'processing_with_ai' for the whole flow. No acquire/release here.
    try {
      final filename = file.path.split('/').last;
      final resolvedContentType =
          contentType ?? aiAnalysisVideoContentTypeForFilename(filename);
      final fileSize = await file.length();
      if (fileSize <= 0) {
        return AiPostAnalysisResult.failure('AI preview file is empty.');
      }
      if (fileSize > aiInlinePreviewMaxBytes) {
        return AiPostAnalysisResult.failure(
          'AI preview is too large. Please retry after trimming the video.',
        );
      }
      onUploadProgress?.call(0.1, 'Preparing AI preview');
      final media = await file.readAsBytes();
      if (media.length > aiInlinePreviewMaxBytes) {
        return AiPostAnalysisResult.failure(
          'AI preview is too large. Please retry after trimming the video.',
        );
      }

      final jobType = _jobTypeForFlow(flowKind);
      final request = aiv1.AnalyzePostMediaPreviewRequest(
        jobType: jobType,
        filename: filename,
        contentType: resolvedContentType,
        media: media,
        forceRerun: forceRerun,
        clientRequestId: clientRequestId ?? '',
      );
      if (latitude != null) request.locationLatitude = latitude;
      if (longitude != null) request.locationLongitude = longitude;

      onUploadProgress?.call(0.35, 'Uploading AI preview');
      onStageChanged?.call('Analyzing preview');
      final response = await _analyzePreviewWithRetry(
        request,
        timeout: pollTimeout,
        onRetryScheduled: onRetryScheduled,
      );
      final job = response.job;
      if (job.id.trim().isEmpty) {
        return AiPostAnalysisResult.failure(
          'AI analysis failed: missing job id.',
        );
      }
      if (job.status !=
          aiv1
              .PostMediaAnalysisJobStatus
              .POST_MEDIA_ANALYSIS_JOB_STATUS_SUCCEEDED) {
        return AiPostAnalysisResult.failure(
          job.errorMessage.isNotEmpty
              ? job.errorMessage
              : 'AI analysis failed.',
        );
      }
      if (!job.hasResult()) {
        return AiPostAnalysisResult.failure(
          'AI analysis completed without usable result.',
        );
      }
      onUploadProgress?.call(1.0, 'Analyzing preview');
      return AiPostAnalysisResult.success(
        AiAnalysisJobResult(
          jobId: job.id,
          deduplicated: response.deduplicated,
          analysis: aiAnalysisDataFromProto(
            job.result,
            flowKind: flowKind,
            analysisJobId: job.id,
          ),
        ),
      );
    } on connect.ConnectException catch (e) {
      if (e.code == connect.Code.unauthenticated) {
        return AiPostAnalysisResult.failure(
          'AI request authentication failed. Please retry.',
        );
      }
      return AiPostAnalysisResult.failure(e.message);
    } catch (e) {
      return AiPostAnalysisResult.failure(e.toString());
    }
  }

  Future<aiv1.AnalyzePostMediaPreviewResponse> _analyzePreviewWithRetry(
    aiv1.AnalyzePostMediaPreviewRequest request, {
    required Duration timeout,
    void Function(Duration delay, int attempt)? onRetryScheduled,
  }) async {
    final deadline = DateTime.now().add(timeout);
    var attempt = 0;

    while (true) {
      try {
        return await _client.analyzePostMediaPreview(request);
      } on connect.ConnectException catch (e) {
        if (!_isRetryablePreviewAnalysisError(e) ||
            attempt >= _analysisRetryDelays.length) {
          rethrow;
        }

        final delay = _analysisRetryDelays[attempt];
        final remaining = deadline.difference(DateTime.now());
        if (remaining <= delay) {
          rethrow;
        }

        attempt += 1;
        onRetryScheduled?.call(delay, attempt);
        if (delay > Duration.zero) {
          await Future<void>.delayed(delay);
        }
      }
    }
  }
}

bool _isRetryablePreviewAnalysisError(connect.ConnectException error) {
  return error.code == connect.Code.resourceExhausted ||
      error.code == connect.Code.unavailable ||
      error.code == connect.Code.deadlineExceeded;
}

String aiAnalysisVideoContentTypeForFilename(String filename) {
  final lower = filename.toLowerCase();
  if (lower.endsWith('.mov')) return 'video/quicktime';
  if (lower.endsWith('.m4v')) return 'video/x-m4v';
  if (lower.endsWith('.3gp')) return 'video/3gpp';
  if (lower.endsWith('.webm')) return 'video/webm';
  return 'video/mp4';
}

AiPostAnalysisData aiAnalysisDataFromProto(
  aiv1.PostMediaAnalysisResult result, {
  required PostFlowKind flowKind,
  required String analysisJobId,
}) {
  final audio = result.hasAudioLanguage()
      ? result.audioLanguage
      : aiv1.AudioLanguageAnalysis();

  if (!flowKind.isGig && result.hasNormalPost()) {
    final normal = result.normalPost;
    final hashtags = normal.hashtags
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    final topics = normal.topics
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    return AiPostAnalysisData(
      analysisJobId: analysisJobId,
      audioPrimaryLocale: audio.primaryLocale.trim(),
      audioLanguageConfidence: audio.confidence,
      speechPresent: audio.speechPresent,
      isMixedLanguage: audio.isMixedLanguage,
      audioAlternatives: audio.alternatives
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList(growable: false),
      description: normal.suggestedDescription.trim(),
      hashtags: hashtags,
      topics: topics,
      category: normal.category.trim(),
    );
  }

  final gig = result.hasGigPost()
      ? result.gigPost
      : aiv1.GigPostAnalysisResult();
  final hashtags = gig.hashtags
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList(growable: false);

  return AiPostAnalysisData(
    analysisJobId: analysisJobId,
    audioPrimaryLocale: audio.primaryLocale.trim(),
    audioLanguageConfidence: audio.confidence,
    speechPresent: audio.speechPresent,
    isMixedLanguage: audio.isMixedLanguage,
    audioAlternatives: audio.alternatives
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false),
    title: gig.title.trim(),
    description: gig.description.trim(),
    hashtags: hashtags,
    estimatedAmount: aiAnalysisDisplayAmountFromWholeUnits(
      gig.estimatedPrice.toInt(),
    ),
    currency: canonicalAiCurrencyCode(gig.currency),
    urgency: aiAnalysisUrgencyFromProto(gig.urgency),
    gigType: aiAnalysisGigTypeFromProto(gig.gigType),
    estimatedDuration: gig.estimatedDuration.trim(),
    category: gig.category.trim(),
  );
}

aiv1.PostMediaAnalysisJobType _jobTypeForFlow(PostFlowKind flowKind) {
  return flowKind.isGig
      ? aiv1.PostMediaAnalysisJobType.POST_MEDIA_ANALYSIS_JOB_TYPE_GIG_POST
      : aiv1.PostMediaAnalysisJobType.POST_MEDIA_ANALYSIS_JOB_TYPE_NORMAL_POST;
}

final aiPostAnalysisRepositoryProvider = Provider<AiPostAnalysisRepository>((
  ref,
) {
  final transport = ref.watch(transportProvider);
  return AiPostAnalysisRepository(transport);
});
