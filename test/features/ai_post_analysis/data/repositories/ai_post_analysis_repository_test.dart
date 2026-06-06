import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi/features/ai_post_analysis/data/repositories/ai_post_analysis_repository.dart';
import 'package:vihi/features/ai_post_analysis/domain/ai_analysis_contract.dart';
import 'package:vihi/features/create_post/domain/entities/create_post_flow.dart';
import 'package:vihi_api/ai/v1/ai.pb.dart' as aiv1;
import 'package:vihi_api/gig/v1/gig.pbenum.dart' as gigv1;

class _RecordingTransport implements connect.Transport {
  _RecordingTransport(Object outcome) : outcomes = Queue<Object>.of([outcome]);

  _RecordingTransport.sequence(Iterable<Object> outcomes)
    : outcomes = Queue<Object>.of(outcomes);

  final Queue<Object> outcomes;
  final requests = <aiv1.AnalyzePostMediaPreviewRequest>[];
  final procedures = <String>[];

  @override
  Future<connect.UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    connect.Spec<I, O> spec,
    I input, [
    connect.CallOptions? options,
  ]) async {
    procedures.add(spec.procedure);
    if (input is aiv1.AnalyzePostMediaPreviewRequest) {
      requests.add(input);
      final outcome = outcomes.length > 1
          ? outcomes.removeFirst()
          : outcomes.first;
      if (outcome is connect.ConnectException) {
        throw outcome;
      }
      return connect.UnaryResponse<I, O>(
        spec,
        connect.Headers(),
        outcome as O,
        connect.Headers(),
      );
    }
    throw StateError('Unexpected unary request ${spec.procedure}');
  }

  @override
  Future<connect.StreamResponse<I, O>> stream<
    I extends Object,
    O extends Object
  >(connect.Spec<I, O> spec, Stream<I> input, [connect.CallOptions? options]) {
    throw UnimplementedError();
  }
}

Future<File> _writeTempPreview(
  List<int> bytes, {
  String suffix = '.mp4',
}) async {
  final dir = await Directory.systemTemp.createTemp('ai-preview-test-');
  final file = File('${dir.path}/preview$suffix');
  addTearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });
  return file.writeAsBytes(bytes);
}

aiv1.AnalyzePostMediaPreviewResponse _previewResponse({
  String jobId = 'job-direct',
  bool deduplicated = false,
}) {
  return aiv1.AnalyzePostMediaPreviewResponse(
    deduplicated: deduplicated,
    job: aiv1.PostMediaAnalysisJob(
      id: jobId,
      jobType:
          aiv1.PostMediaAnalysisJobType.POST_MEDIA_ANALYSIS_JOB_TYPE_GIG_POST,
      status: aiv1
          .PostMediaAnalysisJobStatus
          .POST_MEDIA_ANALYSIS_JOB_STATUS_SUCCEEDED,
      archiveStatus: aiv1
          .PostMediaAnalysisArchiveStatus
          .POST_MEDIA_ANALYSIS_ARCHIVE_STATUS_STORED,
      contentType: 'video/mp4',
      result: aiv1.PostMediaAnalysisResult(
        audioLanguage: aiv1.AudioLanguageAnalysis(
          primaryLocale: 'hi-IN',
          confidence: 0.86,
          alternatives: ['en-IN'],
          speechPresent: true,
          isMixedLanguage: true,
        ),
        gigPost: aiv1.GigPostAnalysisResult(
          title: 'MacBook Performance Repair',
          description: 'Diagnose and improve a slow MacBook.',
          estimatedPrice: Int64(1200),
          currency: 'INR',
          hashtags: ['macbook', 'repair'],
          gigType: gigv1.GigType.GIG_TYPE_ONSITE,
          estimatedDuration: '3 hours',
          category: 'repair',
          urgency: gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY,
        ),
      ),
    ),
  );
}

void main() {
  test('repository sends one direct preview analysis request', () async {
    final file = await _writeTempPreview([1, 2, 3, 4]);
    final transport = _RecordingTransport(_previewResponse());
    final stages = <String>[];
    final progress = <double>[];

    final result = await AiPostAnalysisRepository(transport).analyzeVideo(
      file: file,
      flowKind: PostFlowKind.gig,
      latitude: 12.34,
      longitude: 56.78,
      clientRequestId: 'client-123',
      onUploadProgress: (value, stage) {
        progress.add(value);
        stages.add(stage);
      },
      onStageChanged: stages.add,
    );

    expect(result.isSuccess, isTrue);
    expect(result.data?.jobId, 'job-direct');
    expect(result.data?.analysis.audioPrimaryLocale, 'hi-IN');
    expect(transport.procedures, ['/ai.v1.AIService/AnalyzePostMediaPreview']);
    expect(transport.requests, hasLength(1));

    final request = transport.requests.single;
    expect(
      request.jobType,
      aiv1.PostMediaAnalysisJobType.POST_MEDIA_ANALYSIS_JOB_TYPE_GIG_POST,
    );
    expect(request.filename, 'preview.mp4');
    expect(request.contentType, 'video/mp4');
    expect(request.media, [1, 2, 3, 4]);
    expect(request.clientRequestId, 'client-123');
    expect(request.locationLatitude, 12.34);
    expect(request.locationLongitude, 56.78);
    expect(stages, contains('Preparing AI preview'));
    expect(stages, contains('Uploading AI preview'));
    expect(stages, contains('Analyzing preview'));
    expect(progress, contains(1.0));
  });

  test('repository rejects oversized preview before network call', () async {
    final file = await _writeTempPreview(
      List<int>.filled(aiInlinePreviewMaxBytes + 1, 1),
    );
    final transport = _RecordingTransport(_previewResponse());

    final result = await AiPostAnalysisRepository(
      transport,
    ).analyzeVideo(file: file, flowKind: PostFlowKind.normal);

    expect(result.isSuccess, isFalse);
    expect(result.error, contains('too large'));
    expect(transport.requests, isEmpty);
  });

  test('repository sends WebM previews with video/webm content type', () async {
    final file = await _writeTempPreview([1, 2, 3, 4], suffix: '.webm');
    final transport = _RecordingTransport(_previewResponse());

    final result = await AiPostAnalysisRepository(
      transport,
    ).analyzeVideo(file: file, flowKind: PostFlowKind.normal);

    expect(result.isSuccess, isTrue);
    expect(transport.requests, hasLength(1));
    expect(transport.requests.single.filename, 'preview.webm');
    expect(transport.requests.single.contentType, 'video/webm');
  });

  test('repository retries retryable capacity responses', () async {
    final file = await _writeTempPreview([1, 2, 3, 4]);
    final transport = _RecordingTransport.sequence([
      connect.ConnectException(
        connect.Code.resourceExhausted,
        'AI analysis capacity is full. Please retry shortly.',
      ),
      _previewResponse(),
    ]);
    final retryDelays = <Duration>[];
    final retryAttempts = <int>[];

    final result =
        await AiPostAnalysisRepository(
          transport,
          analysisRetryDelays: const [Duration.zero],
        ).analyzeVideo(
          file: file,
          flowKind: PostFlowKind.gig,
          clientRequestId: 'client-retry',
          onRetryScheduled: (delay, attempt) {
            retryDelays.add(delay);
            retryAttempts.add(attempt);
          },
        );

    expect(result.isSuccess, isTrue);
    expect(transport.requests, hasLength(2));
    expect(
      transport.requests.map((r) => r.clientRequestId),
      everyElement('client-retry'),
    );
    expect(retryDelays, [Duration.zero]);
    expect(retryAttempts, [1]);
  });

  test('aiAnalysisDataFromProto preserves canonical whole-unit values', () {
    final result = aiv1.PostMediaAnalysisResult(
      audioLanguage: aiv1.AudioLanguageAnalysis(
        primaryLocale: 'hi-IN',
        confidence: 0.86,
        alternatives: ['en-IN'],
        speechPresent: true,
        isMixedLanguage: true,
      ),
      gigPost: aiv1.GigPostAnalysisResult(
        title: 'MacBook Performance Repair',
        description: 'Diagnose and improve a slow MacBook.',
        estimatedPrice: Int64(1200),
        currency: 'INR',
        hashtags: ['macbook', 'repair'],
        gigType: gigv1.GigType.GIG_TYPE_ONSITE,
        estimatedDuration: '3 hours',
        category: 'repair',
        urgency: gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY,
      ),
    );

    final data = aiAnalysisDataFromProto(
      result,
      flowKind: PostFlowKind.gig,
      analysisJobId: 'job-1',
    );

    expect(data.analysisJobId, 'job-1');
    expect(data.audioPrimaryLocale, 'hi-IN');
    expect(data.audioLanguageConfidence, closeTo(0.86, 0.001));
    expect(data.speechPresent, isTrue);
    expect(data.isMixedLanguage, isTrue);
    expect(data.audioAlternatives, ['en-IN']);
    expect(data.estimatedAmount, '1200');
    expect(data.currency, 'INR');
    expect(data.urgency, 'high_priority');
    expect(data.hashtags, ['macbook', 'repair']);
    expect(data.gigType, 'onsite');
  });

  test(
    'aiAnalysisDataFromProto does not invent fallback urgency or currency',
    () {
      final result = aiv1.PostMediaAnalysisResult(
        gigPost: aiv1.GigPostAnalysisResult(
          title: 'MacBook Performance Repair',
          description: 'Diagnose and improve a slow MacBook.',
          estimatedPrice: Int64(900),
          currency: '',
          urgency: gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED,
        ),
      );

      final data = aiAnalysisDataFromProto(
        result,
        flowKind: PostFlowKind.gig,
        analysisJobId: 'job-2',
      );

      expect(data.estimatedAmount, '900');
      expect(data.currency, isEmpty);
      expect(data.urgency, isEmpty);
    },
  );

  test('aiAnalysisDataFromProto maps normal post suggestions separately', () {
    final result = aiv1.PostMediaAnalysisResult(
      audioLanguage: aiv1.AudioLanguageAnalysis(
        primaryLocale: 'en-IN',
        confidence: 0.91,
        speechPresent: true,
      ),
      normalPost: aiv1.NormalPostAnalysisResult(
        suggestedDescription: 'Golden hour walk by the lake.',
        hashtags: ['sunset', 'lake'],
        topics: ['travel', 'nature'],
        category: 'lifestyle',
      ),
    );

    final data = aiAnalysisDataFromProto(
      result,
      flowKind: PostFlowKind.normal,
      analysisJobId: 'job-normal',
    );

    expect(data.analysisJobId, 'job-normal');
    expect(data.description, 'Golden hour walk by the lake.');
    expect(data.hashtags, ['sunset', 'lake']);
    expect(data.topics, ['travel', 'nature']);
    expect(data.category, 'lifestyle');
    expect(data.audioPrimaryLocale, 'en-IN');
    expect(data.audioLanguageConfidence, closeTo(0.91, 0.001));
    expect(data.title, isEmpty);
    expect(data.estimatedAmount, isEmpty);
  });

  test('canonical AI helpers only accept exact urgency keys', () {
    expect(canonicalAiUrgencyKey('urgent'), 'urgent');
    expect(canonicalAiUrgencyKey('high_priority'), 'high_priority');
    expect(canonicalAiUrgencyKey('regular'), 'regular');
    expect(canonicalAiUrgencyKey('URGENT'), isEmpty);
    expect(canonicalAiUrgencyKey('normal'), isEmpty);
  });

  test('AI suggested amount formatter does not fall back to rupee', () {
    expect(formatAiSuggestedAmount(currency: 'INR', amount: '1200'), '₹1200');
    expect(formatAiSuggestedAmount(currency: 'USD', amount: '1200'), '\$1200');
    expect(formatAiSuggestedAmount(currency: '', amount: '1200'), '1200');
    expect(
      formatAiSuggestedAmount(currency: 'EUR', amount: '1200'),
      'EUR 1200',
    );
  });
}
