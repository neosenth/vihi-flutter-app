class AiPostAnalysisData {
  final String title;
  final String description;
  final List<String> tags;
  final String estimatedAmount;
  final String currency;
  final String urgency;
  final String estimatedDuration;
  final String category;

  const AiPostAnalysisData({
    this.title = '',
    this.description = '',
    this.tags = const [],
    this.estimatedAmount = '',
    this.currency = 'INR',
    this.urgency = '',
    this.estimatedDuration = '',
    this.category = '',
  });

  bool get hasContent =>
      title.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      tags.isNotEmpty ||
      estimatedAmount.trim().isNotEmpty;
}
