import 'first_use_intent.dart';

const String feedClientCoachSurfaceId = 'feed_client_coach_v2';
const String feedProCoachSurfaceId = 'feed_pro_coach_v2';

enum FirstUseFeedCoachTarget {
  bottomNavAdd,
  feedInbox,
  feedQuotes,
  gigQuoteCta,
  translationToggle,
  ccButton,
}

enum FirstUseFeedCoachCopy {
  clientPost,
  clientInbox,
  clientQuotes,
  proQuote,
  proLanguage,
  proInbox,
  proQuotes,
}

class FirstUseFeedCoachStepSpec {
  const FirstUseFeedCoachStepSpec({required this.target, required this.copy});

  final FirstUseFeedCoachTarget target;
  final FirstUseFeedCoachCopy copy;
}

String? feedFirstUseCoachSurfaceIdForIntent(FirstUseIntent intent) {
  return switch (intent) {
    FirstUseIntent.getHelp => feedClientCoachSurfaceId,
    FirstUseIntent.findWork => feedProCoachSurfaceId,
    FirstUseIntent.none || FirstUseIntent.skipped => null,
  };
}

List<FirstUseFeedCoachStepSpec> buildFeedFirstUseCoachStepSpecs({
  required FirstUseIntent intent,
  required bool hasBottomNavAdd,
  required bool hasFeedInbox,
  required bool hasFeedQuotes,
  required bool hasGigQuoteCta,
  required bool hasTranslationToggle,
  required bool hasCcButton,
}) {
  return switch (intent) {
    FirstUseIntent.getHelp => _buildClientSteps(
      hasBottomNavAdd: hasBottomNavAdd,
      hasFeedInbox: hasFeedInbox,
      hasFeedQuotes: hasFeedQuotes,
    ),
    FirstUseIntent.findWork => _buildProSteps(
      hasFeedInbox: hasFeedInbox,
      hasFeedQuotes: hasFeedQuotes,
      hasGigQuoteCta: hasGigQuoteCta,
      hasTranslationToggle: hasTranslationToggle,
      hasCcButton: hasCcButton,
    ),
    FirstUseIntent.none ||
    FirstUseIntent.skipped => const <FirstUseFeedCoachStepSpec>[],
  };
}

List<FirstUseFeedCoachStepSpec> _buildClientSteps({
  required bool hasBottomNavAdd,
  required bool hasFeedInbox,
  required bool hasFeedQuotes,
}) {
  if (!hasBottomNavAdd || !hasFeedInbox || !hasFeedQuotes) {
    return const <FirstUseFeedCoachStepSpec>[];
  }

  return const <FirstUseFeedCoachStepSpec>[
    FirstUseFeedCoachStepSpec(
      target: FirstUseFeedCoachTarget.bottomNavAdd,
      copy: FirstUseFeedCoachCopy.clientPost,
    ),
    FirstUseFeedCoachStepSpec(
      target: FirstUseFeedCoachTarget.feedInbox,
      copy: FirstUseFeedCoachCopy.clientInbox,
    ),
    FirstUseFeedCoachStepSpec(
      target: FirstUseFeedCoachTarget.feedQuotes,
      copy: FirstUseFeedCoachCopy.clientQuotes,
    ),
  ];
}

List<FirstUseFeedCoachStepSpec> _buildProSteps({
  required bool hasFeedInbox,
  required bool hasFeedQuotes,
  required bool hasGigQuoteCta,
  required bool hasTranslationToggle,
  required bool hasCcButton,
}) {
  if (!hasGigQuoteCta || !hasFeedInbox || !hasFeedQuotes) {
    return const <FirstUseFeedCoachStepSpec>[];
  }

  final languageTarget = hasTranslationToggle
      ? FirstUseFeedCoachTarget.translationToggle
      : (hasCcButton ? FirstUseFeedCoachTarget.ccButton : null);

  return <FirstUseFeedCoachStepSpec>[
    const FirstUseFeedCoachStepSpec(
      target: FirstUseFeedCoachTarget.gigQuoteCta,
      copy: FirstUseFeedCoachCopy.proQuote,
    ),
    if (languageTarget != null)
      FirstUseFeedCoachStepSpec(
        target: languageTarget,
        copy: FirstUseFeedCoachCopy.proLanguage,
      ),
    const FirstUseFeedCoachStepSpec(
      target: FirstUseFeedCoachTarget.feedInbox,
      copy: FirstUseFeedCoachCopy.proInbox,
    ),
    const FirstUseFeedCoachStepSpec(
      target: FirstUseFeedCoachTarget.feedQuotes,
      copy: FirstUseFeedCoachCopy.proQuotes,
    ),
  ];
}
