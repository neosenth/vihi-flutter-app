import 'dart:async';
import 'dart:io' as io;

import 'package:connectrpc/connect.dart' as connect;
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/ai/v1/ai.connect.client.dart';
import 'package:vihi_api/ai/v1/ai.pb.dart' as aiv1;
import 'package:vihi_api/ai/v1/ai.pbenum.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/services/background_media_queue.dart';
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
    String contentType = 'video/mp4',
    double? latitude,
    double? longitude,
    String? clientRequestId,
    bool forceRerun = false,
    Duration pollTimeout = const Duration(minutes: 2),
    Duration pollInterval = const Duration(seconds: 2),
    void Function(double progress, String stage)? onUploadProgress,
    void Function(String stage)? onStageChanged,
  }) async {
    try {
      if (!file.existsSync()) {
        return AiPostAnalysisResult.failure('AI export file not found.');
      }

      final filename = file.path.split('/').last;
      final fileSize = await file.length();
      final init = await _client.initiateJobPostVideoAnalysisUpload(
        aiv1.InitiateJobPostVideoAnalysisUploadRequest(
          filename: filename,
          fileSize: Int64(fileSize),
          contentType: contentType,
        ),
      );

      final uploadedParts = <aiv1.UploadPartResult>[];
      var etag = '';
      final queue = BackgroundMediaQueue.instance;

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

      final submit = aiv1.SubmitJobPostVideoAnalysisRequest(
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
      final submitResp = await _client.submitJobPostVideoAnalysis(submit);
      final job = submitResp.job;
      if (job.id.trim().isEmpty) {
        return AiPostAnalysisResult.failure(
          'AI analysis submission failed: missing job id.',
        );
      }

      // Acquire foreground service for AI analysis polling (shows notification).
      await BackgroundMediaQueue.instance.acquireServerProcessingHold(
        phase: 'ai_processing',
      );

      try {
        var lastPollTime = DateTime.now();
        var deadline = lastPollTime.add(pollTimeout);
        while (DateTime.now().isBefore(deadline)) {
          onStageChanged?.call('Analyzing your video');
          final poll = await _client.getJobPostVideoAnalysisJob(
            aiv1.GetJobPostVideoAnalysisJobRequest(jobId: job.id),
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
            case JobPostVideoAnalysisJobStatus.JOB_POST_VIDEO_ANALYSIS_JOB_STATUS_SUCCEEDED:
              if (!polled.hasResult()) {
                return AiPostAnalysisResult.failure(
                  'AI analysis completed without usable result.',
                );
              }
              return AiPostAnalysisResult.success(
                AiAnalysisJobResult(
                  jobId: polled.id,
                  deduplicated: submitResp.deduplicated,
                  analysis: _toAnalysisData(polled.result),
                ),
              );
            case JobPostVideoAnalysisJobStatus.JOB_POST_VIDEO_ANALYSIS_JOB_STATUS_FAILED:
            case JobPostVideoAnalysisJobStatus.JOB_POST_VIDEO_ANALYSIS_JOB_STATUS_CANCELLED:
              return AiPostAnalysisResult.failure(
                polled.errorMessage.isNotEmpty
                    ? polled.errorMessage
                    : 'AI analysis failed.',
              );
            case JobPostVideoAnalysisJobStatus.JOB_POST_VIDEO_ANALYSIS_JOB_STATUS_QUEUED:
            case JobPostVideoAnalysisJobStatus.JOB_POST_VIDEO_ANALYSIS_JOB_STATUS_PROCESSING:
            case JobPostVideoAnalysisJobStatus.JOB_POST_VIDEO_ANALYSIS_JOB_STATUS_UNSPECIFIED:
              await Future.delayed(pollInterval);
              break;
          }
        }

        return AiPostAnalysisResult.failure(
          'AI analysis timed out. You can continue with manual details.',
        );
      } finally {
        BackgroundMediaQueue.instance.releaseServerProcessingHold();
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

  AiPostAnalysisData _toAnalysisData(aiv1.TaskAnalysisResult result) {
    final tags = result.tags
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    final estimatedAmount = _toDisplayAmount(result.estimatedPrice.toInt());

    return AiPostAnalysisData(
      title: result.title.trim(),
      description: result.description.trim(),
      tags: tags,
      estimatedAmount: estimatedAmount,
      currency: result.currency.trim().isEmpty
          ? 'INR'
          : result.currency.trim().toUpperCase(),
      urgency: _mapUrgency(result.urgency),
      estimatedDuration: result.estimatedDuration.trim(),
      category: result.category.trim(),
    );
  }

  static String _toDisplayAmount(int smallestUnitValue) {
    if (smallestUnitValue <= 0) return '';
    // Existing job-post amount UI is integer-only.
    return (smallestUnitValue ~/ 100).toString();
  }

  static String _mapUrgency(Urgency urgency) {
    switch (urgency) {
      case Urgency.URGENCY_URGENT:
        return 'urgent';
      case Urgency.URGENCY_HIGH_PRIORITY:
        return 'high_priority';
      case Urgency.URGENCY_REGULAR:
      case Urgency.URGENCY_UNSPECIFIED:
        return 'custom';
    }
    return 'custom';
  }
}

final aiPostAnalysisRepositoryProvider = Provider<AiPostAnalysisRepository>((
  ref,
) {
  final transport = ref.watch(transportProvider);
  return AiPostAnalysisRepository(transport);
});
