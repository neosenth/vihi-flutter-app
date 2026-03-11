import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import '../../../onboarding/data/repositories/onboarding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../ai_post_analysis/domain/entities/ai_post_analysis.dart';
import '../../../ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../providers/video_post_provider.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;
import '../../domain/entities/post_metadata.dart';
import '../../domain/entities/post_location.dart';
import '../providers/video_export_provider.dart';
import '../providers/create_post_draft_provider.dart';
import '../../../video_editor/data/native_export_config.dart';
import '../widgets/post_input_widgets.dart';
import '../widgets/urgency_selection_widgets.dart';

class NewPostScreen extends ConsumerStatefulWidget {
  final Object extra;
  final bool isTask;

  const NewPostScreen({super.key, required this.extra, this.isTask = false});

  VideoEditMetadata? get metadata {
    if (extra is VideoEditMetadata) {
      return extra as VideoEditMetadata;
    }
    return null;
  }

  videov1.Video? get video {
    if (extra is videov1.Video) {
      return extra as videov1.Video;
    }
    return null;
  }

  AssetEntity? get asset {
    if (extra is VideoEditMetadata) {
      return (extra as VideoEditMetadata).asset;
    }
    if (extra is Map) {
      return (extra as Map)['asset'] as AssetEntity?;
    }
    if (extra is AssetEntity) {
      return extra as AssetEntity;
    }
    return null;
  }

  /// True when this screen is the description step (Edit → Description → Cover → Submit).
  bool get isDescriptionFirstMode => metadata == null && asset != null;

  @override
  ConsumerState<NewPostScreen> createState() => _NewPostScreenState();
}

class _NewPostScreenState extends ConsumerState<NewPostScreen> {
  static const _aiFlowFlagKey = 'AI_JOB_POST_FLOW_ENABLED';

  late final MentionTextEditingController _descriptionController;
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

  // Mentions logic
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  List<PublicUser> _mentionSuggestions = [];
  Timer? _debounce;
  final List<String> _selectedMentions = []; // Store User IDs

  PostLocation? _selectedLocation;

  // Job post fields
  String _selectedUrgency = ''; // 'urgent', 'high_priority', or 'custom'
  final bool _isGeneratingDescription = false;
  bool _allowPop = false;
  bool _autoLocationAttempted = false;
  bool _locationPromptShown = false;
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
      await ref
          .read(createPostDraftProvider.notifier)
          .cleanupMediaOutputsButKeepDetails();
      if (!mounted) return;
      setState(() => _allowPop = true);
      Navigator.of(context).pop();
      return;
    }
    // Submit step: allow pop without confirmation.
    setState(() => _allowPop = true);
    if (!mounted) return;
    Navigator.of(context).pop();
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
      extra: {'asset': widget.asset!, 'isTask': widget.isTask},
    );
  }

  @override
  void initState() {
    super.initState();
    _descriptionController = MentionTextEditingController();

    // Listen for mentions/hashtags
    _descriptionController.addListener(_onTextChanged);
    _titleController.addListener(() => _markEdited('title'));
    _estimatedAmountController.addListener(
      () => _markEdited('estimatedAmount'),
    );
    _currencyController.addListener(() => _markEdited('currency'));
    _tagsController.addListener(() => _markEdited('tags'));
    _estimatedDurationController.addListener(() => _markEdited('duration'));

    // Hydrate from draft session (if available).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final draft = ref.read(createPostDraftProvider);
      if (_descriptionController.text.isEmpty &&
          draft.descriptionText.isNotEmpty) {
        _descriptionController.text = draft.descriptionText;
      }
      if (draft.location != null) {
        _selectedLocation = draft.location;
        _locationController.text = draft.location!.placeName;
      } else if (_locationController.text.isEmpty &&
          draft.locationText.isNotEmpty) {
        _locationController.text = draft.locationText;
      }
      unawaited(_autoSelectCurrentLocationIfNeeded());
      _startFinalExportIfNeeded(draft);
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _titleController.dispose();
    _locationController.dispose();
    _currencyController.dispose();
    _tagsController.dispose();
    _estimatedDurationController.dispose();
    _descriptionFocusNode.dispose();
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

  bool get _aiFlowEnabled {
    final value = (dotenv.env[_aiFlowFlagKey] ?? '').trim().toLowerCase();
    return value == '1' || value == 'true' || value == 'yes';
  }

  void _markEdited(String field) {
    _editedFields.add(field);
  }

  /// Kicks off the 1080p final export if the composition is available in draft
  /// and no export is already running or complete.
  ///
  /// For **normal posts** this is the only export (triggered here on entry).
  /// For **job posts** the 1080p export was already started on the progress
  /// screen; this method detects that and does nothing.
  void _startFinalExportIfNeeded(CreatePostDraftState draft) {
    final export = ref.read(videoExportProvider);
    // Already exporting or already have a result — nothing to do.
    if (export.isExporting || export.processedFile != null) return;

    final composition = draft.composition;
    if (composition == null || !composition.hasSegments) return;

    unawaited(
      ref.read(videoExportProvider.notifier).startNativeExport(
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
      controller.text = value.trim();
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
    if (!_editedFields.contains('urgency') && data.urgency.isNotEmpty) {
      setState(() {
        _selectedUrgency = data.urgency;
      });
      await Future.delayed(const Duration(milliseconds: 180));
    }
    if (!_editedFields.contains('tags') && data.tags.isNotEmpty) {
      _tagsController.text = data.tags.join(', ');
    }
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

  Future<void> _searchUsers(String query) async {
    final result = await ref
        .read(onboardingRepositoryProvider)
        .searchUsers(query);
    if (result.isSuccess && mounted) {
      setState(() {
        _mentionSuggestions = result.data?.users ?? [];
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

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width - 48, // Padding matched
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 50), // Standard height offset
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _mentionSuggestions.length,
                itemBuilder: (context, index) {
                  final user = _mentionSuggestions[index];
                  final name = [user.firstName, user.lastName].join(' ');
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Text(
                        user.username.isNotEmpty
                            ? user.username[0].toUpperCase()
                            : '?',
                        style: const TextStyle(color: AppColors.primary),
                      ),
                    ),
                    title: Text(user.username),
                    subtitle: Text(name),
                    onTap: () => _insertMention(user),
                  );
                },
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

  Future<void> _pickLocation() async {
    if (ref.read(videoPostProvider).isUploading) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final picked = await context.push<PostLocation>(
      AppRoutes.postLocationPicker,
    );
    if (picked == null) return;
    if (!mounted) return;
    setState(() {
      _selectedLocation = picked;
      _locationController.text = picked.placeName;
    });
    ref.read(createPostDraftProvider.notifier).setLocation(picked);
  }

  Future<void> _autoSelectCurrentLocationIfNeeded() async {
    if (_autoLocationAttempted || _selectedLocation != null) return;
    _autoLocationAttempted = true;
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showLocationPromptBanner(
          'Turn on location to auto-fill your current address.',
          openLocationSettings: true,
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showLocationPromptBanner(
          'Enable location permission to auto-fill your current address.',
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      final reverse = await _reverseGeocode(pos.latitude, pos.longitude);
      if (!mounted || _selectedLocation != null) return;

      final address = reverse?['formatted_address']?.trim();
      final placeId = reverse?['place_id']?.trim();
      final fallbackName =
          '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
      final autoLocation = PostLocation(
        placeName: (address != null && address.isNotEmpty)
            ? address
            : fallbackName,
        latitude: pos.latitude,
        longitude: pos.longitude,
        placeId: (placeId != null && placeId.isNotEmpty) ? placeId : null,
      );

      setState(() {
        _selectedLocation = autoLocation;
        _locationController.text = autoLocation.placeName;
      });
      ref.read(createPostDraftProvider.notifier).setLocation(autoLocation);
      if (_locationPromptShown) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
    } catch (_) {
      _showLocationPromptBanner(
        'Could not fetch your location automatically. You can still add it manually.',
      );
    }
  }

  Future<Map<String, String>?> _reverseGeocode(double lat, double lng) async {
    final mapsApiKey = (dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '').trim();
    if (mapsApiKey.isEmpty) return null;
    final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
      'latlng': '$lat,$lng',
      'key': mapsApiKey,
    });
    final resp = await http.get(uri);
    if (resp.statusCode != 200) return null;
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final status = (body['status'] as String?) ?? 'UNKNOWN';
    if (status != 'OK' && status != 'ZERO_RESULTS') return null;
    final results = (body['results'] as List?) ?? const [];
    if (results.isEmpty) return null;
    final top = results.first as Map<String, dynamic>;
    return {
      'formatted_address': ((top['formatted_address'] as String?) ?? ''),
      'place_id': ((top['place_id'] as String?) ?? ''),
    };
  }

  void _showLocationPromptBanner(
    String message, {
    bool openLocationSettings = false,
  }) {
    if (!mounted || _locationPromptShown) return;
    _locationPromptShown = true;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Settings',
          onPressed: () async {
            if (openLocationSettings) {
              await Geolocator.openLocationSettings();
            } else {
              await Geolocator.openAppSettings();
            }
          },
        ),
      ),
    );
  }

  // AI Description Generation
  void _generateAIDescription() async {
    final ai = ref.read(aiPostAnalysisProvider);
    if (widget.isTask &&
        _aiFlowEnabled &&
        ai.phase == AiAnalysisPhase.succeeded &&
        ai.data != null) {
      await _animateAiAutofill(ai.data!);
      return;
    }

    // No AI data available — nothing to auto-fill.
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI analysis data not available. Fill manually.'),
        ),
      );
    }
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

    if (isDescriptionFirst && widget.isTask && _aiFlowEnabled) {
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
    }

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
            widget.isTask ? 'New Job Post' : 'New Post',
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
                    if (isDescriptionFirst && widget.isTask && _aiFlowEnabled)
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
                                      'AI is preparing suggestions for this job post.'),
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
                              width: 140,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: AspectRatio(
                                aspectRatio: 9 / 16,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        // Thumbnail: selected cover first, then preview (description-first)
                                        if (widget.metadata?.thumbnailFile !=
                                            null)
                                          Image.file(
                                            widget.metadata!.thumbnailFile!,
                                            fit: BoxFit.contain,
                                          )
                                        else if (isDescriptionFirst &&
                                            draft.selectedThumbnailFile !=
                                                null &&
                                            draft.selectedThumbnailFile!
                                                .existsSync())
                                          Image.file(
                                            draft.selectedThumbnailFile!,
                                            fit: BoxFit.contain,
                                          )
                                        else if (isDescriptionFirst &&
                                            draft.previewThumbnailFile !=
                                                null &&
                                            draft.previewThumbnailFile!
                                                .existsSync())
                                          Image.file(
                                            draft.previewThumbnailFile!,
                                            fit: BoxFit.contain,
                                          )
                                        else if (widget.video != null &&
                                            widget
                                                .video!
                                                .thumbnailUrl
                                                .isNotEmpty)
                                          VihiImage(
                                            url: widget.video!.thumbnailUrl,
                                            fit: BoxFit.contain,
                                          )
                                        else if (widget.asset != null)
                                          AssetEntityImage(
                                            widget.asset!,
                                            fit: BoxFit.contain,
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
                                                  mainAxisSize:
                                                      MainAxisSize.min,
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
                                                size: 64,
                                              ),
                                            ),
                                          ),

                                        // "AI analysed" Badge (top-left)
                                        Positioned(
                                          top: 16,
                                          left: 16,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                colors: [
                                                  Color(0xFFF44336),
                                                  Color(0xFF2196F3),
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: const Text(
                                              'AI analysed',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),

                                        // "EDIT" Button (bottom-left)
                                        Positioned(
                                          bottom: 16,
                                          left: 16,
                                          child: GestureDetector(
                                            onTap: _editVideoWithConfirmation,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 24,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF16D34),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: const Text(
                                                'EDIT',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 1.0,
                                                ),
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
                      VihiTextField(
                        controller: _titleController,
                        enabled: !isUploading,
                        decoration: VihiInputDecorations.standard(
                          context,
                          hintText: 'Job title',
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Description with pencil icon
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Description Field
                        CompositedTransformTarget(
                          link: _layerLink,
                          child: VihiTextField(
                            controller: _descriptionController,
                            focusNode: _descriptionFocusNode,
                            maxLines: 4,
                            enabled: !isUploading,
                            decoration: VihiInputDecorations.standard(
                              context,
                              labelText: widget.isTask
                                  ? 'Description'
                                  : 'Description',
                              hintText: 'Description',
                              alignLabelWithHint: true,
                            ),
                          ),
                        ),

                        // AI Generation Pill (top-right)
                        Positioned(
                          top: -20,
                          right: 0,
                          child: GestureDetector(
                            onTap: _generateAIDescription,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF44336),
                                    Color(0xFF673AB7),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _isGeneratingDescription
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                      : const Text(
                                          'Generating description',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Iconsax.edit_copy,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Location
                    VihiTextField(
                      controller: _locationController,
                      readOnly: true,
                      enabled: !isUploading,
                      onTap: _pickLocation,
                      decoration: VihiInputDecorations.standard(
                        context,
                        hintText: 'Add location',
                        suffixIcon: const Icon(Iconsax.location_copy),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Estimated Amount (Only for Job Posts)
                    if (widget.isTask) ...[
                      VihiTextField(
                        controller: _estimatedAmountController,
                        enabled: !isUploading,
                        keyboardType: TextInputType.number,
                        decoration: VihiInputDecorations.standard(
                          context,
                          hintText: 'Estimated amount',
                        ),
                      ),

                      const SizedBox(height: 16),

                      VihiTextField(
                        controller: _currencyController,
                        enabled: !isUploading,
                        decoration: VihiInputDecorations.standard(
                          context,
                          hintText: 'Currency (e.g. INR)',
                        ),
                      ),

                      const SizedBox(height: 16),

                      VihiTextField(
                        controller: _tagsController,
                        enabled: !isUploading,
                        decoration: VihiInputDecorations.standard(
                          context,
                          hintText: 'Tags (comma separated)',
                        ),
                      ),

                      const SizedBox(height: 16),

                      VihiTextField(
                        controller: _estimatedDurationController,
                        enabled: !isUploading,
                        decoration: VihiInputDecorations.standard(
                          context,
                          hintText: 'Estimated duration',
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
                            icon: Iconsax.danger_copy,
                            value: 'urgent',
                            color: const Color(0xFFFF4444),
                            isSelected: _selectedUrgency == 'urgent',
                            onTap: () {
                              _markEdited('urgency');
                              setState(() => _selectedUrgency = 'urgent');
                            },
                          ),
                          const SizedBox(width: 12),
                          UrgencyButton(
                            label: 'High Priority',
                            icon: Iconsax.electricity_copy,
                            value: 'high_priority',
                            color: const Color(0xFF00BCD4),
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
                            label: 'Custom',
                            icon: Iconsax.edit_2_copy,
                            value: 'custom',
                            color: AppColors.primary,
                            isSelected: _selectedUrgency == 'custom',
                            onTap: () {
                              _markEdited('urgency');
                              setState(() => _selectedUrgency = 'custom');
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
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 12,
                bottom: 12 + MediaQuery.of(context).padding.bottom,
              ),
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
                        height: 56,
                        child: TextButton(
                          onPressed: isUploading ? null : () => context.pop(),
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFFFF5F0),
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
                        height: 56,
                        child: ElevatedButton(
                          onPressed: isUploading || isExporting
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
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    )
                                  : const Text(
                                      'Post',
                                      style: TextStyle(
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
      extra: {
        'asset': widget.asset!,
        'isTask': widget.isTask,
        'fromDescription': true,
      },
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
      ).showSnackBar(const SnackBar(content: Text('Please add a job title.')));
      return;
    }

    // Extract hashtags locally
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
    final allTags = {...hashtags, ...manualTags}.toList(growable: false);

    final export = ref.read(videoExportProvider);
    final fileToUpload = export.processedFile ?? widget.metadata?.processedFile;
    if (fileToUpload == null || export.isExporting) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Exporting video… please wait')),
      );
      return;
    }

    // Description-first: use draft cover (selected or auto preview). Submit step: metadata thumbnail.
    final draft = ref.read(createPostDraftProvider);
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

    final latitude = _selectedLocation?.latitude;
    final longitude = _selectedLocation?.longitude;
    final locationName = _selectedLocation?.placeName;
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
          urgency: widget.isTask ? _selectedUrgency : null,
          estimatedDuration: widget.isTask
              ? _estimatedDurationController.text.trim()
              : null,
          isJob: widget.isTask,
        );

    // Navigate to feed immediately
    if (mounted) {
      context.go(AppRoutes.feed);
    }
  }
}
