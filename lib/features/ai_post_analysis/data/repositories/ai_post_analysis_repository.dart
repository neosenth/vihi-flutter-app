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

class AiAnalysisGigResult {
  final String gigId;
  final AiPostAnalysisData analysis;
  final bool deduplicated;

  const AiAnalysisGigResult({
    required this.gigId,
    required this.analysis,
    required this.deduplicated,
  });
}

class AiPostAnalysisRepository {
  AiPostAnalysisRepository(this._transport);

  final connect.Transport _transport;

  AIServiceClient get _client => AIServiceClient(_transport);

  Future<AiPostAnalysisResult<AiAnalysisGigResult>> analyzeVideo({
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
    if (!file.existsSync()) {
      return AiPostAnalysisResult.failure('AI export file not found.');
    }

    // Caller (Export & Analysis screen) holds the foreground service with phase
    // 'processing_with_ai' for the whole flow. No acquire/release here.
    final queue = BackgroundMediaQueue.instance;

    try {
      final filename = file.path.split('/').last;
      final fileSize = await file.length();
      final init = await _client.initiateGigPostVideoAnalysisUpload(
        aiv1.InitiateGigPostVideoAnalysisUploadRequest(
          filename: filename,
          fileSize: Int64(fileSize),
          contentType: contentType,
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

      final submit = aiv1.SubmitGigPostVideoAnalysisRequest(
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
      final submitResp = await _client.submitGigPostVideoAnalysis(submit);
      final gig = submitResp.gig;
      if (gig.id.trim().isEmpty) {
        return AiPostAnalysisResult.failure(
          'AI analysis submission failed: missing gig id.',
        );
      }

      {
        var lastPollTime = DateTime.now();
        var deadline = lastPollTime.add(pollTimeout);
        while (DateTime.now().isBefore(deadline)) {
          onStageChanged?.call('Analyzing your video');
          final poll = await _client.getGigPostVideoAnalysisGig(
            aiv1.GetGigPostVideoAnalysisGigRequest(gigId: gig.id),
          );

          // Extend deadline if app was backgrounded (Future.delayed freezes).
          final now = DateTime.now();
          final elapsed = now.difference(lastPollTime);
          if (elapsed > pollInterval + const Duration(seconds: 5)) {
            final backgroundDuration = elapsed - pollInterval;
            deadline = deadline.add(backgroundDuration);
          }
          lastPollTime = now;

          final polled = poll.gig;
          switch (polled.status) {
            case GigPostVideoAnalysisGigStatus
                .GIG_POST_VIDEO_ANALYSIS_GIG_STATUS_SUCCEEDED:
              if (!polled.hasResult()) {
                return AiPostAnalysisResult.failure(
                  'AI analysis completed without usable result.',
                );
              }
              return AiPostAnalysisResult.success(
                AiAnalysisGigResult(
                  gigId: polled.id,
                  deduplicated: submitResp.deduplicated,
                  analysis: _toAnalysisData(polled.result),
                ),
              );
            case GigPostVideoAnalysisGigStatus
                .GIG_POST_VIDEO_ANALYSIS_GIG_STATUS_FAILED:
            case GigPostVideoAnalysisGigStatus
                .GIG_POST_VIDEO_ANALYSIS_GIG_STATUS_CANCELLED:
              return AiPostAnalysisResult.failure(
                polled.errorMessage.isNotEmpty
                    ? polled.errorMessage
                    : 'AI analysis failed.',
              );
            case GigPostVideoAnalysisGigStatus
                .GIG_POST_VIDEO_ANALYSIS_GIG_STATUS_QUEUED:
            case GigPostVideoAnalysisGigStatus
                .GIG_POST_VIDEO_ANALYSIS_GIG_STATUS_PROCESSING:
            case GigPostVideoAnalysisGigStatus
                .GIG_POST_VIDEO_ANALYSIS_GIG_STATUS_UNSPECIFIED:
              await Future.delayed(pollInterval);
              break;
          }
        }

        return AiPostAnalysisResult.failure(
          'AI analysis timed out. You can continue with manual details.',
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
    // Existing gig-post amount UI is integer-only.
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
        return 'regular';
    }
    return 'regular';
  }
}

final aiPostAnalysisRepositoryProvider = Provider<AiPostAnalysisRepository>((
  ref,
) {
  final transport = ref.watch(transportProvider);
  return AiPostAnalysisRepository(transport);
});
