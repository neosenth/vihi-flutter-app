class AiPostAnalysisData {
  final String title;
  final String description;
  final List<String> hashtags;
  final String estimatedAmount;
  final String currency;
  final String urgency;
  final String gigType;
  final String estimatedDuration;
  final String category;

  const AiPostAnalysisData({
    this.title = '',
    this.description = '',
    this.hashtags = const [],
    this.estimatedAmount = '',
    this.currency = '',
    this.urgency = '',
    this.gigType = '',
    this.estimatedDuration = '',
    this.category = '',
  });

  bool get hasContent =>
      title.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      hashtags.isNotEmpty ||
      estimatedAmount.trim().isNotEmpty;
}
