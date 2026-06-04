import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../create_post/presentation/providers/video_post_provider.dart';
import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../data/first_use_assistance_repository.dart';
import '../../domain/feed_first_use_coach_steps.dart';
import '../../domain/first_use_intent.dart';
import '../providers/first_use_assistance_provider.dart';
import '../providers/first_use_coach_target_keys_provider.dart';
import 'first_use_coach_overlay.dart';

class FeedFirstUseCoachHost extends ConsumerStatefulWidget {
  const FeedFirstUseCoachHost({
    super.key,
    required this.child,
    required this.isFeedTabVisible,
  });

  final Widget child;
  final bool isFeedTabVisible;

  @override
  ConsumerState<FeedFirstUseCoachHost> createState() =>
      _FeedFirstUseCoachHostState();
}

class _FeedFirstUseCoachHostState extends ConsumerState<FeedFirstUseCoachHost>
    with WidgetsBindingObserver {
  final Set<String> _seenSurfaceIds = <String>{};
  Timer? _targetRetryTimer;
  List<FirstUseCoachStep>? _activeSteps;
  String? _activeSurfaceId;
  bool _checkingSurface = false;
  bool _pausedForCoach = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _targetRetryTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _activeSteps != null) {
      unawaited(_hideCoach(markSeen: false));
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final firstUseState = ref.watch(firstUseAssistanceProvider).asData?.value;
    final postState = ref.watch(videoPostProvider);
    final isEligible = _isEligibleNow(
      firstUseState,
      postState.isPostInProgress,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncCoachEligibility(firstUseState, isEligible: isEligible);
    });

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_activeSteps != null)
          FirstUseCoachOverlay(
            steps: _activeSteps!,
            stepLabelBuilder: (currentStep, totalSteps) =>
                context.l10n.firstUseCoachStepOf(currentStep, totalSteps),
            nextLabel: context.l10n.next,
            gotItLabel: context.l10n.firstUseCoachGotIt,
            skipLabel: context.l10n.skip,
            onFinished: () => unawaited(_hideCoach(markSeen: true)),
            onSkipped: () => unawaited(_hideCoach(markSeen: true)),
          ),
      ],
    );
  }

  void _syncCoachEligibility(
    FirstUseAssistanceState? firstUseState, {
    required bool isEligible,
  }) {
    if (!isEligible || firstUseState == null) {
      _targetRetryTimer?.cancel();
      _targetRetryTimer = null;
      if (_activeSteps != null) {
        unawaited(_hideCoach(markSeen: false));
      }
      return;
    }

    if (_activeSteps != null) return;
    unawaited(_maybeStartCoach(firstUseState.selectedIntent));
  }

  Future<void> _maybeStartCoach(FirstUseIntent intent) async {
    if (_activeSteps != null || _checkingSurface) return;

    final surfaceId = feedFirstUseCoachSurfaceIdForIntent(intent);
    if (surfaceId == null || _seenSurfaceIds.contains(surfaceId)) return;

    _checkingSurface = true;
    try {
      final repository = ref.read(firstUseAssistanceRepositoryProvider);
      final hasSeenSurface = await repository.hasSeenSurface(surfaceId);
      if (!mounted) return;
      if (hasSeenSurface) {
        _seenSurfaceIds.add(surfaceId);
        _targetRetryTimer?.cancel();
        _targetRetryTimer = null;
        return;
      }

      final steps = _buildLocalizedSteps(intent);
      if (steps.isEmpty) {
        _scheduleTargetRetry();
        return;
      }

      _targetRetryTimer?.cancel();
      _targetRetryTimer = null;
      setState(() {
        _activeSurfaceId = surfaceId;
        _activeSteps = steps;
      });
      _pauseFeedVideo();
    } finally {
      _checkingSurface = false;
    }
  }

  List<FirstUseCoachStep> _buildLocalizedSteps(FirstUseIntent intent) {
    final keys = ref.read(firstUseCoachTargetKeysProvider);
    final specs = buildFeedFirstUseCoachStepSpecs(
      intent: intent,
      hasBottomNavAdd: _hasUsableTarget(keys.bottomNavAdd),
      hasFeedInbox: _hasUsableTarget(keys.feedInbox),
      hasFeedQuotes: _hasUsableTarget(keys.feedQuotes),
      hasGigQuoteCta: _hasUsableTarget(keys.gigQuoteCta),
      hasTranslationToggle: _hasUsableTarget(keys.translationToggle),
      hasCcButton: _hasUsableTarget(keys.ccButton),
    );

    return specs
        .map((spec) {
          final copy = _copyFor(spec.copy);
          return FirstUseCoachStep(
            targetKey: _keyFor(spec.target, keys),
            title: copy.title,
            body: copy.body,
          );
        })
        .toList(growable: false);
  }

  ({String title, String body}) _copyFor(FirstUseFeedCoachCopy copy) {
    final l10n = context.l10n;
    return switch (copy) {
      FirstUseFeedCoachCopy.clientPost => (
        title: l10n.firstUseCoachClientPostTitle,
        body: l10n.firstUseCoachClientPostBody,
      ),
      FirstUseFeedCoachCopy.clientInbox => (
        title: l10n.firstUseCoachClientInboxTitle,
        body: l10n.firstUseCoachClientInboxBody,
      ),
      FirstUseFeedCoachCopy.clientQuotes => (
        title: l10n.firstUseCoachClientQuotesTitle,
        body: l10n.firstUseCoachClientQuotesBody,
      ),
      FirstUseFeedCoachCopy.proQuote => (
        title: l10n.firstUseCoachProQuoteTitle,
        body: l10n.firstUseCoachProQuoteBody,
      ),
      FirstUseFeedCoachCopy.proLanguage => (
        title: l10n.firstUseCoachProLanguageTitle,
        body: l10n.firstUseCoachProLanguageBody,
      ),
      FirstUseFeedCoachCopy.proInbox => (
        title: l10n.firstUseCoachProInboxTitle,
        body: l10n.firstUseCoachProInboxBody,
      ),
      FirstUseFeedCoachCopy.proQuotes => (
        title: l10n.firstUseCoachProQuotesTitle,
        body: l10n.firstUseCoachProQuotesBody,
      ),
    };
  }

  GlobalKey _keyFor(
    FirstUseFeedCoachTarget target,
    FirstUseCoachTargetKeys keys,
  ) {
    return switch (target) {
      FirstUseFeedCoachTarget.bottomNavAdd => keys.bottomNavAdd,
      FirstUseFeedCoachTarget.feedInbox => keys.feedInbox,
      FirstUseFeedCoachTarget.feedQuotes => keys.feedQuotes,
      FirstUseFeedCoachTarget.gigQuoteCta => keys.gigQuoteCta,
      FirstUseFeedCoachTarget.translationToggle => keys.translationToggle,
      FirstUseFeedCoachTarget.ccButton => keys.ccButton,
    };
  }

  void _scheduleTargetRetry() {
    if (_targetRetryTimer?.isActive == true) return;
    _targetRetryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _activeSteps != null) return;
      final firstUseState = ref.read(firstUseAssistanceProvider).asData?.value;
      final isPostInProgress = ref.read(videoPostProvider).isPostInProgress;
      if (!_isEligibleNow(firstUseState, isPostInProgress)) {
        _targetRetryTimer?.cancel();
        _targetRetryTimer = null;
        return;
      }
      unawaited(_maybeStartCoach(firstUseState!.selectedIntent));
    });
  }

  Future<void> _hideCoach({required bool markSeen}) async {
    final surfaceId = _activeSurfaceId;
    if (_activeSteps == null && surfaceId == null) return;

    if (mounted) {
      setState(() {
        _activeSteps = null;
        _activeSurfaceId = null;
      });
    } else {
      _activeSteps = null;
      _activeSurfaceId = null;
    }

    if (markSeen && surfaceId != null) {
      _seenSurfaceIds.add(surfaceId);
      await ref
          .read(firstUseAssistanceRepositoryProvider)
          .markSurfaceSeen(surfaceId);
    }
    _resumeFeedVideoIfNeeded();
  }

  bool _isEligibleNow(
    FirstUseAssistanceState? firstUseState,
    bool isPostInProgress,
  ) {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final isAppResumed =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    final isRouteCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    return widget.isFeedTabVisible &&
        isRouteCurrent &&
        isAppResumed &&
        !isPostInProgress &&
        _isFirstUseComplete(firstUseState);
  }

  bool _isFirstUseComplete(FirstUseAssistanceState? state) {
    if (state == null || !state.roleChoiceSeen) return false;
    return switch (state.selectedIntent) {
      FirstUseIntent.getHelp => state.clientIntroSeen,
      FirstUseIntent.findWork => state.proIntroSeen,
      FirstUseIntent.none || FirstUseIntent.skipped => false,
    };
  }

  bool _hasUsableTarget(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return false;
    }
    return renderObject.size.width > 0 && renderObject.size.height > 0;
  }

  void _pauseFeedVideo() {
    if (_pausedForCoach) return;
    _pausedForCoach = true;
    ref.read(globalVideoPlayerPoolProvider).pauseCurrent(ownerId: 'feed');
  }

  void _resumeFeedVideoIfNeeded() {
    if (!_pausedForCoach) return;
    _pausedForCoach = false;
    final firstUseState = ref.read(firstUseAssistanceProvider).asData?.value;
    final isPostInProgress = ref.read(videoPostProvider).isPostInProgress;
    if (_isEligibleNow(firstUseState, isPostInProgress)) {
      ref.read(globalVideoPlayerPoolProvider).playCurrent(ownerId: 'feed');
    }
  }
}
