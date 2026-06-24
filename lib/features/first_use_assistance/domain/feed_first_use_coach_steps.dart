import 'first_use_intent.dart';

const String feedClientCoachSurfaceId = 'feed_client_coach_v2';
const String feedProCoachSurfaceId = 'feed_pro_coach_v2';

enum FirstUseFeedCoachTarget {
  bottomNavAdd,
  feedInbox,
  translationToggle,
  ccButton,
}

enum FirstUseFeedCoachCopy { clientPost, clientInbox, proLanguage, proInbox }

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
  required bool hasTranslationToggle,
  required bool hasCcButton,
}) {
  return switch (intent) {
    FirstUseIntent.getHelp => _buildClientSteps(
      hasBottomNavAdd: hasBottomNavAdd,
      hasFeedInbox: hasFeedInbox,
    ),
    FirstUseIntent.findWork => _buildProSteps(
      hasFeedInbox: hasFeedInbox,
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
}) {
  if (!hasBottomNavAdd || !hasFeedInbox) {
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
  ];
}

List<FirstUseFeedCoachStepSpec> _buildProSteps({
  required bool hasFeedInbox,
  required bool hasTranslationToggle,
  required bool hasCcButton,
}) {
  if (!hasFeedInbox) {
    return const <FirstUseFeedCoachStepSpec>[];
  }

  final languageTarget = hasTranslationToggle
      ? FirstUseFeedCoachTarget.translationToggle
      : (hasCcButton ? FirstUseFeedCoachTarget.ccButton : null);

  return <FirstUseFeedCoachStepSpec>[
    if (languageTarget != null)
      FirstUseFeedCoachStepSpec(
        target: languageTarget,
        copy: FirstUseFeedCoachCopy.proLanguage,
      ),
    const FirstUseFeedCoachStepSpec(
      target: FirstUseFeedCoachTarget.feedInbox,
      copy: FirstUseFeedCoachCopy.proInbox,
    ),
  ];
}
