import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi/features/ai_post_analysis/data/repositories/ai_post_analysis_repository.dart';
import 'package:vihi/features/ai_post_analysis/domain/ai_analysis_contract.dart';
import 'package:vihi_api/ai/v1/ai.pb.dart' as aiv1;
import 'package:vihi_api/gig/v1/gig.pbenum.dart' as gigv1;

void main() {
  test('aiAnalysisDataFromProto preserves canonical whole-unit values', () {
    final result = aiv1.TaskAnalysisResult(
      title: 'MacBook Performance Repair',
      description: 'Diagnose and improve a slow MacBook.',
      estimatedPrice: Int64(1200),
      currency: 'INR',
      hashtags: ['macbook', 'repair'],
      gigType: gigv1.GigType.GIG_TYPE_ONSITE,
      estimatedDuration: '3 hours',
      category: 'repair',
      urgency: gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY,
    );

    final data = aiAnalysisDataFromProto(result);

    expect(data.estimatedAmount, '1200');
    expect(data.currency, 'INR');
    expect(data.urgency, 'high_priority');
    expect(data.hashtags, ['macbook', 'repair']);
    expect(data.gigType, 'onsite');
  });

  test('aiAnalysisDataFromProto does not invent fallback urgency or currency', () {
    final result = aiv1.TaskAnalysisResult(
      title: 'MacBook Performance Repair',
      description: 'Diagnose and improve a slow MacBook.',
      estimatedPrice: Int64(900),
      currency: '',
      urgency: gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED,
    );

    final data = aiAnalysisDataFromProto(result);

    expect(data.estimatedAmount, '900');
    expect(data.currency, isEmpty);
    expect(data.urgency, isEmpty);
  });

  test('canonical AI helpers only accept exact urgency keys', () {
    expect(canonicalAiUrgencyKey('urgent'), 'urgent');
    expect(canonicalAiUrgencyKey('high_priority'), 'high_priority');
    expect(canonicalAiUrgencyKey('regular'), 'regular');
    expect(canonicalAiUrgencyKey('URGENT'), isEmpty);
    expect(canonicalAiUrgencyKey('normal'), isEmpty);
  });

  test('AI suggested amount formatter does not fall back to rupee', () {
    expect(
      formatAiSuggestedAmount(currency: 'INR', amount: '1200'),
      '₹1200',
    );
    expect(
      formatAiSuggestedAmount(currency: 'USD', amount: '1200'),
      '\$1200',
    );
    expect(
      formatAiSuggestedAmount(currency: '', amount: '1200'),
      '1200',
    );
    expect(
      formatAiSuggestedAmount(currency: 'EUR', amount: '1200'),
      'EUR 1200',
    );
  });
}
