import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/ai_post_analysis/data/repositories/ai_post_analysis_repository.dart';
import 'package:vihi/features/ai_post_analysis/domain/entities/ai_post_analysis.dart';
import 'package:vihi/features/ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';

class _FakeSuccessRepo implements AiPostAnalysisRepository {
  @override
  Future<AiPostAnalysisResult<AiAnalysisGigResult>> analyzeVideo({
    required File file,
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
    onUploadProgress?.call(0.5, 'Uploading AI video');
    onStageChanged?.call('Analyzing your video');
    return AiPostAnalysisResult.success(
      const AiAnalysisGigResult(
        gigId: 'gig_1',
        deduplicated: false,
        analysis: AiPostAnalysisData(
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
  Future<AiPostAnalysisResult<AiAnalysisGigResult>> analyzeVideo({
    required File file,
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
    return AiPostAnalysisResult.failure('timeout');
  }
}

void main() {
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
        .startAnalysis(file: File('/tmp/fake.mp4'));

    final state = container.read(aiPostAnalysisProvider);
    expect(state.phase, AiAnalysisPhase.succeeded);
    expect(state.gigId, 'gig_1');
    expect(state.data?.title, 'Fix leaking sink');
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
        .startAnalysis(file: File('/tmp/fake.mp4'));

    final state = container.read(aiPostAnalysisProvider);
    expect(state.phase, AiAnalysisPhase.failed);
    expect(state.warning, isNotNull);
    expect(state.error, contains('timeout'));
  });
}
