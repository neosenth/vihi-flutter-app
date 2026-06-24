class AiPostAnalysisData {
  final String analysisJobId;
  final String audioPrimaryLocale;
  final double audioLanguageConfidence;
  final bool speechPresent;
  final bool isMixedLanguage;
  final List<String> audioAlternatives;
  final String title;
  final String description;
  final List<String> hashtags;
  final List<String> topics;
  final String category;

  const AiPostAnalysisData({
    this.analysisJobId = '',
    this.audioPrimaryLocale = '',
    this.audioLanguageConfidence = 0,
    this.speechPresent = false,
    this.isMixedLanguage = false,
    this.audioAlternatives = const [],
    this.title = '',
    this.description = '',
    this.hashtags = const [],
    this.topics = const [],
    this.category = '',
  });

  bool get hasContent =>
      title.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      hashtags.isNotEmpty ||
      topics.isNotEmpty;
}
