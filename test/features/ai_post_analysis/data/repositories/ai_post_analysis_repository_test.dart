import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi/features/ai_post_analysis/data/repositories/ai_post_analysis_repository.dart';
import 'package:vihi/features/ai_post_analysis/domain/ai_analysis_contract.dart';
import 'package:vihi/features/create_post/domain/entities/create_post_flow.dart';
import 'package:vihi_api/ai/v1/ai.pb.dart' as aiv1;
import 'package:vihi_api/gig/v1/gig.pbenum.dart' as gigv1;

void main() {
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
