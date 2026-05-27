import 'dart:async';
import 'dart:io' as io;

import 'package:connectrpc/connect.dart' as connect;
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/ai/v1/ai.connect.client.dart';
import 'package:vihi_api/ai/v1/ai.pb.dart' as aiv1;

import '../../../../core/network/api_client.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../create_post/domain/entities/create_post_flow.dart';
import '../../domain/ai_analysis_contract.dart';
import '../../domain/entities/ai_post_analysis.dart';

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
  AiPostAnalysisRepository(this._transport);

  final connect.Transport _transport;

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
  }) async {
    if (!file.existsSync()) {
      return AiPostAnalysisResult.failure('AI export file not found.');
    }

    // Caller (Export & Analysis screen) holds the foreground service with phase
    // 'processing_with_ai' for the whole flow. No acquire/release here.
    final queue = BackgroundMediaQueue.instance;

    try {
      final filename = file.path.split('/').last;
      final resolvedContentType =
          contentType ?? aiAnalysisVideoContentTypeForFilename(filename);
      final fileSize = await file.length();
      final jobType = _jobTypeForFlow(flowKind);
      final init = await _client.initiatePostMediaAnalysisUpload(
        aiv1.InitiatePostMediaAnalysisUploadRequest(
          jobType: jobType,
          filename: filename,
          fileSize: Int64(fileSize),
          contentType: resolvedContentType,
        ),
      );

      final uploadedParts = <aiv1.UploadPartResult>[];
      var etag = '';

      if (init.isMultipart) {
        var uploadedBytes = 0;
        for (final part in init.parts) {
          final start = part.startByte.toInt();
          final end = part.endByte.toInt();
          final partSize = (end - start) + 1;

          final task = await queue.enqueueUpload(
            filePath: file.path,
            uploadUrl: part.uploadUrl,
            headers: Map<String, String>.from(init.headers),
            fileSize: partSize,
            tag: 'ai_analysis',
            rangeStart: start,
            rangeEnd: end,
          );

          final completed = await queue.awaitTask(task.id);
          if (completed.status != MediaTaskStatus.completed) {
            return AiPostAnalysisResult.failure(
              'AI upload part ${part.partNumber} failed: ${completed.error}',
            );
          }

          uploadedParts.add(
            aiv1.UploadPartResult(
              partNumber: part.partNumber,
              etag: (completed as UploadTask).etag?.replaceAll('"', '') ?? '',
            ),
          );
          uploadedBytes += partSize.round();
          final progress = fileSize <= 0
              ? 0.0
              : (uploadedBytes / fileSize).clamp(0.0, 1.0);
          onUploadProgress?.call(progress, 'Uploading AI video');
        }
      } else {
        final task = await queue.enqueueUpload(
          filePath: file.path,
          uploadUrl: init.uploadUrl,
          headers: Map<String, String>.from(init.headers),
          fileSize: fileSize,
          tag: 'ai_analysis',
        );

        final sub = queue.watchTask(task.id).listen((update) {
          onUploadProgress?.call(update.progress, 'Uploading AI video');
        });

        try {
          final completed = await queue.awaitTask(task.id);
          if (completed.status != MediaTaskStatus.completed) {
            return AiPostAnalysisResult.failure(
              'AI upload failed: ${completed.error}',
            );
          }
          etag = (completed as UploadTask).etag?.replaceAll('"', '') ?? '';
        } finally {
          await sub.cancel();
        }
      }

      final submit = aiv1.SubmitPostMediaAnalysisRequest(
        jobType: jobType,
        s3Bucket: init.s3Bucket,
        s3Key: init.s3Key,
        uploadSessionId: init.uploadSessionId,
        uploadId: init.uploadId,
        forceRerun: forceRerun,
        clientRequestId: clientRequestId ?? '',
      );
      if (latitude != null) submit.locationLatitude = latitude;
      if (longitude != null) submit.locationLongitude = longitude;
      if (init.isMultipart) {
        submit.parts.addAll(uploadedParts);
      } else {
        submit.etag = etag;
      }

      onStageChanged?.call('Submitting AI analysis');
      final submitResp = await _client.submitPostMediaAnalysis(submit);
      final submittedJob = submitResp.job;
      if (submittedJob.id.trim().isEmpty) {
        return AiPostAnalysisResult.failure(
          'AI analysis submission failed: missing job id.',
        );
      }

      {
        var lastPollTime = DateTime.now();
        var deadline = lastPollTime.add(pollTimeout);
        while (DateTime.now().isBefore(deadline)) {
          onStageChanged?.call('Analyzing your video');
          final poll = await _client.getPostMediaAnalysisJob(
            aiv1.GetPostMediaAnalysisJobRequest(jobId: submittedJob.id),
          );

          // Extend deadline if app was backgrounded (Future.delayed freezes).
          final now = DateTime.now();
          final elapsed = now.difference(lastPollTime);
          if (elapsed > pollInterval + const Duration(seconds: 5)) {
            final backgroundDuration = elapsed - pollInterval;
            deadline = deadline.add(backgroundDuration);
          }
          lastPollTime = now;

          final polled = poll.job;
          switch (polled.status) {
            case aiv1
                .PostMediaAnalysisJobStatus
                .POST_MEDIA_ANALYSIS_JOB_STATUS_SUCCEEDED:
              if (!polled.hasResult()) {
                return AiPostAnalysisResult.failure(
                  'AI analysis completed without usable result.',
                );
              }
              return AiPostAnalysisResult.success(
                AiAnalysisJobResult(
                  jobId: polled.id,
                  deduplicated: submitResp.deduplicated,
                  analysis: aiAnalysisDataFromProto(
                    polled.result,
                    flowKind: flowKind,
                    analysisJobId: polled.id,
                  ),
                ),
              );
            case aiv1
                .PostMediaAnalysisJobStatus
                .POST_MEDIA_ANALYSIS_JOB_STATUS_FAILED:
            case aiv1
                .PostMediaAnalysisJobStatus
                .POST_MEDIA_ANALYSIS_JOB_STATUS_CANCELLED:
              return AiPostAnalysisResult.failure(
                polled.errorMessage.isNotEmpty
                    ? polled.errorMessage
                    : 'AI analysis failed.',
              );
            case aiv1
                .PostMediaAnalysisJobStatus
                .POST_MEDIA_ANALYSIS_JOB_STATUS_QUEUED:
            case aiv1
                .PostMediaAnalysisJobStatus
                .POST_MEDIA_ANALYSIS_JOB_STATUS_PROCESSING:
            case aiv1
                .PostMediaAnalysisJobStatus
                .POST_MEDIA_ANALYSIS_JOB_STATUS_UNSPECIFIED:
              await Future.delayed(pollInterval);
              break;
          }
        }

        return AiPostAnalysisResult.failure(
          'AI analysis timed out. Please retry before posting.',
        );
      }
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
