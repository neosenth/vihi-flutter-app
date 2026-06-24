import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/ai_post_analysis/data/repositories/ai_post_analysis_repository.dart';
import 'package:vihi/features/ai_post_analysis/domain/entities/ai_post_analysis.dart';
import 'package:vihi/features/ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import 'package:vihi/features/create_post/domain/entities/create_post_flow.dart';

class _FakeSuccessRepo implements AiPostAnalysisRepository {
  @override
  Future<AiPostAnalysisResult<AiAnalysisJobResult>> analyzeVideo({
    required File file,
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
    onUploadProgress?.call(0.5, 'Uploading AI preview');
    onStageChanged?.call('Analyzing preview');
    return AiPostAnalysisResult.success(
      const AiAnalysisJobResult(
        jobId: 'job_1',
        deduplicated: false,
        analysis: AiPostAnalysisData(
          analysisJobId: 'job_1',
          audioPrimaryLocale: 'hi-IN',
          audioLanguageConfidence: 0.88,
          title: 'Fix leaking sink',
          description: 'Sink is leaking and needs immediate repair.',
          hashtags: ['plumbing'],
          estimatedAmount: '500',
          currency: 'INR',
          urgency: 'urgent',
          gigType: 'onsite',
        ),
      ),
    );
  }
}

class _FakeFailureRepo implements AiPostAnalysisRepository {
  @override
  Future<AiPostAnalysisResult<AiAnalysisJobResult>> analyzeVideo({
    required File file,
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
    return AiPostAnalysisResult.failure('timeout');
  }
}

class _FakeRetryingRepo implements AiPostAnalysisRepository {
  final completer = Completer<AiPostAnalysisResult<AiAnalysisJobResult>>();

  String? capturedClientRequestId;

  @override
  Future<AiPostAnalysisResult<AiAnalysisJobResult>> analyzeVideo({
    required File file,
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
  }) {
    capturedClientRequestId = clientRequestId;
    onRetryScheduled?.call(Duration.zero, 1);
    return completer.future;
  }
}

void main() {
  test('ai upload content type follows exported video container', () {
    expect(
      aiAnalysisVideoContentTypeForFilename('/tmp/video_editor_export_1.mp4'),
      'video/mp4',
    );
    expect(
      aiAnalysisVideoContentTypeForFilename('/tmp/video_editor_export_1.MOV'),
      'video/quicktime',
    );
    expect(
      aiAnalysisVideoContentTypeForFilename('/tmp/video_editor_export_1.m4v'),
      'video/x-m4v',
    );
  });

  test('ai provider transitions to success with result data', () async {
    final container = ProviderContainer(
      overrides: [
        aiPostAnalysisRepositoryProvider.overrideWith((ref) {
          return _FakeSuccessRepo();
        }),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(aiPostAnalysisProvider.notifier)
        .startAnalysis(file: File('/tmp/fake.mp4'), flowKind: PostFlowKind.normal);

    final state = container.read(aiPostAnalysisProvider);
    expect(state.phase, AiAnalysisPhase.succeeded);
    expect(state.analysisJobId, 'job_1');
    expect(state.data?.title, 'Fix leaking sink');
    expect(state.data?.audioPrimaryLocale, 'hi-IN');
    expect(state.stageMessage, 'Ready for the next step');
  });

  test('ai provider enters calm retrying state for retryable delays', () async {
    final repo = _FakeRetryingRepo();
    final container = ProviderContainer(
      overrides: [aiPostAnalysisRepositoryProvider.overrideWith((ref) => repo)],
    );
    addTearDown(container.dispose);

    final future = container
        .read(aiPostAnalysisProvider.notifier)
        .startAnalysis(file: File('/tmp/fake.mp4'), flowKind: PostFlowKind.normal);

    await Future<void>.delayed(Duration.zero);

    final retrying = container.read(aiPostAnalysisProvider);
    expect(retrying.phase, AiAnalysisPhase.retrying);
    expect(retrying.stageMessage, 'Finding a clear moment');
    expect(retrying.retryAttempt, 1);
    expect(retrying.stageMessage, isNot(contains('resource exhausted')));
    expect(repo.capturedClientRequestId, isNotEmpty);

    repo.completer.complete(AiPostAnalysisResult.failure('capacity'));
    await future;
  });

  test('ai provider transitions to failed on repository failure', () async {
    final container = ProviderContainer(
      overrides: [
        aiPostAnalysisRepositoryProvider.overrideWith((ref) {
          return _FakeFailureRepo();
        }),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(aiPostAnalysisProvider.notifier)
        .startAnalysis(
          file: File('/tmp/fake.mp4'),
          flowKind: PostFlowKind.normal,
        );

    final state = container.read(aiPostAnalysisProvider);
    expect(state.phase, AiAnalysisPhase.failed);
    expect(state.warning, isNotNull);
    expect(state.error, contains('timeout'));
  });

  test('waiting for export starts a fresh run after terminal state', () async {
    final container = ProviderContainer(
      overrides: [
        aiPostAnalysisRepositoryProvider.overrideWith((ref) {
          return _FakeFailureRepo();
        }),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(aiPostAnalysisProvider.notifier)
        .startAnalysis(
          file: File('/tmp/fake.mp4'),
          flowKind: PostFlowKind.normal,
        );

    container.read(aiPostAnalysisProvider.notifier).markWaitingForExport();

    final state = container.read(aiPostAnalysisProvider);
    expect(state.phase, AiAnalysisPhase.waitingForExport);
    expect(state.started, isFalse);
    expect(state.error, isNull);
  });
}
