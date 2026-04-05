import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/shutdown_aware_video_controller.dart';
import '../../../ai_post_analysis/domain/entities/ai_post_analysis.dart';
import '../../../ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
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
import '../widgets/post_input_widgets.dart';
import '../widgets/post_location_confirmation_sheet.dart';
import '../widgets/urgency_selection_widgets.dart';
import '../../../search/data/repositories/search_repository.dart';
import '../../../search/domain/entities/hashtag_search_result.dart';
import '../../../search/domain/entities/discover_result_item.dart';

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

  static int _parseEstimatedPriceRupees(String? estimatedAmount) {
    if (estimatedAmount == null || estimatedAmount.trim().isEmpty) {
      return 0;
    }
    return int.tryParse(
          estimatedAmount.trim().replaceAll(RegExp(r'[^\d]'), ''),
        ) ??
        0;
  }

  static String? _mapUrgencyForGig(String? urgency) {
    if (urgency == null || urgency.isEmpty) return null;
    switch (urgency.toLowerCase()) {
      case 'urgent':
        return 'urgent';
      case 'high_priority':
        return 'urgent';
      case 'custom':
        return 'flexible';
      default:
        return 'normal';
    }
  }

  static String _normalizeCurrency(String? currency) {
    final normalized = (currency ?? '').trim().toUpperCase();
    switch (normalized) {
      case 'USD':
        return 'USD';
      case 'INR':
        return 'INR';
      default:
        return 'INR';
    }
  }

  late final MentionTextEditingController _descriptionController;
  late final ScrollController _descriptionScrollController;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _estimatedAmountController =
      TextEditingController();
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

  // Gig post fields
  String _selectedUrgency = ''; // 'urgent', 'high_priority', or 'custom'
  bool _allowPop = false;
  bool _aiFillStarted = false;
  bool _aiFailureNoticeShown = false;
  final Set<String> _editedFields = <String>{};

  Future<void> _backCleanupIfExporting() async {
    if (_allowPop) return;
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
      setState(() => _allowPop = true);
      // Use context.go to navigate back to editor; Navigator.pop can empty the
      // go_router stack and crash when coming from pushReplacement.
      context.go(
        AppRoutes.editPost,
        extra: PostEditorRouteArgs(
          asset: widget.asset!,
          flowKind: widget.flowKind,
        ),
      );
      return;
    }
    // Submit step: allow pop without confirmation.
    setState(() => _allowPop = true);
    if (!mounted) return;
    context.pop();
  }

  Future<bool> _showBackToEditorConfirmation() async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n?.stopExportTitle ?? 'Stop export?'),
        content: Text(
          l10n?.backToEditorExportMessage ??
              'If you go back to the editor, the current export will be stopped '
                  'and you\'ll need to export again. Go back?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n?.stay ?? 'Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n?.goBack ?? 'Go back'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _editVideoWithConfirmation() async {
    if (ref.read(videoPostProvider).isUploading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Upload in progress. Please wait before editing.'),
        ),
      );
      return;
    }
    if (widget.asset == null) return;
    // In description-first step: always confirm, then cleanup and go to editor.
    if (widget.isDescriptionFirstMode) {
      final goBack = await _showBackToEditorConfirmation();
      if (!goBack || !mounted) return;
      ref.read(aiPostAnalysisProvider.notifier).cancel();
      unawaited(ref.read(videoExportProvider.notifier).cleanupAiPreviewFile());
      ref.read(videoExportProvider.notifier).reset();
      await ref
          .read(createPostDraftProvider.notifier)
          .cleanupMediaOutputsButKeepDetails();
      if (!mounted) return;
    } else {
      unawaited(
        ref
            .read(createPostDraftProvider.notifier)
            .cleanupMediaOutputsButKeepDetails(),
      );
    }
    if (!mounted) return;
    context.go(
      AppRoutes.editPost,
      extra: PostEditorRouteArgs(
        asset: widget.asset!,
        flowKind: widget.flowKind,
      ),
    );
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
    _estimatedAmountController.addListener(
      () => _markEdited('estimatedAmount'),
    );
    _currencyController.addListener(() => _markEdited('currency'));
    _estimatedDurationController.addListener(() => _markEdited('duration'));

    // Hydrate from draft session or existing video (if editing).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (widget.content != null) {
        final v = widget.content!;
        if (_descriptionController.text.isEmpty) {
          _descriptionController.text = v.caption;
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
        if (widget.isTask && v.hasGig() && _titleController.text.isEmpty) {
          _titleController.text = v.gig.title;
          if (_estimatedAmountController.text.isEmpty &&
              v.gig.estimatedPrice > 0) {
            _estimatedAmountController.text = (v.gig.estimatedPrice ~/ 100)
                .toString();
          }
          if (_currencyController.text.isEmpty && v.gig.currency.isNotEmpty) {
            _currencyController.text = v.gig.currency;
          }
          if (_selectedUrgency.isEmpty && v.gig.urgency.isNotEmpty) {
            _selectedUrgency = v.gig.urgency;
          }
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
    _currencyController.dispose();
    _tagsController.dispose();
    _descriptionFocusNode.dispose();
    _tagsFocusNode.dispose();
    _removeOverlay();
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged() {
    _markEdited('description');
    ref
        .read(createPostDraftProvider.notifier)
        .updateDetails(descriptionText: _descriptionController.text);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _handleMentions();
    });
  }

  void _onTagsChanged() {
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
    if (!mounted || _aiFillStarted || !data.hasContent) return;
    _aiFillStarted = true;

    Future<void> applyField(
      String key,
      String value,
      TextEditingController controller,
    ) async {
      if (!mounted || value.trim().isEmpty) return;
      if (_editedFields.contains(key)) return;
      setState(() {
        controller.text = value.trim();
      });
      await Future.delayed(const Duration(milliseconds: 180));
    }

    await applyField('title', data.title, _titleController);
    await applyField('description', data.description, _descriptionController);
    await applyField(
      'estimatedAmount',
      data.estimatedAmount,
      _estimatedAmountController,
    );
    await applyField('currency', data.currency, _currencyController);
    await applyField(
      'duration',
      data.estimatedDuration,
      _estimatedDurationController,
    );

    if (!_editedFields.contains('urgency')) {
      final normalized = _normalizeUrgency(data.urgency);
      if (normalized.isNotEmpty) {
        setState(() {
          _selectedUrgency = normalized;
        });
        await Future.delayed(const Duration(milliseconds: 180));
      }
    }

    if (!_editedFields.contains('tags') && data.tags.isNotEmpty) {
      _tagsController.text = data.tags.map((t) => '#${t.trim()}').join(' ');
    }
  }

  String _getCurrencySymbol() {
    final c = _currencyController.text.toUpperCase();
    if (c == 'USD') return '\$';
    return '₹'; // Default to INR
  }

  void _toggleCurrency() {
    if (mounted) {
      setState(() {
        if (_currencyController.text.toUpperCase() == 'INR') {
          _currencyController.text = 'USD';
        } else {
          _currencyController.text = 'INR';
        }
      });
      _markEdited('currency');
    }
  }

  String _normalizeUrgency(String urgency) {
    final u = urgency.toLowerCase().trim();
    if (u.isEmpty) return 'regular'; // Default if empty
    if (u.contains('urgent') || u.contains('emergency') || u.contains('asap')) {
      return 'urgent';
    }
    if (u.contains('high')) {
      return 'high_priority';
    }
    if (u.contains('low') ||
        u.contains('medium') ||
        u.contains('standard') ||
        u.contains('normal') ||
        u.contains('regular')) {
      return 'regular';
    }
    // If it just says "priority", check for "low" or "med" before defaulting to high
    if (u.contains('priority')) {
      if (u.contains('low') || u.contains('reg') || u.contains('norm')) {
        return 'regular';
      }
      return 'high_priority';
    }
    return 'regular'; // Final fallback
  }

  void _handleMentions() {
    if (!_descriptionFocusNode.hasFocus) {
      _removeOverlay();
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
      _removeOverlay();
      return;
    }

    final String word = text.substring(start, cursor);

    if (word.startsWith('@') && word.length > 1) {
      final query = word.substring(1);
      _searchUsers(query);
    } else {
      _removeOverlay();
    }
  }

  void _handleHashtagSuggestions() {
    if (!_tagsFocusNode.hasFocus) {
      _removeOverlay();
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
      _removeOverlay();
      return;
    }

    String word = text.substring(start, cursor).trim();
    if (word.startsWith('#')) {
      word = word.substring(1);
    }

    if (word.isNotEmpty) {
      _searchHashtags(word);
    } else {
      _removeOverlay();
    }
  }

  Future<void> _searchHashtags(String query) async {
    final result = await ref
        .read(searchRepositoryProvider)
        .search(query: query);
    if (result.isSuccess && mounted) {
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
        _removeOverlay();
      }
    }
  }

  Future<void> _searchUsers(String query) async {
    final result = await ref.read(profileRepositoryProvider).searchUsers(query);
    if (result.isSuccess && mounted) {
      setState(() {
        _mentionSuggestions = result.data?.users ?? [];
        _hashtagSuggestions = []; // Clear other suggestions
      });
      if (_mentionSuggestions.isNotEmpty) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    }
  }

  void _showOverlay() {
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
                                '${tag.useCount} public posts',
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

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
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

    _selectedMentions.add(user.id);
    _removeOverlay();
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

  Future<void> _pickLocation() async {
    if (ref.read(videoPostProvider).isUploading) return;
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
      return 'Locating your area…';
    }
    return 'Add Location';
  }

  String? _locationHelperText(PostLocationCaptureState captureState) {
    if (widget.content != null) return null;
    if (captureState.error != null && !captureState.hasLocation) {
      return captureState.error;
    }
    if (captureState.isCapturing && !captureState.hasLocation) {
      return 'Locating your area…';
    }
    if (captureState.location != null && captureState.needsConfirmation) {
      if (captureState.location!.quality == PostLocationQuality.stale) {
        return 'Detected area is a little old. You can keep it or refine it on the map.';
      }
      return 'Location may be broad. You can keep this area or refine it on the map.';
    }
    if (captureState.location != null && captureState.isReadyForAutomaticUse) {
      return 'Using ${captureState.location!.displayLabel}';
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
            'We could not detect your area for $contextLabel. Please adjust it on the map.',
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
          : 'Detected area',
      accuracyMeters: location.accuracyMeters,
      isApproximatePermission: _isApproximatePermission(captureState),
      title: location.quality == PostLocationQuality.stale
          ? 'Detected area is a little old'
          : 'Location may be broad',
      message: location.quality == PostLocationQuality.stale
          ? 'We found ${location.displayLabel}, but the location fix is a little old. You can keep it or refine it on the map.'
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
    if (!processedFile.existsSync()) return;
    try {
      final dir = await getTemporaryDirectory();
      final thumbPath = await VideoThumbnail.thumbnailFile(
        video: processedFile.path,
        thumbnailPath: dir.path,
        imageFormat: ImageFormat.PNG,
        maxWidth: 180,
        quality: 80,
      );
      if (thumbPath == null || !mounted) return;
      final file = File(thumbPath);
      if (!file.existsSync()) return;
      ref.read(createPostDraftProvider.notifier).setPreviewThumbnailFile(file);
      if (mounted) setState(() {});
    } catch (_) {
      // Ignore; keep showing the pre-export thumbnail
    }
  }

  @override
  Widget build(BuildContext context) {
    final postState = ref.watch(videoPostProvider);
    final authState = ref.watch(authStateProvider).value;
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
        final wasExporting = prev?.isExporting ?? false;
        if (wasExporting && !next.isExporting && next.processedFile != null) {
          unawaited(_replacePreviewWithEditedThumbnail(next.processedFile!));
        }
      });
    }

    if (isDescriptionFirst && widget.isTask) {
      ref.listen<AiPostAnalysisState>(aiPostAnalysisProvider, (prev, next) {
        if (!mounted) return;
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
      if (!mounted || widget.content != null) return;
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
      canPop: _allowPop,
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
            widget.isTask ? 'New Gig Post' : 'New Post',
            style: const TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w500,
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
                    if (isDescriptionFirst && widget.isTask)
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
                                ? 'AI suggestions applied. You can edit everything before posting.'
                                : (aiState.warning ??
                                      'AI is preparing suggestions for this gig post.'),
                            style: TextStyle(
                              fontSize: 12,
                              color: aiState.phase == AiAnalysisPhase.succeeded
                                  ? Colors.green.shade800
                                  : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    // Export progress (description-first step only). Isolated in Consumer
                    // so progress updates don't rebuild the thumbnail and cause flashing.
                    if (isDescriptionFirst)
                      Consumer(
                        builder: (context, ref, _) {
                          final export = ref.watch(videoExportProvider);
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: export.progress.clamp(0.0, 1.0),
                                  minHeight: 6,
                                  backgroundColor: Colors.grey.shade200,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                export.isExporting
                                    ? 'Exporting… ${(export.progress * 100).toStringAsFixed(0)}%'
                                    : (export.error != null
                                          ? 'Export failed'
                                          : 'Export ready'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: export.error != null
                                      ? Colors.red
                                      : Colors.black54,
                                ),
                              ),
                              if (export.error != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    export.error!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.red,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              const SizedBox(height: 16),
                            ],
                          );
                        },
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
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const SizedBox(
                                                    width: 40,
                                                    height: 40,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 3,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                            Color
                                                          >(Colors.white),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    '${(export.progress * 100).toStringAsFixed(0)}%',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ],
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
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.auto_awesome,
                                                  size: 14,
                                                  color: Color(0xFFF16D34),
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  'AI analysed',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                      // "Edit" Button
                                      Positioned(
                                        bottom: 8,
                                        left: 8,
                                        child: GestureDetector(
                                          onTap: _editVideoWithConfirmation,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Iconsax.edit_2_copy,
                                                  size: 14,
                                                  color: Colors.black,
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Edit',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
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
                              label: const Text('Change cover'),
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
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Generated with Ai',
                                  style: TextStyle(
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
                        label: 'GIG TITLE',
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
                          decoration: const InputDecoration(
                            hintText: 'eg. Kitchen sink repair',
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFEEEEEE)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFF16D34)),
                            ),
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Description
                    CompositedTransformTarget(
                      link: _layerLink,
                      child: VihiLabeledField(
                        label: 'DESCRIPTION',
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
                              decoration: const InputDecoration(
                                hintText: 'Describe the problem briefly',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                alignLabelWithHint: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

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
                          label: 'Add Hashtags',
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

                    // Estimated Amount (Only for Gig Posts)
                    if (widget.isTask) ...[
                      Row(
                        children: [
                          const Icon(
                            Iconsax.empty_wallet_copy,
                            color: Colors.black87,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Estimated amount',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: _toggleCurrency,
                                  behavior: HitTestBehavior.opaque,
                                  child: Text(
                                    _getCurrencySymbol(),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  width: 1,
                                  height: 22,
                                  color: Colors.grey.withValues(alpha: 0.2),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 60,
                                  child: TextField(
                                    controller: _estimatedAmountController,
                                    enabled: !isUploading,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      focusedErrorBorder: InputBorder.none,
                                      filled: false,
                                      isDense: true,
                                      isCollapsed: true,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3135),
                                    ),
                                  ),
                                ),
                              ],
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
                              if (aiState.data!.estimatedAmount.isNotEmpty) {
                                setState(() {
                                  _estimatedAmountController.text =
                                      aiState.data!.estimatedAmount;
                                  if (aiState.data!.currency.isNotEmpty) {
                                    _currencyController.text =
                                        aiState.data!.currency;
                                  }
                                });
                                _markEdited('estimatedAmount');
                                _markEdited('currency');
                              }

                              final normalized = _normalizeUrgency(
                                aiState.data!.urgency,
                              );
                              setState(() => _selectedUrgency = normalized);
                              _markEdited('urgency');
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
                                  'Ai Suggests ${aiState.data!.currency.toUpperCase() == 'USD' ? '\$' : '₹'}${aiState.data!.estimatedAmount}',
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
                              child: Text(
                                _displayLocationText(captureState),
                                style: TextStyle(
                                  fontSize: 16,
                                  color:
                                      _displayLocationText(captureState) ==
                                          'Add Location'
                                      ? Colors.black54
                                      : Colors.black87,
                                ),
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
                        label: 'ESTIMATED DURATION',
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
                          decoration: const InputDecoration(
                            hintText: 'eg. 2 days or 4 hours',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Choose Urgency
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Choose Urgency',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Urgency Buttons
                      Row(
                        children: [
                          UrgencyButton(
                            label: 'Urgent',
                            icon: Icons.priority_high,
                            value: 'urgent',
                            baseColor: const Color(0xFFFF4444),
                            isSelected: _selectedUrgency == 'urgent',
                            onTap: () {
                              _markEdited('urgency');
                              setState(() => _selectedUrgency = 'urgent');
                            },
                          ),
                          const SizedBox(width: 12),
                          UrgencyButton(
                            label: 'High Priority',
                            icon: Icons.bolt,
                            value: 'high_priority',
                            baseColor: const Color(0xFFF16D34),
                            isSelected: _selectedUrgency == 'high_priority',
                            onTap: () {
                              _markEdited('urgency');
                              setState(
                                () => _selectedUrgency = 'high_priority',
                              );
                            },
                          ),
                          const SizedBox(width: 12),
                          UrgencyButton(
                            label: 'Regular',
                            value: 'regular',
                            baseColor: const Color(0xFF2196F3),
                            isSelected: _selectedUrgency == 'regular',
                            onTap: () {
                              _markEdited('urgency');
                              setState(() => _selectedUrgency = 'regular');
                            },
                          ),
                        ],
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
                          onPressed: isUploading ? null : () => context.pop(),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.grey.shade200,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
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
                              : () => _handlePost(authState?.username ?? ''),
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
                              ? const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white70,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Exporting…',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  widget.content != null ? 'Update' : 'Post',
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
    context.push(
      AppRoutes.chooseThumbnail,
      extra: PostThumbnailRouteArgs(
        asset: widget.asset!,
        flowKind: widget.flowKind,
        fromDescription: true,
      ),
    );
  }

  void _handlePost(String username) async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please add a description')));
      return;
    }
    if (widget.isTask && title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please add a gig title.')));
      return;
    }
    if (widget.isTask) {
      final estimatedAmount = _estimatedAmountController.text.trim();
      final estimatedAmountValue = int.tryParse(
        estimatedAmount.replaceAll(RegExp(r'[^\d]'), ''),
      );
      if (estimatedAmountValue == null || estimatedAmountValue <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid estimated amount for the gig.'),
          ),
        );
        return;
      }
    }

    // Extract hashtags locally and sanitize for API (alphanumeric, underscore, hyphen only)
    final regex = RegExp(r'\#\w+');
    final matches = regex.allMatches(description);
    final hashtags = matches
        .map((m) => (m.group(0) ?? '').replaceFirst('#', '').toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final manualTags = _tagsController.text
        .split(',')
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final allTags = _sanitizeHashtagsForApi([...hashtags, ...manualTags]);

    final export = ref.read(videoExportProvider);
    final fileToUpload = export.processedFile ?? widget.metadata?.processedFile;

    // IF EDITING EXISTING CONTENT: skip media upload and update canonical content metadata.
    if (widget.content != null) {
      final ready = await _ensureLocationReadyForSubmission(
        contextLabel: 'this post update',
      );
      if (!ready || !mounted) return;
      final contentRepository = ref.read(contentRepositoryProvider);
      final contentResult = await contentRepository.updateContent(
        contentId: widget.content!.contentId,
        caption: description,
        hashtags: allTags,
        mentions: _selectedMentions,
        locationName: _selectedLocation?.displayLabel,
        latitude: _selectedLocation?.latitude,
        longitude: _selectedLocation?.longitude,
        placeId: _selectedLocation?.placeId,
      );

      if (!contentResult.isSuccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Update failed: ${contentResult.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (widget.isTask && widget.content!.hasGig()) {
        final gigRepo = ref.read(gigRepositoryProvider);
        final estimatedPriceRupees = _parseEstimatedPriceRupees(
          _estimatedAmountController.text.trim(),
        );
        final gigResult = await gigRepo.updateGig(
          gigId: widget.content!.gig.gigId,
          title: title.isNotEmpty ? title : 'Gig',
          description: description,
          tags: allTags,
          estimatedPrice: estimatedPriceRupees > 0
              ? estimatedPriceRupees * 100
              : 0,
          currency: _normalizeCurrency(_currencyController.text.trim()),
          urgency: _mapUrgencyForGig(_selectedUrgency),
          locationLat: _selectedLocation?.latitude,
          locationLng: _selectedLocation?.longitude,
          locationName: _selectedLocation?.displayLabel,
          estimatedDuration: _estimatedDurationController.text.trim().isNotEmpty
              ? _estimatedDurationController.text.trim()
              : null,
        );
        if (!gigResult.isSuccess) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Update failed: ${gigResult.error}'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post updated successfully')),
        );
        context.pop();
      }
      return;
    }

    if (fileToUpload == null || export.isExporting) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Exporting video… please wait')),
      );
      return;
    }

    // Description-first: use draft cover (selected or auto preview). Submit step: metadata thumbnail.
    final draft = ref.read(createPostDraftProvider);
    final durationLimit = await _resolveSubmissionDurationLimit(
      composition: draft.composition,
      fileToUpload: fileToUpload,
    );
    if (!mounted || durationLimit == null) return;
    if (durationLimit.isOverLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Posts must be 60s or shorter. Trim ${_formatVideoDuration(durationLimit.overflowDuration)} to continue.',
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
        const SnackBar(
          content: Text('Preparing cover… wait a moment and try again'),
        ),
      );
      return;
    }

    final ready = await _ensureLocationReadyForSubmission(
      contextLabel: 'this post',
    );
    if (!ready || !mounted) return;

    final latitude = _selectedLocation?.latitude;
    final longitude = _selectedLocation?.longitude;
    final locationName = _selectedLocation?.displayLabel;
    final placeId = _selectedLocation?.placeId;
    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a location before posting.'),
        ),
      );
      return;
    }

    // Start upload in background and navigate immediately
    ref
        .read(videoPostProvider.notifier)
        .createPost(
          file: fileToUpload,
          thumbnailFile: thumbToUpload,
          description: widget.isTask && title.isNotEmpty
              ? '$title\n$description'
              : description,
          locationName: locationName,
          latitude: latitude,
          longitude: longitude,
          placeId: placeId,
          hashtags: allTags,
          mentions: _selectedMentions,
          estimatedAmount: widget.isTask
              ? _estimatedAmountController.text.trim()
              : null,
          currency: widget.isTask ? _currencyController.text.trim() : null,
          urgency: widget.isTask ? _selectedUrgency : null,
          estimatedDuration: widget.isTask
              ? _estimatedDurationController.text.trim()
              : null,
          isGig: widget.isTask,
        );

    // Navigate to feed immediately
    if (mounted) {
      context.go(AppRoutes.feed);
    }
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
        const SnackBar(
          content: Text(
            'Could not verify video length. Please reopen the editor and try again.',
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
    final controller = createShutdownAwareFileVideoController(file);
    try {
      final initialized = await initializeShutdownAwareVideoController(
        controller,
      );
      if (!initialized) return null;
      return controller.value.duration;
    } catch (_) {
      return null;
    } finally {
      await disposeShutdownAwareVideoController(controller, pauseFirst: false);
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
