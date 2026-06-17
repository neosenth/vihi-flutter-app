import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:world_countries/world_countries.dart';
import 'package:path_provider/path_provider.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/search/v1/search.pbenum.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/shell_path_holder.dart';
import '../../../../core/l10n/localized_text_value.dart';
import '../../../../core/services/video_controller.dart';
import '../../../../core/util/server_convergence.dart';
import '../../../../core/util/currency_catalog.dart';
import '../../../../core/util/currency_format.dart';
import '../../../video_editor/data/video_thumbnail_service.dart';
import '../../../ai_post_analysis/domain/ai_analysis_contract.dart';
import '../../../ai_post_analysis/domain/entities/ai_post_analysis.dart';
import '../../../ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../feed/domain/content_presentation_override.dart';
import '../../../feed/presentation/providers/content_presentation_overrides.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../../first_use_assistance/domain/first_use_intent.dart';
import '../../../first_use_assistance/presentation/widgets/first_use_nudge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../../../shared/widgets/currency_picker_bottom_sheet.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../gig/data/repositories/gig_repository.dart';
import '../providers/video_post_provider.dart';
import '../../data/repositories/content_repository.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import '../../domain/create_post_constraints.dart';
import '../../domain/entities/post_metadata.dart';
import '../../domain/entities/create_post_flow.dart';
import '../../domain/entities/post_location.dart';
import '../providers/video_export_provider.dart';
import '../providers/create_post_draft_provider.dart';
import '../providers/post_location_capture_provider.dart';
import '../../../video_editor/data/native_export_config.dart';
import '../../../video_editor/domain/video_duration_limit.dart';
import '../../../video_editor/domain/video_editor_composition.dart';
import '../../../video_player/domain/feed_content_mappers.dart';
import '../widgets/post_input_widgets.dart';
import '../widgets/post_location_confirmation_sheet.dart';
import '../widgets/urgency_selection_widgets.dart';
import '../../../profile/presentation/providers/profile_feed_list_providers.dart';
import '../../../profile/presentation/providers/user_gig_posted_videos_list_provider.dart';
import '../../../profile/presentation/providers/user_videos_list_provider.dart';
import '../../../search/data/repositories/search_repository.dart';
import '../../../search/domain/entities/hashtag_search_result.dart';
import '../../../search/domain/entities/discover_result_item.dart';

/// A selectable service category for the event-request intake. Client-side
/// constants for now (lead categories Makeup + Décor); the canonical taxonomy
/// will move server-side later in the pivot.
class EventRequestCategory {
  const EventRequestCategory({required this.id, required this.color});

  final String id;
  final Color color;
}

/// Lead categories for the celebrations pivot. [id] doubles as the
/// `category_id` sent to the gig service and the AI-analysis category token.
const List<EventRequestCategory> kEventRequestCategories = [
  EventRequestCategory(id: 'makeup', color: Color(0xFFD81B60)),
  EventRequestCategory(id: 'decor', color: Color(0xFF6A1B9A)),
];

class NewPostScreen extends ConsumerStatefulWidget {
  const NewPostScreen({super.key, required this.args});

  final PostDescriptionRouteArgs args;

  VideoEditMetadata? get metadata => args.metadata;

  contentv1.Content? get content => args.content;

  AssetEntity? get asset => args.asset ?? args.metadata?.asset;

  PostFlowKind get flowKind => args.flowKind;
  bool get isTask => flowKind.isGig;

  /// True when this screen is the description step (Edit → Description → Cover → Submit).
  bool get isDescriptionFirstMode =>
      args.entryMode == CreatePostEntryMode.descriptionFirst && asset != null;

  @override
  ConsumerState<NewPostScreen> createState() => _NewPostScreenState();
}

@visibleForTesting
class BackToEditorConfirmationCopy {
  const BackToEditorConfirmationCopy({
    required this.title,
    required this.message,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String cancelLabel;
  final String confirmLabel;
}

@visibleForTesting
BackToEditorConfirmationCopy backToEditorConfirmationCopyFor(
  VideoExportState export, {
  AppLocalizations? l10n,
}) {
  if (export.isExporting || export.aiPreviewExporting) {
    return BackToEditorConfirmationCopy(
      title: l10n?.backToEditorTitle ?? 'Go back to editor?',
      message:
          l10n?.backToEditorPreparingMessage ??
          'Your video is still being prepared. If you go back now, we will stop this step and you will need to prepare the video again before posting.',
      cancelLabel: l10n?.stayHere ?? 'Stay here',
      confirmLabel: l10n?.stopAndGoBack ?? 'Stop and go back',
    );
  }

  final hasExportError =
      export.error?.trim().isNotEmpty == true ||
      export.aiPreviewError?.trim().isNotEmpty == true;
  if (hasExportError) {
    return BackToEditorConfirmationCopy(
      title: l10n?.backToEditorTitle ?? 'Go back to editor?',
      message:
          l10n?.backToEditorExportErrorMessage ??
          'The video did not finish preparing. You can stay here and try again, or go back to edit your video.',
      cancelLabel: l10n?.stayHere ?? 'Stay here',
      confirmLabel: l10n?.goBack ?? 'Go back',
    );
  }

  if (export.processedFile != null) {
    return BackToEditorConfirmationCopy(
      title: l10n?.backToEditorTitle ?? 'Go back to editor?',
      message:
          l10n?.backToEditorReadyMessage ??
          'Your video is ready for posting. Going back will discard this prepared version, so you will need to prepare it again after editing.',
      cancelLabel: l10n?.keepEditingPost ?? 'Keep editing post',
      confirmLabel: l10n?.goBack ?? 'Go back',
    );
  }

  return BackToEditorConfirmationCopy(
    title: l10n?.backToEditorTitle ?? 'Go back to editor?',
    message:
        l10n?.backToEditorNotReadyMessage ??
        'Your video is not ready yet. Going back will return you to the editor, and you will need to prepare it again before posting.',
    cancelLabel: l10n?.stayHere ?? 'Stay here',
    confirmLabel: l10n?.goBack ?? 'Go back',
  );
}

class _NewPostScreenState extends ConsumerState<NewPostScreen> {
  /// Sanitizes hashtags for API: only alphanumeric, underscore, hyphen allowed.
  /// Replaces spaces with underscores and strips invalid characters.
  static List<String> _sanitizeHashtagsForApi(List<String> tags) {
    const maxLength = 50;
    final seen = <String>{};
    final result = <String>[];
    for (final raw in tags) {
      final sanitized = raw
          .replaceAll(RegExp(r'[^a-zA-Z0-9_\s-]'), '')
          .replaceAll(RegExp(r'\s+'), '_')
          .replaceAll(RegExp(r'_+'), '_')
          .trim()
          .replaceAll(RegExp(r'^_+|_+$'), '')
          .toLowerCase();
      if (sanitized.isNotEmpty &&
          sanitized.length <= maxLength &&
          !seen.contains(sanitized)) {
        seen.add(sanitized);
        result.add(sanitized);
      }
    }
    return result;
  }

  static List<String> _extractHashtagTokens(
    String text, {
    bool requirePrefix = false,
  }) {
    final pattern = requirePrefix
        ? RegExp(r'(?<![A-Za-z0-9_])#([A-Za-z0-9][A-Za-z0-9_-]*)')
        : RegExp(r'(?<![A-Za-z0-9_])#?([A-Za-z0-9][A-Za-z0-9_-]*)');
    final matches = pattern.allMatches(text);
    return matches
        .map((match) => (match.group(1) ?? '').trim())
        .where((tag) => tag.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  static int _parseEstimatedPriceWholeUnits(String? estimatedAmount) {
    if (estimatedAmount == null || estimatedAmount.trim().isEmpty) {
      return 0;
    }
    return int.tryParse(
          estimatedAmount.trim().replaceAll(RegExp(r'[^\d]'), ''),
        ) ??
        0;
  }

  ContentPresentationOverride _buildContentPresentationOverride({
    required String caption,
    required String? gigTitle,
    required int estimatedPrice,
    required String currency,
    required String? gigType,
  }) {
    if (!widget.isTask) {
      return ContentPresentationOverride(caption: caption);
    }
    return ContentPresentationOverride(
      caption: caption,
      gigTitle: gigTitle,
      estimatedPrice: estimatedPrice,
      currency: currency,
      gigType: gigType,
      locationName: _selectedLocation?.displayLabel,
    );
  }

  String _editedContentOwnerId() {
    final viewerId = ref.read(authStateProvider).value?.user?.id.trim() ?? '';
    return viewerId;
  }

  Future<void> _awaitEditedContentConvergence({
    required ProviderContainer container,
    required String contentId,
    required String creatorId,
    required ContentPresentationOverride presentationOverride,
  }) async {
    if (contentId.isEmpty) {
      return;
    }
    final feedRepository = container.read(feedRepositoryProvider);
    final convergence = await waitForServerConvergence<FeedContent>(
      timeout: const Duration(seconds: 6),
      pollInterval: const Duration(milliseconds: 700),
      fetch: () async {
        final result = await feedRepository.getFeedItem(contentId);
        if (!result.isSuccess || result.data == null) {
          return null;
        }
        final video = feedProtoToDomain(result.data!.item);
        return video.matchesPresentation(presentationOverride) ? video : null;
      },
      isConverged: (_) => true,
    );
    if (!convergence.converged) {
      return;
    }

    final refreshes = <Future<void>>[
      container
          .read(feedFeedNotifierProvider(FeedMode.forYou).notifier)
          .refresh(),
      container
          .read(feedFeedNotifierProvider(FeedMode.following).notifier)
          .refresh(),
    ];
    if (creatorId.isNotEmpty) {
      refreshes.addAll([
        container
            .read(userVideosListProvider(creatorId).notifier)
            .loadInitial(),
        container
            .read(userGigPostedVideosListProvider(creatorId).notifier)
            .loadInitial(),
        container
            .read(gigPostedFeedListProvider(creatorId).notifier)
            .loadInitial(),
        container
            .read(gigDoneFeedListProvider(creatorId).notifier)
            .loadInitial(),
        container
            .read(bookmarkFeedListProvider(creatorId).notifier)
            .loadInitial(),
      ]);
    }
    await Future.wait(refreshes);
    container
        .read(contentPresentationOverridesProvider.notifier)
        .clearOverride(contentId);
  }

  /// Normalize an AI-suggested category token to one of the supported
  /// [kEventRequestCategories] ids, or null if it does not match.
  static String? _normalizeCategoryId(String? category) {
    final trimmed = (category ?? '').trim().toLowerCase();
    if (trimmed.isEmpty) return null;
    for (final cat in kEventRequestCategories) {
      if (cat.id == trimmed) return cat.id;
    }
    return null;
  }

  String _eventCategoryLabel(AppLocalizations l10n, String id) {
    switch (id) {
      case 'makeup':
        return l10n.eventCategoryMakeup;
      case 'decor':
        return l10n.eventCategoryDecor;
      default:
        return id;
    }
  }

  late final MentionTextEditingController _descriptionController;
  late final ScrollController _descriptionScrollController;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _budgetMinController = TextEditingController();
  final TextEditingController _budgetMaxController = TextEditingController();
  final TextEditingController _eventTypeController = TextEditingController();
  final TextEditingController _currencyController = TextEditingController(
    text: 'INR',
  );
  final TextEditingController _tagsController = TextEditingController();
  final TextEditingController _estimatedDurationController =
      TextEditingController();
  final FocusNode _descriptionFocusNode = FocusNode();
  final FocusNode _tagsFocusNode = FocusNode();

  // Mentions logic
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  final LayerLink _hashtagLayerLink = LayerLink();
  List<PublicUser> _mentionSuggestions = [];
  List<HashtagSearchResult> _hashtagSuggestions = [];
  Timer? _debounce;
  final List<String> _selectedMentions = []; // Store User IDs

  PostLocation? _selectedLocation;

  // Event-request fields (celebrations pivot).
  String? _selectedCategoryId;
  DateTime? _selectedEventDate;
  bool _aiFillStarted = false;
  bool _aiFailureNoticeShown = false;
  bool _isExitingScreen = false;
  bool _routeExitScheduled = false;
  final Set<String> _editedFields = <String>{};
  String? _mentionValidationMessage;
  int _suggestionRequestGeneration = 0;

  bool get _isEditingExistingPost => widget.content != null;

  String _screenTitle(AppLocalizations l10n) {
    if (_isEditingExistingPost) {
      return widget.isTask ? l10n.editGigPost : l10n.editPostLabel;
    }
    return widget.isTask ? l10n.newGigPost : l10n.newPost;
  }

  Future<void> _backCleanupIfExporting() async {
    if (_routeExitScheduled) return;
    // In description-first step: always confirm before going back to editor
    // (whether export is still running or already ready). Then stop export
    // and cleanup all exported/partial files and thumbnails.
    if (widget.isDescriptionFirstMode) {
      final goBack = await _showBackToEditorConfirmation();
      if (!goBack || !mounted) return;
      // Cleanup deletes all exported/partial files and thumbnails, then resets
      // export (stops any running export immediately).
      ref.read(aiPostAnalysisProvider.notifier).cancel();
      unawaited(ref.read(videoExportProvider.notifier).cleanupAiPreviewFile());
      ref.read(videoExportProvider.notifier).reset();
      await ref
          .read(createPostDraftProvider.notifier)
          .cleanupMediaOutputsButKeepDetails();
      if (!mounted) return;
      _scheduleRouteExit((router) {
        router.pushReplacement(
          AppRoutes.editPost,
          extra: PostEditorRouteArgs(
            asset: widget.asset!,
            flowKind: widget.flowKind,
          ),
        );
      });
      return;
    }
    _scheduleRouteExit((router) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.feed);
      }
    });
  }

  void _scheduleRouteExit(void Function(GoRouter router) action) {
    if (_routeExitScheduled || !mounted) return;
    _routeExitScheduled = true;
    final router = ref.read(appRouterProvider);
    _prepareForRouteExit();
    WidgetsBinding.instance.addPostFrameCallback((_) => action(router));
  }

  Future<bool> _showBackToEditorConfirmation() async {
    final export = ref.read(videoExportProvider);
    final copy = backToEditorConfirmationCopyFor(
      export,
      l10n: AppLocalizations.of(context)!,
    );
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(copy.title),
        content: Text(copy.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(copy.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(copy.confirmLabel),
          ),
        ],
      ),
    );
    return result == true;
  }

  @override
  void initState() {
    super.initState();
    _descriptionController = MentionTextEditingController();
    _descriptionScrollController = ScrollController();

    // Listen for mentions/hashtags
    _descriptionController.addListener(_onTextChanged);
    _tagsController.addListener(_onTagsChanged);
    _tagsFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
    _titleController.addListener(() => _markEdited('title'));
    _budgetMinController.addListener(() => _markEdited('budgetMin'));
    _budgetMaxController.addListener(() => _markEdited('budgetMax'));
    _eventTypeController.addListener(() => _markEdited('eventType'));
    _currencyController.addListener(() => _markEdited('currency'));
    _estimatedDurationController.addListener(() => _markEdited('duration'));

    // Hydrate from draft session or existing video (if editing).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (widget.content != null) {
        final v = widget.content!;
        if (_descriptionController.text.isEmpty) {
          _descriptionController.text = v.hasBody()
              ? localizedDisplayText(v.body)
              : '';
        }
        if (v.hasLocation() && _locationController.text.isEmpty) {
          _selectedLocation = PostLocation(
            placeName: v.location.placeName,
            latitude: v.location.latitude,
            longitude: v.location.longitude,
            placeId: v.location.placeId,
          );
          _locationController.text = _selectedLocation!.displayLabel;
        }
        if (_tagsController.text.isEmpty && v.hashtags.isNotEmpty) {
          _tagsController.text = v.hashtags.join(', ');
        }
        if (_selectedMentions.isEmpty && v.mentions.isNotEmpty) {
          _selectedMentions.addAll(v.mentions);
        }
        if (widget.isTask && v.hasGig()) {
          if (_titleController.text.isEmpty) {
            _titleController.text = v.gig.hasTitle()
                ? localizedDisplayText(v.gig.title)
                : '';
          }
          // Seed the budget range from the legacy single price for back-compat;
          // the full-gig hydration below refines it with budget_min/budget_max.
          if (_budgetMinController.text.isEmpty && v.gig.estimatedPrice > 0) {
            _budgetMinController.text = minorUnitsToWholeUnitsString(
              v.gig.estimatedPrice.toInt(),
              currency: v.gig.currency,
            );
          }
          if (v.gig.currency.isNotEmpty &&
              !_editedFields.contains('currency')) {
            _currencyController.text = v.gig.currency;
          }
          unawaited(_hydrateGigDraftFromFullGig(v.gig.gigId));
        }
      }

      final draft = ref.read(createPostDraftProvider);
      if (_descriptionController.text.isEmpty &&
          draft.descriptionText.isNotEmpty) {
        _descriptionController.text = draft.descriptionText;
      }
      if (draft.location != null) {
        _selectedLocation = draft.location;
        _locationController.text = draft.location!.displayLabel;
      } else if (_locationController.text.isEmpty &&
          draft.locationText.isNotEmpty) {
        _locationController.text = draft.locationText;
      }
      if (widget.content == null) {
        final captureState = ref.read(postLocationCaptureProvider);
        if (draft.location?.source == PostLocationSource.manualPick &&
            !captureState.hasManualOverride) {
          ref
              .read(postLocationCaptureProvider.notifier)
              .setManualLocation(draft.location!);
        } else if (captureState.location != null) {
          _applyLocationFromCaptureState(captureState.location!);
        } else {
          unawaited(
            ref.read(postLocationCaptureProvider.notifier).ensureSession(),
          );
        }
      }
      _startFinalExportIfNeeded(draft);
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _descriptionScrollController.dispose();
    _titleController.dispose();
    _locationController.dispose();
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    _eventTypeController.dispose();
    _currencyController.dispose();
    _tagsController.dispose();
    _estimatedDurationController.dispose();
    _descriptionFocusNode.dispose();
    _tagsFocusNode.dispose();
    _cancelSuggestionWork(clearSuggestions: false);
    super.dispose();
  }

  @override
  void deactivate() {
    // Ensure suggestion overlays are torn down before the route is covered or
    // removed so late async callbacks cannot touch a deactivating subtree.
    _cancelSuggestionWork(clearSuggestions: false);
    super.deactivate();
  }

  void _onTextChanged() {
    if (_isExitingScreen) return;
    _markEdited('description');
    if (_mentionValidationMessage != null && mounted) {
      setState(() => _mentionValidationMessage = null);
    }
    ref
        .read(createPostDraftProvider.notifier)
        .updateDetails(descriptionText: _descriptionController.text);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _handleMentions();
    });
  }

  void _onTagsChanged() {
    if (_isExitingScreen) return;
    _markEdited('tags');
    if (mounted) setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _handleHashtagSuggestions();
    });
  }

  void _markEdited(String field) {
    _editedFields.add(field);
  }

  /// Kicks off the 1080p final export if the composition is available in draft
  /// and no export is already running or complete.
  ///
  /// For **normal posts** this is the only export (triggered here on entry).
  /// For **gig posts** the 1080p export was already started on the progress
  /// screen; this method detects that and does nothing.
  void _startFinalExportIfNeeded(CreatePostDraftState draft) {
    final export = ref.read(videoExportProvider);
    // Already exporting or already have a result — nothing to do.
    if (export.isExporting || export.processedFile != null) return;

    final composition = draft.composition;
    if (composition == null || !composition.hasSegments) return;

    unawaited(
      ref
          .read(videoExportProvider.notifier)
          .startNativeExport(
            composition: composition,
            config: const NativeExportConfig.ultra(),
            overlayPngPath: draft.overlayPngPath,
          ),
    );
  }

  Future<void> _animateAiAutofill(AiPostAnalysisData data) async {
    if (!mounted || _isExitingScreen || _aiFillStarted || !data.hasContent) {
      return;
    }
    _aiFillStarted = true;

    Future<void> applyField(
      String key,
      String value,
      TextEditingController controller,
    ) async {
      if (!mounted || _isExitingScreen || value.trim().isEmpty) return;
      if (_editedFields.contains(key)) return;
      setState(() {
        controller.text = value.trim();
      });
      await Future.delayed(const Duration(milliseconds: 180));
    }

    await applyField('title', data.title, _titleController);
    await applyField('description', data.description, _descriptionController);
    // The AI suggests a single estimate; seed both ends of the budget range
    // from it so the user can widen/narrow it.
    await applyField('budgetMin', data.estimatedAmount, _budgetMinController);
    await applyField('budgetMax', data.estimatedAmount, _budgetMaxController);
    await applyField('currency', data.currency, _currencyController);
    await applyField(
      'duration',
      data.estimatedDuration,
      _estimatedDurationController,
    );

    if (!_editedFields.contains('category')) {
      final normalized = _normalizeCategoryId(data.category);
      if (normalized != null) {
        setState(() {
          _selectedCategoryId = normalized;
        });
        await Future.delayed(const Duration(milliseconds: 180));
      }
    }

    if (!_editedFields.contains('tags') && data.hashtags.isNotEmpty) {
      _tagsController.text = data.hashtags.map((t) => '#${t.trim()}').join(' ');
    }
  }

  CurrencyCatalogEntry? get _selectedCurrencyEntry =>
      currencyCatalogEntryForCode(_currencyController.text);

  Future<void> _pickCurrency() async {
    final selected = await showCurrencyPickerBottomSheet(
      context,
      selectedCode: _currencyController.text,
    );
    if (!mounted || selected == null || selected.isEmpty) {
      return;
    }
    setState(() {
      _currencyController.text = selected;
    });
    _markEdited('currency');
  }

  Future<void> _pickEventDate() async {
    final now = DateTime.now();
    final initial = _selectedEventDate ?? now.add(const Duration(days: 7));
    final firstDate = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365 * 2)),
    );
    if (!mounted || picked == null) {
      return;
    }
    setState(() {
      _selectedEventDate = picked;
    });
    _markEdited('eventDate');
  }

  String _formatEventDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _hydrateGigDraftFromFullGig(String gigId) async {
    if (!widget.isTask || gigId.trim().isEmpty) {
      return;
    }
    final result = await ref.read(gigRepositoryProvider).getGig(gigId);
    if (!mounted ||
        _isExitingScreen ||
        !result.isSuccess ||
        result.data == null) {
      return;
    }
    final gig = result.data!.gig;
    setState(() {
      if (!_editedFields.contains('title') &&
          _titleController.text.trim().isEmpty) {
        _titleController.text = gig.hasTitle()
            ? localizedDisplayText(gig.title)
            : '';
      }
      // Budget range: prefer the explicit budget_min/budget_max, falling back
      // to the legacy single estimated_price for back-compat.
      final budgetMinMinor = gig.budgetMin.toInt() > 0
          ? gig.budgetMin.toInt()
          : gig.estimatedPrice.toInt();
      if (!_editedFields.contains('budgetMin') &&
          _budgetMinController.text.trim().isEmpty &&
          budgetMinMinor > 0) {
        _budgetMinController.text = minorUnitsToWholeUnitsString(
          budgetMinMinor,
          currency: gig.currency,
        );
      }
      final budgetMaxMinor = gig.budgetMax.toInt() > 0
          ? gig.budgetMax.toInt()
          : budgetMinMinor;
      if (!_editedFields.contains('budgetMax') &&
          _budgetMaxController.text.trim().isEmpty &&
          budgetMaxMinor > 0) {
        _budgetMaxController.text = minorUnitsToWholeUnitsString(
          budgetMaxMinor,
          currency: gig.currency,
        );
      }
      if (!_editedFields.contains('currency') &&
          gig.currency.trim().isNotEmpty) {
        _currencyController.text = gig.currency.trim();
      }
      if (_selectedCategoryId == null) {
        final categoryId = _normalizeCategoryId(gig.categoryId);
        if (categoryId != null) {
          _selectedCategoryId = categoryId;
        }
      }
      if (!_editedFields.contains('eventType') &&
          _eventTypeController.text.trim().isEmpty &&
          gig.eventType.trim().isNotEmpty) {
        _eventTypeController.text = gig.eventType.trim();
      }
      if (_selectedEventDate == null && gig.eventStart.toInt() > 0) {
        _selectedEventDate = DateTime.fromMillisecondsSinceEpoch(
          gig.eventStart.toInt(),
        );
      }
      if (!_editedFields.contains('duration') &&
          _estimatedDurationController.text.trim().isEmpty &&
          gig.estimatedDuration.trim().isNotEmpty) {
        _estimatedDurationController.text = gig.estimatedDuration.trim();
      }
    });
  }

  void _handleMentions() {
    if (_isExitingScreen) {
      _cancelSuggestionWork(clearSuggestions: true);
      return;
    }
    if (!_descriptionFocusNode.hasFocus) {
      _cancelSuggestionWork(clearSuggestions: true);
      return;
    }

    final text = _descriptionController.text;
    final selection = _descriptionController.selection;
    if (selection.baseOffset < 0) return;

    // Find the word being typed
    final int cursor = selection.baseOffset;
    int start = cursor;
    while (start > 0 && text[start - 1] != ' ' && text[start - 1] != '\n') {
      start--;
    }

    if (start >= cursor) {
      _cancelSuggestionWork(clearSuggestions: true);
      return;
    }

    final String word = text.substring(start, cursor);

    if (word.startsWith('@') && word.length > 1) {
      final query = word.substring(1);
      final requestGeneration = ++_suggestionRequestGeneration;
      unawaited(_searchUsers(query, requestGeneration));
    } else {
      _cancelSuggestionWork(clearSuggestions: true);
    }
  }

  void _handleHashtagSuggestions() {
    if (_isExitingScreen) {
      _cancelSuggestionWork(clearSuggestions: true);
      return;
    }
    if (!_tagsFocusNode.hasFocus) {
      _cancelSuggestionWork(clearSuggestions: true);
      return;
    }

    final text = _tagsController.text;
    final selection = _tagsController.selection;
    if (selection.baseOffset < 0) return;

    final int cursor = selection.baseOffset;
    int start = cursor;
    // For tags field, we search based on the last word or if it starts with #
    while (start > 0 &&
        text[start - 1] != ' ' &&
        text[start - 1] != '\n' &&
        text[start - 1] != ',') {
      start--;
    }

    if (start >= cursor) {
      _cancelSuggestionWork(clearSuggestions: true);
      return;
    }

    String word = text.substring(start, cursor).trim();
    if (word.startsWith('#')) {
      word = word.substring(1);
    }

    if (word.isNotEmpty) {
      final requestGeneration = ++_suggestionRequestGeneration;
      unawaited(_searchHashtags(word, requestGeneration));
    } else {
      _cancelSuggestionWork(clearSuggestions: true);
    }
  }

  Future<void> _searchHashtags(String query, int requestGeneration) async {
    final result = await ref
        .read(searchRepositoryProvider)
        .search(
          query: query,
          pageSize: 10,
          types: const [SearchType.SEARCH_TYPE_HASHTAGS],
          skipAnalytics: true,
        );
    if (!mounted ||
        _isExitingScreen ||
        requestGeneration != _suggestionRequestGeneration) {
      return;
    }
    if (result.isSuccess) {
      final hashtagResults = (result.data ?? [])
          .whereType<DiscoverResultHashtag>()
          .map((e) => e.hashtag)
          .toList();

      setState(() {
        _hashtagSuggestions = hashtagResults;
        _mentionSuggestions = []; // Clear other suggestions
      });

      if (_hashtagSuggestions.isNotEmpty) {
        _showOverlay();
      } else {
        _cancelSuggestionWork(clearSuggestions: false);
      }
    }
  }

  Future<void> _searchUsers(String query, int requestGeneration) async {
    final result = await ref.read(profileRepositoryProvider).searchUsers(query);
    if (!mounted ||
        _isExitingScreen ||
        requestGeneration != _suggestionRequestGeneration) {
      return;
    }
    if (result.isSuccess) {
      setState(() {
        _mentionSuggestions = result.data?.users ?? [];
        _hashtagSuggestions = []; // Clear other suggestions
      });
      if (_mentionSuggestions.isNotEmpty) {
        _showOverlay();
      } else {
        _cancelSuggestionWork(clearSuggestions: false);
      }
    }
  }

  void _showOverlay() {
    if (!mounted || _isExitingScreen) return;
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
      return;
    }

    final isHashtag = _hashtagSuggestions.isNotEmpty;
    final link = isHashtag ? _hashtagLayerLink : _layerLink;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width - 48,
        child: CompositedTransformFollower(
          link: link,
          showWhenUnlinked: false,
          offset: const Offset(0, 52),
          child: Material(
            color: Colors.white,
            elevation: 8,
            borderRadius: BorderRadius.circular(24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: RawScrollbar(
                  thumbColor: const Color(0xFFF16D34),
                  thickness: 4,
                  radius: const Radius.circular(10),
                  child: _hashtagSuggestions.isNotEmpty
                      ? ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shrinkWrap: true,
                          itemCount: _hashtagSuggestions.length,
                          itemBuilder: (context, index) {
                            final tag = _hashtagSuggestions[index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 4,
                              ),
                              title: Text(
                                '#${tag.name}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: Colors.black,
                                ),
                              ),
                              trailing: Text(
                                AppLocalizations.of(
                                  context,
                                )!.publicPostsCount(tag.useCount),
                                style: const TextStyle(
                                  color: Color(0xFF666666),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              onTap: () => _insertHashtag(tag),
                            );
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shrinkWrap: true,
                          itemCount: _mentionSuggestions.length,
                          itemBuilder: (context, index) {
                            final user = _mentionSuggestions[index];
                            final name = [
                              user.firstName,
                              user.lastName,
                            ].join(' ');
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary.withValues(
                                  alpha: 0.1,
                                ),
                                child: Text(
                                  user.username.isNotEmpty
                                      ? user.username[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              title: Text(
                                user.username,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(name),
                              onTap: () => _insertMention(user),
                            );
                          },
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final overlayState = Overlay.maybeOf(context);
    if (overlayState == null) {
      _overlayEntry = null;
      return;
    }
    try {
      overlayState.insert(_overlayEntry!);
    } on AssertionError {
      _overlayEntry = null;
    }
  }

  void _removeOverlay() {
    final entry = _overlayEntry;
    if (entry == null) return;
    _overlayEntry = null;

    void detach() {
      if (!entry.mounted) return;
      try {
        entry.remove();
      } on AssertionError {
        // Route teardown can invalidate the overlay owner before this state is
        // disposed. Ignore the debug-only assertion in that case.
      }
    }

    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.postFrameCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => detach());
      return;
    }
    detach();
  }

  void _cancelSuggestionWork({required bool clearSuggestions}) {
    _debounce?.cancel();
    _debounce = null;
    _suggestionRequestGeneration++;
    if (clearSuggestions) {
      _mentionSuggestions = [];
      _hashtagSuggestions = [];
    }
    _removeOverlay();
  }

  void _dismissTransientUi() {
    FocusManager.instance.primaryFocus?.unfocus();
    _cancelSuggestionWork(clearSuggestions: true);
  }

  void _prepareForRouteExit() {
    if (_isExitingScreen) return;
    _isExitingScreen = true;
    _dismissTransientUi();
  }

  void _returnToFeedAfterSubmit() {
    if (!mounted || _routeExitScheduled) return;
    final branchIndex = ShellPathHolder.currentBranchIndex.value;
    _scheduleRouteExit((router) {
      final navigator = router.routerDelegate.navigatorKey.currentState;
      if (navigator != null) {
        navigator.popUntil((route) => route.isFirst);
      } else if (router.canPop()) {
        router.pop();
      }
      if (branchIndex != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          router.go(AppRoutes.feed);
        });
      }
    });
  }

  void _insertMention(PublicUser user) {
    final text = _descriptionController.text;
    final selection = _descriptionController.selection;
    final cursor = selection.baseOffset;

    int start = cursor;
    while (start > 0 && text[start - 1] != ' ' && text[start - 1] != '\n') {
      start--;
    }

    final newText = text.replaceRange(start, cursor, '@${user.username} ');
    _descriptionController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: start + user.username.length + 2,
      ),
    );

    if (!_selectedMentions.contains(user.id)) {
      _selectedMentions.add(user.id);
    }
    _removeOverlay();
  }

  String? _validateSubmissionInputs({
    required String description,
    required List<String> hashtags,
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (description.length > CreatePostConstraints.maxDescriptionLength) {
      return l10n.descriptionMaxLengthError(
        CreatePostConstraints.maxDescriptionLength,
      );
    }
    if (hashtags.length > CreatePostConstraints.maxHashtagCount) {
      return l10n.hashtagMaxCountError(CreatePostConstraints.maxHashtagCount);
    }
    if (hashtags.any(
      (tag) => tag.trim().length > CreatePostConstraints.maxHashtagLength,
    )) {
      return l10n.hashtagMaxLengthError(CreatePostConstraints.maxHashtagLength);
    }
    if (!widget.isTask) {
      return null;
    }

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      return l10n.pleaseAddGigTitle;
    }
    if (title.length > CreatePostConstraints.maxGigTitleLength) {
      return l10n.gigTitleMaxLengthError(
        CreatePostConstraints.maxGigTitleLength,
      );
    }

    if (_selectedCategoryId == null) {
      return l10n.eventCategoryRequired;
    }

    if (_selectedEventDate == null) {
      return l10n.eventDateRequired;
    }

    final budgetMin = _parseEstimatedPriceWholeUnits(
      _budgetMinController.text.trim(),
    );
    if (budgetMin <= 0) {
      return l10n.budgetMinInvalid;
    }
    final budgetMax = _parseEstimatedPriceWholeUnits(
      _budgetMaxController.text.trim(),
    );
    if (budgetMax < budgetMin) {
      return l10n.budgetMaxInvalid;
    }

    final currencyCode = canonicalCurrencyCode(_currencyController.text.trim());
    if (currencyCode.isEmpty) {
      return l10n.gigCurrencyCodeInvalid;
    }

    final estimatedDuration = _estimatedDurationController.text.trim();
    if (estimatedDuration.isNotEmpty &&
        estimatedDuration.length >
            CreatePostConstraints.maxEstimatedDurationLength) {
      return l10n.gigEstimatedDurationMaxLengthError(
        CreatePostConstraints.maxEstimatedDurationLength,
      );
    }

    return null;
  }

  void _insertHashtag(HashtagSearchResult hashtag) {
    final text = _tagsController.text;
    final selection = _tagsController.selection;
    final cursor = selection.baseOffset;

    int start = cursor;
    while (start > 0 &&
        text[start - 1] != ' ' &&
        text[start - 1] != '\n' &&
        text[start - 1] != ',') {
      start--;
    }

    final newText = text.replaceRange(start, cursor, '#${hashtag.name}');
    _tagsController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: start + hashtag.name.length + 1,
      ),
    );
    _removeOverlay();
  }

  List<String> _extractMentionHandles(String text) {
    final matches = RegExp(
      r'(?<![A-Za-z0-9_])@([A-Za-z0-9._]+)',
    ).allMatches(text);
    final handles = matches
        .map((match) => (match.group(1) ?? '').trim())
        .where((handle) => handle.isNotEmpty)
        .toSet()
        .toList(growable: false);
    handles.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return handles;
  }

  Future<List<String>?> _resolveMentionIdsForSubmission() async {
    final mentionIds = <String>{..._selectedMentions};
    final unresolved = <String>[];
    final handles = _extractMentionHandles(_descriptionController.text);
    final profileRepository = ref.read(profileRepositoryProvider);
    final results = await Future.wait(
      handles.map((handle) async {
        final result = await profileRepository.getUserByUsername(handle);
        return (handle: handle, result: result);
      }),
    );
    for (final entry in results) {
      final handle = entry.handle;
      final result = entry.result;
      if (!result.isSuccess || result.data == null) {
        unresolved.add('@$handle');
        continue;
      }
      final resolvedUser = result.data!.user;
      final resolvedUsername = resolvedUser.username.trim().toLowerCase();
      if (resolvedUsername != handle.toLowerCase()) {
        unresolved.add('@$handle');
        continue;
      }
      if (resolvedUser.id.trim().isEmpty) {
        unresolved.add('@$handle');
        continue;
      }
      mentionIds.add(resolvedUser.id.trim());
    }

    if (unresolved.isNotEmpty) {
      unresolved.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      if (mounted) {
        setState(() {
          _mentionValidationMessage = AppLocalizations.of(
            context,
          )!.couldNotResolveMentions(unresolved.join(', '));
        });
      }
      return null;
    }

    if (mounted && _mentionValidationMessage != null) {
      setState(() => _mentionValidationMessage = null);
    }
    if (mentionIds.length > CreatePostConstraints.maxMentionCount) {
      if (mounted) {
        setState(() {
          _mentionValidationMessage = AppLocalizations.of(
            context,
          )!.mentionMaxCountError(CreatePostConstraints.maxMentionCount);
        });
      }
      return null;
    }
    final resolvedIds = mentionIds.toList(growable: false)..sort();
    return resolvedIds;
  }

  Future<void> _pickLocation() async {
    if (ref.read(videoPostProvider).isUploading) return;
    _dismissTransientUi();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final captureState = ref.read(postLocationCaptureProvider);
    final picked = await context.push<SharedLocationPickerResult>(
      AppRoutes.postLocationPicker,
      extra: SharedLocationPickerArgs.post(
        initialSelection: _toPickerSeed(_selectedLocation),
        initialCameraLocation: _toPickerSeed(captureState.location),
      ),
    );
    if (picked == null) return;
    ref
        .read(postLocationCaptureProvider.notifier)
        .setManualLocation(_toPostLocation(picked));
  }

  void _applyLocationFromCaptureState(PostLocation location) {
    final displayName = location.displayLabel.trim();
    if (!mounted) return;
    setState(() {
      _selectedLocation = location;
      _locationController.text = displayName;
    });
  }

  String _displayLocationText(PostLocationCaptureState captureState) {
    final l10n = AppLocalizations.of(context)!;
    if (widget.content != null && _selectedLocation != null) {
      return _selectedLocation!.displayLabel;
    }
    if (_locationController.text.trim().isNotEmpty) {
      return _locationController.text.trim();
    }
    final autoLabel = captureState.location?.displayLabel.trim() ?? '';
    if (autoLabel.isNotEmpty) {
      return autoLabel;
    }
    if (captureState.started || captureState.isCapturing) {
      return l10n.locatingYourArea;
    }
    return l10n.addLocation;
  }

  String? _locationHelperText(PostLocationCaptureState captureState) {
    if (widget.content != null) return null;
    if (captureState.error != null && !captureState.hasLocation) {
      return captureState.error;
    }
    if (captureState.isCapturing && !captureState.hasLocation) {
      return AppLocalizations.of(context)!.locatingYourArea;
    }
    if (captureState.location != null && captureState.needsConfirmation) {
      final l10n = AppLocalizations.of(context)!;
      if (captureState.location!.quality == PostLocationQuality.stale) {
        return l10n.detectedAreaOldHelper;
      }
      return l10n.locationBroadHelper;
    }
    if (captureState.location != null && captureState.isReadyForAutomaticUse) {
      return AppLocalizations.of(
        context,
      )!.usingLocation(captureState.location!.displayLabel);
    }
    return null;
  }

  bool _isApproximatePermission(PostLocationCaptureState captureState) {
    return captureState.permissionAccuracyStatus ==
        LocationAccuracyStatus.reduced;
  }

  Future<bool> _ensureLocationReadyForSubmission({
    required String contextLabel,
  }) async {
    if (widget.content != null) {
      return _selectedLocation != null;
    }

    final notifier = ref.read(postLocationCaptureProvider.notifier);
    await notifier.refreshIfNeeded();
    if (!mounted) return false;

    final captureState = ref.read(postLocationCaptureProvider);
    final location = captureState.location;
    if (captureState.isReadyForAutomaticUse) {
      _applyLocationFromCaptureState(location!);
      return true;
    }

    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            )!.locationDetectAreaForContext(contextLabel),
          ),
        ),
      );
      await _pickLocation();
      final refreshedState = ref.read(postLocationCaptureProvider);
      return refreshedState.location != null;
    }

    final decision = await PostLocationConfirmationSheet.show(
      context,
      locationLabel: location.displayLabel.isNotEmpty
          ? location.displayLabel
          : AppLocalizations.of(context)!.detectedAreaLabel,
      accuracyMeters: location.accuracyMeters,
      isApproximatePermission: _isApproximatePermission(captureState),
      title: location.quality == PostLocationQuality.stale
          ? AppLocalizations.of(context)!.detectedAreaOldTitle
          : AppLocalizations.of(context)!.locationMayBeBroadTitle,
      message: location.quality == PostLocationQuality.stale
          ? AppLocalizations.of(context)!.detectedAreaOldMessage(
              location.displayLabel.isNotEmpty
                  ? location.displayLabel
                  : AppLocalizations.of(context)!.detectedAreaLabel,
            )
          : null,
    );
    if (!mounted) return false;
    if (decision == PostLocationConfirmationDecision.useDetectedArea) {
      notifier.confirmCurrentLocation();
      _applyLocationFromCaptureState(location);
      return true;
    }
    if (decision == PostLocationConfirmationDecision.adjustOnMap) {
      await _pickLocation();
      final refreshedState = ref.read(postLocationCaptureProvider);
      return refreshedState.location != null;
    }
    return false;
  }

  SharedLocationPickerSeed? _toPickerSeed(PostLocation? location) {
    if (location == null) return null;
    return SharedLocationPickerSeed(
      latitude: location.latitude,
      longitude: location.longitude,
      placeId: location.placeId,
      localityLabel: location.localityLabel,
      fullAddress: location.fullAddress,
      displayLabel: location.displayLabel,
    );
  }

  PostLocation _toPostLocation(SharedLocationPickerResult result) {
    return PostLocation(
      placeName: result.displayLabel,
      latitude: result.latitude,
      longitude: result.longitude,
      placeId: result.placeId,
      fullAddress: result.fullAddress,
      localityLabel: result.localityLabel,
      capturedAt: DateTime.now(),
      source: PostLocationSource.manualPick,
      quality: PostLocationQuality.goodEnough,
    );
  }

  /// When export completes, replace the preview thumbnail with a frame from the
  /// exported (edited) video so the description page shows the user's edits.
  Future<void> _replacePreviewWithEditedThumbnail(File processedFile) async {
    if (_isExitingScreen || !processedFile.existsSync()) return;
    try {
      final dir = await getTemporaryDirectory();
      final thumbPath = await VideoThumbnailService.thumbnailFile(
        videoPath: processedFile.path,
        thumbnailDirectory: dir.path,
        maxWidth: 180,
        quality: 80,
      );
      if (thumbPath == null || !mounted || _isExitingScreen) return;
      final file = File(thumbPath);
      if (!file.existsSync()) return;
      ref.read(createPostDraftProvider.notifier).setPreviewThumbnailFile(file);
      if (mounted && !_isExitingScreen) setState(() {});
    } catch (_) {
      // Ignore; keep showing the pre-export thumbnail
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final postState = ref.watch(videoPostProvider);
    final draft = ref.watch(createPostDraftProvider);
    final isUploading = postState.isUploading;
    final isExporting = ref.watch(videoExportProvider).isExporting;
    final isDescriptionFirst = widget.isDescriptionFirstMode;
    final aiState = ref.watch(aiPostAnalysisProvider);
    final captureState = widget.content == null
        ? ref.watch(postLocationCaptureProvider)
        : const PostLocationCaptureState();

    // When export completes in description-first step, show a frame from the
    // exported video so the thumbnail reflects the user's edits (trim, crop, filters).
    if (isDescriptionFirst) {
      ref.listen<VideoExportState>(videoExportProvider, (prev, next) {
        if (_isExitingScreen) return;
        final wasExporting = prev?.isExporting ?? false;
        if (wasExporting && !next.isExporting && next.processedFile != null) {
          unawaited(_replacePreviewWithEditedThumbnail(next.processedFile!));
        }
      });
    }

    if (isDescriptionFirst) {
      ref.listen<AiPostAnalysisState>(aiPostAnalysisProvider, (prev, next) {
        if (!mounted || _isExitingScreen) return;
        if (next.phase == AiAnalysisPhase.succeeded && next.data != null) {
          unawaited(_animateAiAutofill(next.data!));
        }
        if ((next.phase == AiAnalysisPhase.failed ||
                next.phase == AiAnalysisPhase.cancelled) &&
            next.warning != null &&
            !_aiFailureNoticeShown) {
          _aiFailureNoticeShown = true;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(next.warning!)));
        }
      });
      // ref.listen only fires on changes; when navigating with already-succeeded
      // state, trigger autofill on first build.
      if (aiState.phase == AiAnalysisPhase.succeeded &&
          aiState.data != null &&
          !_aiFillStarted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_aiFillStarted) {
            unawaited(_animateAiAutofill(aiState.data!));
          }
        });
      }
    }

    ref.listen<PostLocationCaptureState>(postLocationCaptureProvider, (
      previous,
      next,
    ) {
      if (!mounted || _isExitingScreen || widget.content != null) return;
      final location = next.location;
      if (location == null) return;
      final prevLocation = previous?.location;
      final hasChanged =
          prevLocation?.capturedAt != location.capturedAt ||
          prevLocation?.source != location.source ||
          prevLocation?.displayLabel != location.displayLabel;
      if (!hasChanged && _selectedLocation != null) return;
      _applyLocationFromCaptureState(location);
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _backCleanupIfExporting();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Iconsax.arrow_left_2_copy, color: Colors.black),
            onPressed: _backCleanupIfExporting,
          ),
          title: Text(
            _screenTitle(l10n),
            style: context.appTypography.topBarTitle.copyWith(
              color: Colors.black,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    if (isDescriptionFirst)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: aiState.phase == AiAnalysisPhase.succeeded
                                ? Colors.green.withValues(alpha: 0.12)
                                : (aiState.warning != null
                                      ? Colors.orange.withValues(alpha: 0.12)
                                      : Colors.blue.withValues(alpha: 0.10)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            aiState.phase == AiAnalysisPhase.succeeded
                                ? l10n.aiSuggestionsApplied
                                : (aiState.warning ??
                                      (widget.isTask
                                          ? l10n.aiPreparingGigPostSuggestions
                                          : l10n.aiPreparingPostSuggestions)),
                            style: TextStyle(
                              fontSize: 12,
                              color: aiState.phase == AiAnalysisPhase.succeeded
                                  ? Colors.green.shade800
                                  : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    if (widget.content == null && widget.isTask)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FirstUseNudge(
                          surfaceId: 'client_post_details_review',
                          icon: Iconsax.document_text_copy,
                          title: l10n.firstUsePostDetailsNudgeTitle,
                          body: l10n.firstUsePostDetailsNudgeBody,
                          onlyForIntent: FirstUseIntent.getHelp,
                          showWhenSkipped: false,
                        ),
                      ),
                    // Video Preview: thumbnail, export loader on thumbnail, play icon when ready, tap to full-screen
                    Consumer(
                      builder: (context, ref, _) {
                        final export = ref.watch(videoExportProvider);
                        final canPlay =
                            isDescriptionFirst &&
                            !export.isExporting &&
                            export.processedFile != null;
                        final showLoader =
                            isDescriptionFirst && export.isExporting;
                        return GestureDetector(
                          onTap: canPlay
                              ? () => context.push(
                                  AppRoutes.videoPreview,
                                  extra: export.processedFile!.path,
                                )
                              : null,
                          child: Center(
                            key: const ValueKey('description_video_preview'),
                            child: Container(
                              width: 154,
                              height: 236,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF763B),
                                    Color(0xFFFFC286),
                                    Color(0xFFFFD699),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      // Thumbnail: selected cover first, then preview (description-first)
                                      if (widget.metadata?.thumbnailFile !=
                                          null)
                                        Image.file(
                                          widget.metadata!.thumbnailFile!,
                                          fit: BoxFit.cover,
                                        )
                                      else if (isDescriptionFirst &&
                                          draft.selectedThumbnailFile != null &&
                                          draft.selectedThumbnailFile!
                                              .existsSync())
                                        Image.file(
                                          draft.selectedThumbnailFile!,
                                          fit: BoxFit.cover,
                                        )
                                      else if (isDescriptionFirst &&
                                          draft.previewThumbnailFile != null &&
                                          draft.previewThumbnailFile!
                                              .existsSync())
                                        Image.file(
                                          draft.previewThumbnailFile!,
                                          fit: BoxFit.cover,
                                        )
                                      else if (widget.content != null &&
                                          widget.content!.hasHeroMedia() &&
                                          widget
                                              .content!
                                              .heroMedia
                                              .thumbnailUrl
                                              .isNotEmpty)
                                        VihiImage(
                                          url: widget
                                              .content!
                                              .heroMedia
                                              .thumbnailUrl,
                                          fit: BoxFit.cover,
                                        )
                                      else if (widget.asset != null)
                                        AssetEntityImage(
                                          widget.asset!,
                                          fit: BoxFit.cover,
                                        )
                                      else
                                        Container(color: Colors.black),

                                      // Progress loader on thumbnail while exporting
                                      if (showLoader)
                                        Positioned.fill(
                                          child: Container(
                                            color: Colors.black54,
                                            child: Center(
                                              child: SizedBox(
                                                width: 56,
                                                height: 56,
                                                child: CircularProgressIndicator(
                                                  value: export.progress.clamp(
                                                    0.0,
                                                    1.0,
                                                  ),
                                                  strokeWidth: 4,
                                                  backgroundColor:
                                                      Colors.white24,
                                                  valueColor:
                                                      const AlwaysStoppedAnimation<
                                                        Color
                                                      >(Colors.white),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                      // Play icon when export ready (tap opens full-screen)
                                      if (canPlay)
                                        const Positioned.fill(
                                          child: Center(
                                            child: Icon(
                                              Iconsax.play_circle_copy,
                                              color: Colors.white70,
                                              size: 48,
                                            ),
                                          ),
                                        ),

                                      // "AI analysed" Badge (top-left)
                                      if (widget.isTask)
                                        Positioned(
                                          top: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.auto_awesome,
                                                  size: 14,
                                                  color: Color(0xFFF16D34),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  l10n.aiAnalysed,
                                                  style: const TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    // Change cover: enabled when we have pre-export thumbnails or export ready
                    if (isDescriptionFirst)
                      Consumer(
                        builder: (context, ref, _) {
                          final export = ref.watch(videoExportProvider);
                          final draft = ref.watch(createPostDraftProvider);
                          final hasCompositionThumbs =
                              draft.compositionThumbnails != null &&
                              draft.compositionThumbnails!.isNotEmpty;
                          final canChangeCover =
                              hasCompositionThumbs ||
                              (!export.isExporting &&
                                  export.processedFile != null &&
                                  export.error == null);
                          return Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 8),
                            child: TextButton.icon(
                              onPressed: canChangeCover
                                  ? _goToChangeCover
                                  : null,
                              icon: const Icon(Iconsax.gallery_edit, size: 20),
                              label: Text(l10n.changeCover),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary,
                              ),
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 24),

                    if (widget.isTask) ...[
                      if (aiState.phase == AiAnalysisPhase.succeeded) ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF763B),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.generatedWithAi,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      VihiLabeledField(
                        label: l10n.gigTitleLabel,
                        leftInset: 0,
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          letterSpacing: 0.5,
                        ),
                        field: VihiTextField(
                          controller: _titleController,
                          enabled: !isUploading,
                          decoration: InputDecoration(
                            hintText: l10n.gigTitleHint,
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFEEEEEE)),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFF16D34)),
                            ),
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Description
                    CompositedTransformTarget(
                      link: _layerLink,
                      child: VihiLabeledField(
                        label: l10n.descriptionLabel,
                        leftInset: 0,
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          letterSpacing: 0.5,
                        ),
                        field: SizedBox(
                          height: 120, // Give it a fixed height or constraint
                          child: RawScrollbar(
                            controller: _descriptionScrollController,
                            thumbColor: AppColors.textSecondary.withValues(
                              alpha: 0.3,
                            ),
                            thickness: 4,
                            radius: const Radius.circular(2),
                            thumbVisibility: false, // Show only when scrolling
                            child: VihiTextField(
                              controller: _descriptionController,
                              focusNode: _descriptionFocusNode,
                              scrollController: _descriptionScrollController,
                              maxLines: null, // Allow it to expand vertically
                              enabled: !isUploading,
                              decoration: InputDecoration(
                                hintText: l10n.gigDescriptionHint,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                alignLabelWithHint: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_mentionValidationMessage != null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _mentionValidationMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],

                    if (_tagsController.text.isNotEmpty ||
                        _tagsFocusNode.hasFocus) ...[
                      CompositedTransformTarget(
                        link: _hashtagLayerLink,
                        child: VihiTextField(
                          controller: _tagsController,
                          focusNode: _tagsFocusNode,
                          enabled: !isUploading,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(vertical: 4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ] else ...[
                      const SizedBox(height: 4),
                    ],

                    const SizedBox(height: 8),
                    const Divider(height: 1, color: Color(0xFFF5F5F5)),
                    const SizedBox(height: 24),

                    // Hashtags / Rewrite AI Suggestion Buttons
                    Row(
                      children: [
                        _buildAiActionBadge(
                          label: l10n.addHashtagsLabel,
                          icon: Icons.tag,
                          onTap: () {
                            if (isUploading) return;
                            final text = _tagsController.text;
                            final newText =
                                text.isEmpty ||
                                    text.endsWith(' ') ||
                                    text.endsWith('\n') ||
                                    text.endsWith(',')
                                ? '$text#'
                                : '$text #';
                            _tagsController.text = newText;
                            _tagsController
                                .selection = TextSelection.fromPosition(
                              TextPosition(offset: _tagsController.text.length),
                            );
                            _tagsFocusNode.requestFocus();
                          },
                          backgroundColor: Colors.grey.shade100,
                          textColor: Colors.black54,
                          iconColor: Colors.black54,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Budget range (Only for event requests)
                    if (widget.isTask) ...[
                      Row(
                        children: [
                          const Icon(
                            Iconsax.empty_wallet_copy,
                            color: Colors.black87,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.budgetRangeLabel,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _pickCurrency,
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: _CurrencySelectorValue(
                                entry: _selectedCurrencyEntry,
                                fallbackLabel: currencyPickerLabel(
                                  _currencyController.text,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _BudgetAmountField(
                              controller: _budgetMinController,
                              hintText: l10n.budgetMinHint,
                              enabled: !isUploading,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '—',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _BudgetAmountField(
                              controller: _budgetMaxController,
                              hintText: l10n.budgetMaxHint,
                              enabled: !isUploading,
                            ),
                          ),
                        ],
                      ),
                      if (aiState.data?.estimatedAmount != null &&
                          aiState.data!.estimatedAmount.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _budgetMinController.text =
                                    aiState.data!.estimatedAmount;
                                _budgetMaxController.text =
                                    aiState.data!.estimatedAmount;
                                if (aiState.data!.currency.isNotEmpty) {
                                  _currencyController.text =
                                      aiState.data!.currency;
                                }
                              });
                              _markEdited('budgetMin');
                              _markEdited('budgetMax');
                              _markEdited('currency');
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 14,
                                  color: Color(0xFFFF763B),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.aiSuggestsAmount(
                                    formatAiSuggestedAmount(
                                      currency: aiState.data!.currency,
                                      amount: aiState.data!.estimatedAmount,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFFF763B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                    ],

                    // Location
                    GestureDetector(
                      onTap: _pickLocation,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            const Icon(
                              Iconsax.location_copy,
                              color: Colors.black87,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Builder(
                                builder: (context) {
                                  final locationText = _displayLocationText(
                                    captureState,
                                  );
                                  final isPlaceholder =
                                      locationText ==
                                      AppLocalizations.of(context)!.addLocation;
                                  return Text(
                                    locationText,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: isPlaceholder
                                          ? Colors.black54
                                          : Colors.black87,
                                    ),
                                  );
                                },
                              ),
                            ),
                            if (captureState.isCapturing &&
                                !captureState.hasLocation)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            else
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.grey,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (_locationHelperText(captureState) != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _locationHelperText(captureState)!,
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  captureState.error != null &&
                                      !captureState.hasLocation
                                  ? AppColors.error
                                  : captureState.needsConfirmation
                                  ? const Color(0xFF8A5A00)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),

                    if (widget.isTask) ...[
                      const SizedBox(height: 24),

                      VihiLabeledField(
                        label: l10n.estimatedDurationLabel,
                        leftInset: 0,
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          letterSpacing: 0.5,
                        ),
                        field: VihiTextField(
                          controller: _estimatedDurationController,
                          enabled: !isUploading,
                          decoration: InputDecoration(
                            hintText: l10n.gigTimelineHint,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Event category (Makeup / Décor)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.eventCategoryLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (
                            var i = 0;
                            i < kEventRequestCategories.length;
                            i++
                          ) ...[
                            if (i > 0) const SizedBox(width: 12),
                            UrgencyButton(
                              label: _eventCategoryLabel(
                                l10n,
                                kEventRequestCategories[i].id,
                              ),
                              value: kEventRequestCategories[i].id,
                              baseColor: kEventRequestCategories[i].color,
                              isSelected:
                                  _selectedCategoryId ==
                                  kEventRequestCategories[i].id,
                              onTap: () {
                                _markEdited('category');
                                setState(
                                  () => _selectedCategoryId =
                                      kEventRequestCategories[i].id,
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Event type (free text, e.g. "Wedding", "Birthday")
                      VihiLabeledField(
                        label: l10n.eventTypeLabel,
                        leftInset: 0,
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          letterSpacing: 0.5,
                        ),
                        field: VihiTextField(
                          controller: _eventTypeController,
                          enabled: !isUploading,
                          decoration: InputDecoration(
                            hintText: l10n.eventTypeHint,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Event date
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.eventDateLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: isUploading ? null : _pickEventDate,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Iconsax.calendar_copy,
                                color: Colors.black87,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _selectedEventDate == null
                                      ? l10n.eventDateHint
                                      : _formatEventDate(_selectedEventDate!),
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _selectedEventDate == null
                                        ? Colors.black54
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            // Sticky bottom bar: Cancel + Post
            Container(
              padding: EdgeInsets.only(left: 24, right: 24, top: 4, bottom: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: TextButton(
                          onPressed: isUploading
                              ? null
                              : () => _scheduleRouteExit((router) {
                                  if (router.canPop()) {
                                    router.pop();
                                  } else {
                                    router.go(AppRoutes.feed);
                                  }
                                }),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.grey.shade200,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Text(
                            l10n.cancel,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed:
                              isUploading ||
                                  (isExporting && widget.content == null)
                              ? null
                              : _handlePost,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF16D34),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: isUploading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : isExporting
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white70,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.exporting,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  widget.content != null
                                      ? l10n.update
                                      : l10n.postAction,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToChangeCover() {
    if (widget.asset == null) return;
    _dismissTransientUi();
    context.push(
      AppRoutes.chooseThumbnail,
      extra: PostThumbnailRouteArgs(
        asset: widget.asset!,
        flowKind: widget.flowKind,
        fromDescription: true,
      ),
    );
  }

  void _handlePost() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.pleaseAddDescription),
        ),
      );
      return;
    }

    // Extract hashtags locally and sanitize for API (alphanumeric, underscore, hyphen only)
    final hashtags = _extractHashtagTokens(description, requirePrefix: true);
    final manualTags = _extractHashtagTokens(_tagsController.text);
    final allTags = _sanitizeHashtagsForApi([...hashtags, ...manualTags]);
    final validationMessage = _validateSubmissionInputs(
      description: description,
      hashtags: allTags,
    );
    if (validationMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(validationMessage)));
      return;
    }
    final resolvedMentionIds = await _resolveMentionIdsForSubmission();
    if (resolvedMentionIds == null || !mounted) {
      return;
    }
    final selectedCurrency = canonicalCurrencyCode(_currencyController.text);
    final budgetMinWholeUnits = _parseEstimatedPriceWholeUnits(
      _budgetMinController.text.trim(),
    );
    final budgetMaxWholeUnits = _parseEstimatedPriceWholeUnits(
      _budgetMaxController.text.trim(),
    );
    final budgetMinMinorUnits = widget.isTask
        ? wholeUnitsToMinorUnits(
            budgetMinWholeUnits,
            currency: selectedCurrency,
          )
        : 0;
    final budgetMaxMinorUnits = widget.isTask
        ? wholeUnitsToMinorUnits(
            budgetMaxWholeUnits,
            currency: selectedCurrency,
          )
        : 0;
    // Keep estimated_price populated (= budget min) for back-compat.
    final estimatedPriceMinorUnits = budgetMinMinorUnits;
    final eventStartMillis = _selectedEventDate?.millisecondsSinceEpoch;

    final export = ref.read(videoExportProvider);
    final fileToUpload = export.processedFile ?? widget.metadata?.processedFile;

    // IF EDITING EXISTING CONTENT: skip media upload and update canonical content metadata.
    if (widget.content != null) {
      final ready = await _ensureLocationReadyForSubmission(
        contextLabel: AppLocalizations.of(context)!.thisPostUpdate,
      );
      if (!ready || !mounted) return;
      final contentRepository = ref.read(contentRepositoryProvider);
      final contentResult = await contentRepository.updateContent(
        contentId: widget.content!.contentId,
        caption: description,
        hashtags: allTags,
        mentions: resolvedMentionIds,
        locationName: _selectedLocation?.displayLabel,
        latitude: _selectedLocation?.latitude,
        longitude: _selectedLocation?.longitude,
        placeId: _selectedLocation?.placeId,
      );

      if (!contentResult.isSuccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(
                  context,
                )!.updateFailedWithError(contentResult.error ?? ''),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (widget.isTask && widget.content!.hasGig()) {
        final gigRepo = ref.read(gigRepositoryProvider);
        final gigResult = await gigRepo.updateGig(
          gigId: widget.content!.gig.gigId,
          title: title,
          description: description,
          estimatedPrice: estimatedPriceMinorUnits,
          currency: selectedCurrency,
          categoryId: _selectedCategoryId,
          eventType: _eventTypeController.text.trim().isEmpty
              ? null
              : _eventTypeController.text.trim(),
          eventStart: eventStartMillis,
          budgetMin: budgetMinMinorUnits,
          budgetMax: budgetMaxMinorUnits,
          locationLat: _selectedLocation?.latitude,
          locationLng: _selectedLocation?.longitude,
          locationName: _selectedLocation?.displayLabel,
          estimatedDuration: _estimatedDurationController.text.trim(),
        );
        if (!gigResult.isSuccess) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(
                    context,
                  )!.updateFailedWithError(gigResult.error ?? ''),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }

      if (mounted) {
        final contentId = widget.content!.contentId;
        final creatorId = _editedContentOwnerId();
        final presentationOverride = _buildContentPresentationOverride(
          caption: description,
          gigTitle: title.isEmpty ? null : title,
          estimatedPrice: estimatedPriceMinorUnits,
          currency: selectedCurrency,
          gigType: null,
        );
        final container = ProviderScope.containerOf(context, listen: false);
        container
            .read(contentPresentationOverridesProvider.notifier)
            .setOverride(contentId, presentationOverride);
        unawaited(
          _awaitEditedContentConvergence(
            container: container,
            contentId: contentId,
            creatorId: creatorId,
            presentationOverride: presentationOverride,
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.postUpdatedMessage),
          ),
        );
        _scheduleRouteExit((router) {
          if (router.canPop()) {
            router.pop(PostEditResult(contentId: contentId));
          } else {
            router.go(AppRoutes.feed);
          }
        });
      }
      return;
    }

    if (fileToUpload == null || export.isExporting) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.exportingVideoPleaseWait),
        ),
      );
      return;
    }

    // Description-first: use draft cover (selected or auto preview). Submit step: metadata thumbnail.
    final draft = ref.read(createPostDraftProvider);
    if (draft.analysisJobId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.aiAnalysisRequiredBeforePosting,
          ),
        ),
      );
      return;
    }
    final durationLimit = await _resolveSubmissionDurationLimit(
      composition: draft.composition,
      fileToUpload: fileToUpload,
    );
    if (!mounted || durationLimit == null) return;
    if (durationLimit.isOverLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.postDurationOverLimit(
              _formatVideoDuration(durationLimit.overflowDuration),
            ),
          ),
        ),
      );
      return;
    }
    final thumbToUpload =
        widget.metadata?.thumbnailFile ??
        draft.selectedThumbnailFile ??
        draft.previewThumbnailFile;

    if (thumbToUpload == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.preparingCoverTryAgain),
        ),
      );
      return;
    }

    final ready = await _ensureLocationReadyForSubmission(
      contextLabel: AppLocalizations.of(context)!.thisPost,
    );
    if (!ready || !mounted) return;

    final latitude = _selectedLocation?.latitude;
    final longitude = _selectedLocation?.longitude;
    final locationName = _selectedLocation?.displayLabel;
    final placeId = _selectedLocation?.placeId;
    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.selectLocationBeforePosting,
          ),
        ),
      );
      return;
    }

    _dismissTransientUi();

    // Start upload in background and navigate immediately
    ref
        .read(videoPostProvider.notifier)
        .createPost(
          file: fileToUpload,
          thumbnailFile: thumbToUpload,
          title: widget.isTask ? title : null,
          description: description,
          locationName: locationName,
          latitude: latitude,
          longitude: longitude,
          placeId: placeId,
          hashtags: allTags,
          mentions: resolvedMentionIds,
          budgetMin: widget.isTask ? budgetMinWholeUnits : null,
          budgetMax: widget.isTask ? budgetMaxWholeUnits : null,
          currency: widget.isTask ? selectedCurrency : null,
          categoryId: widget.isTask ? _selectedCategoryId : null,
          eventType: widget.isTask && _eventTypeController.text.trim().isNotEmpty
              ? _eventTypeController.text.trim()
              : null,
          eventStart: widget.isTask ? eventStartMillis : null,
          estimatedDuration: widget.isTask
              ? _estimatedDurationController.text.trim()
              : null,
          isGig: widget.isTask,
          aiAnalysisJobId: draft.analysisJobId,
          audioLocaleHint: draft.audioLocaleHint,
          audioLocaleConfidence: draft.audioLocaleConfidence,
          audioSpeechPresent: draft.audioSpeechPresent,
          audioIsMixedLanguage: draft.audioIsMixedLanguage,
          audioLocaleAlternatives: draft.audioLocaleAlternatives,
        );

    // Navigate to feed immediately
    _returnToFeedAfterSubmit();
  }

  Future<VideoDurationLimit?> _resolveSubmissionDurationLimit({
    required VideoEditorComposition? composition,
    required File fileToUpload,
  }) async {
    if (composition != null) {
      return VideoDurationLimit.fromComposition(
        composition,
        maxDuration: CreatePostConstraints.maxVideoDuration,
      );
    }
    final duration = await _readVideoDuration(fileToUpload.path);
    if (!mounted) return null;
    if (duration == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.couldNotVerifyVideoLength,
          ),
        ),
      );
      return null;
    }
    return VideoDurationLimit.fromDuration(
      duration,
      maxDuration: CreatePostConstraints.maxVideoDuration,
    );
  }

  Future<Duration?> _readVideoDuration(String path) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    final controller = createFileVideoController(file);
    try {
      final initialized = await initializeVideoController(controller);
      if (!initialized) return null;
      return controller.value.duration;
    } catch (_) {
      return null;
    } finally {
      await disposeVideoController(controller, pauseFirst: false);
    }
  }

  static String _formatVideoDuration(Duration duration) {
    if (duration <= Duration.zero) return '0s';
    final totalSeconds = (duration.inMilliseconds / 1000).ceil();
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes == 0) return '${totalSeconds}s';
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildAiActionBadge({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required Color backgroundColor,
    required Color textColor,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencySelectorValue extends StatelessWidget {
  const _CurrencySelectorValue({
    required this.entry,
    required this.fallbackLabel,
  });

  final CurrencyCatalogEntry? entry;
  final String fallbackLabel;

  @override
  Widget build(BuildContext context) {
    final displayLabel = entry?.inlineLabel ?? fallbackLabel;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (entry?.primaryCountry != null) ...[
          ClipOval(
            child: CountryFlag.simplified(
              entry!.primaryCountry!,
              width: 18,
              height: 18,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          displayLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 2),
        const Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 18,
          color: Colors.black54,
        ),
      ],
    );
  }
}

/// A single rounded amount field used for the event-request budget range
/// (one for the minimum, one for the maximum). Both share the currency picker
/// rendered alongside the [budgetRangeLabel] above.
class _BudgetAmountField extends StatelessWidget {
  const _BudgetAmountField({
    required this.controller,
    required this.hintText,
    required this.enabled,
  });

  final TextEditingController controller;
  final String hintText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black38,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D3135),
        ),
      ),
    );
  }
}
