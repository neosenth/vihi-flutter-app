import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../video_editor/domain/video_editor_composition.dart';
import '../../domain/entities/post_location.dart';
import '../../domain/entities/create_post_flow.dart';
import 'video_export_provider.dart';

class CreatePostDraftState {
  final String draftId;
  final AssetEntity? asset;
  final PostFlowKind flowKind;

  // Details (persist across screens + edit again)
  final String descriptionText;
  final String
  locationText; // Display-only; keep in sync with [location] if set.
  final PostLocation? location;

  // Media outputs
  final File? selectedThumbnailFile;

  /// Preview thumbnail for description screen (one frame from edited source).
  /// Regenerated each time user goes to description (e.g. after back from editor).
  final File? previewThumbnailFile;

  /// Thumbnails from composition (video + overlay) for cover selection / description.
  final List<File>? compositionThumbnails;

  /// Editor composition snapshot; stored so subsequent screens can trigger
  /// exports (AI preview, 1080p final) without the editor being alive.
  final VideoEditorComposition? composition;

  /// Overlay PNG rasterised from text/sticker layers at export time.
  final String? overlayPngPath;

  /// Completed pre-analysis metadata used later by text/audio localization.
  final String analysisJobId;
  final String audioLocaleHint;
  final double audioLocaleConfidence;
  final bool audioSpeechPresent;
  final bool audioIsMixedLanguage;
  final List<String> audioLocaleAlternatives;

  // Temp files we created during the draft lifecycle (best-effort cleanup).
  final List<String> tempFilePaths;

  const CreatePostDraftState({
    required this.draftId,
    this.asset,
    this.flowKind = PostFlowKind.normal,
    this.descriptionText = '',
    this.locationText = '',
    this.location,
    this.selectedThumbnailFile,
    this.previewThumbnailFile,
    this.compositionThumbnails,
    this.composition,
    this.overlayPngPath,
    this.analysisJobId = '',
    this.audioLocaleHint = '',
    this.audioLocaleConfidence = 0,
    this.audioSpeechPresent = false,
    this.audioIsMixedLanguage = false,
    this.audioLocaleAlternatives = const [],
    this.tempFilePaths = const [],
  });

  bool get isTask => flowKind.isGig;

  CreatePostDraftState copyWith({
    String? draftId,
    AssetEntity? asset,
    PostFlowKind? flowKind,
    String? descriptionText,
    String? locationText,
    PostLocation? location,
    bool clearLocation = false,
    File? selectedThumbnailFile,
    bool clearSelectedThumbnailFile = false,
    File? previewThumbnailFile,
    bool clearPreviewThumbnailFile = false,
    List<File>? compositionThumbnails,
    bool clearCompositionThumbnails = false,
    VideoEditorComposition? composition,
    bool clearComposition = false,
    String? overlayPngPath,
    bool clearOverlayPngPath = false,
    String? analysisJobId,
    String? audioLocaleHint,
    double? audioLocaleConfidence,
    bool? audioSpeechPresent,
    bool? audioIsMixedLanguage,
    List<String>? audioLocaleAlternatives,
    List<String>? tempFilePaths,
  }) {
    return CreatePostDraftState(
      draftId: draftId ?? this.draftId,
      asset: asset ?? this.asset,
      flowKind: flowKind ?? this.flowKind,
      descriptionText: descriptionText ?? this.descriptionText,
      locationText: locationText ?? this.locationText,
      location: clearLocation ? null : (location ?? this.location),
      selectedThumbnailFile: clearSelectedThumbnailFile
          ? null
          : (selectedThumbnailFile ?? this.selectedThumbnailFile),
      previewThumbnailFile: clearPreviewThumbnailFile
          ? null
          : (previewThumbnailFile ?? this.previewThumbnailFile),
      compositionThumbnails: clearCompositionThumbnails
          ? null
          : (compositionThumbnails ?? this.compositionThumbnails),
      composition: clearComposition ? null : (composition ?? this.composition),
      overlayPngPath: clearOverlayPngPath
          ? null
          : (overlayPngPath ?? this.overlayPngPath),
      analysisJobId: analysisJobId ?? this.analysisJobId,
      audioLocaleHint: audioLocaleHint ?? this.audioLocaleHint,
      audioLocaleConfidence:
          audioLocaleConfidence ?? this.audioLocaleConfidence,
      audioSpeechPresent: audioSpeechPresent ?? this.audioSpeechPresent,
      audioIsMixedLanguage: audioIsMixedLanguage ?? this.audioIsMixedLanguage,
      audioLocaleAlternatives:
          audioLocaleAlternatives ?? this.audioLocaleAlternatives,
      tempFilePaths: tempFilePaths ?? this.tempFilePaths,
    );
  }
}

class CreatePostDraftNotifier extends Notifier<CreatePostDraftState> {
  @override
  CreatePostDraftState build() {
    // "draftId" is just a session identifier; doesn't need cryptographic strength.
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    return CreatePostDraftState(draftId: id);
  }

  void ensureDraft({
    required AssetEntity asset,
    required PostFlowKind flowKind,
  }) {
    final current = state.asset;
    if (current == null ||
        current.id != asset.id ||
        state.flowKind != flowKind) {
      // Starting a new draft or switching to a different asset: reset everything.
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      state = CreatePostDraftState(
        draftId: id,
        asset: asset,
        flowKind: flowKind,
      );
      return;
    }

    // Same draft: just ensure asset/flow are populated.
    state = state.copyWith(asset: asset, flowKind: flowKind);
  }

  void updateDetails({String? descriptionText, String? locationText}) {
    state = state.copyWith(
      descriptionText: descriptionText,
      locationText: locationText,
    );
  }

  void setLocation(PostLocation? location) {
    if (location == null) {
      state = state.copyWith(clearLocation: true, locationText: '');
      return;
    }
    state = state.copyWith(
      location: location,
      locationText: location.placeName,
    );
  }

  void registerTempFile(File file) {
    final path = file.path;
    if (path.isEmpty) return;
    if (state.tempFilePaths.contains(path)) return;
    state = state.copyWith(tempFilePaths: [...state.tempFilePaths, path]);
  }

  void setSelectedThumbnail(File file) {
    registerTempFile(file);
    state = state.copyWith(selectedThumbnailFile: file);
  }

  void clearSelectedThumbnail() {
    state = state.copyWith(clearSelectedThumbnailFile: true);
  }

  void setPreviewThumbnailFile(File file) {
    final path = file.path;
    if (path.isEmpty) return;
    final previousPath = state.previewThumbnailFile?.path;
    if (previousPath != null && previousPath != path) {
      try {
        final f = File(previousPath);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {}
    }
    registerTempFile(file);
    state = state.copyWith(previewThumbnailFile: file);
  }

  /// Sets thumbnails from composition (e.g. via getThumbnailsFromComposition) and first as preview.
  void setCompositionThumbnails(List<File> files) {
    if (files.isEmpty) return;
    for (final f in files) {
      registerTempFile(f);
    }
    state = state.copyWith(
      compositionThumbnails: files,
      previewThumbnailFile: files.first,
    );
  }

  /// Stores the editor composition and optional overlay so downstream screens
  /// can trigger exports (AI preview 480p, final 1080p) independently.
  void setComposition(
    VideoEditorComposition composition, {
    String? overlayPngPath,
  }) {
    state = state.copyWith(
      composition: composition,
      overlayPngPath: overlayPngPath,
      clearOverlayPngPath: overlayPngPath == null,
    );
  }

  void setAnalysisMetadata({
    required String analysisJobId,
    required String audioLocaleHint,
    required double audioLocaleConfidence,
    required bool audioSpeechPresent,
    required bool audioIsMixedLanguage,
    required List<String> audioLocaleAlternatives,
  }) {
    state = state.copyWith(
      analysisJobId: analysisJobId.trim(),
      audioLocaleHint: audioLocaleHint.trim(),
      audioLocaleConfidence: audioLocaleConfidence.clamp(0.0, 1.0).toDouble(),
      audioSpeechPresent: audioSpeechPresent,
      audioIsMixedLanguage: audioIsMixedLanguage,
      audioLocaleAlternatives: audioLocaleAlternatives
          .map((locale) => locale.trim())
          .where((locale) => locale.isNotEmpty)
          .toList(growable: false),
    );
  }

  Future<void> _deleteFileIfExists(String path) async {
    if (path.isEmpty) return;
    try {
      final f = File(path);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (_) {
      // Best-effort cleanup; ignore.
    }
  }

  Future<void> cleanupMediaOutputsButKeepDetails() async {
    // Delete current selected thumbnail file (if any).
    final thumbPath = state.selectedThumbnailFile?.path ?? '';
    if (thumbPath.isNotEmpty) {
      await _deleteFileIfExists(thumbPath);
    }

    // Delete preview thumbnail (description screen cover).
    final previewPath = state.previewThumbnailFile?.path ?? '';
    if (previewPath.isNotEmpty) {
      await _deleteFileIfExists(previewPath);
    }

    // Delete composition thumbnail files.
    final compositionPaths =
        state.compositionThumbnails
            ?.map((f) => f.path)
            .where((p) => p.isNotEmpty)
            .toList() ??
        [];
    for (final p in compositionPaths) {
      await _deleteFileIfExists(p);
    }

    // Delete overlay PNG (if any).
    final overlayPath = state.overlayPngPath ?? '';
    if (overlayPath.isNotEmpty) {
      await _deleteFileIfExists(overlayPath);
    }

    // Capture and delete exported video file (if any) before reset.
    final export = ref.read(videoExportProvider);
    final processedPath = export.processedFile?.path ?? '';
    if (processedPath.isNotEmpty) {
      await _deleteFileIfExists(processedPath);
    }

    // Delete AI preview file (if any) before reset.
    final aiPreviewPath = export.aiPreviewFile?.path ?? '';
    if (aiPreviewPath.isNotEmpty) {
      await _deleteFileIfExists(aiPreviewPath);
    }

    // Stop any running export immediately (abandon result; completion handler will delete temp file).
    ref.read(videoExportProvider.notifier).reset();

    // Clear thumbnail + preview + composition thumbnails + overlay; remove their paths from tempFilePaths.
    final toRemove = {
      thumbPath,
      previewPath,
      processedPath,
      aiPreviewPath,
      overlayPath,
      ...compositionPaths,
    };
    final kept = state.tempFilePaths
        .where((p) => p.isNotEmpty && !toRemove.contains(p))
        .toList();
    state = state.copyWith(
      clearSelectedThumbnailFile: true,
      clearPreviewThumbnailFile: true,
      clearCompositionThumbnails: true,
      clearOverlayPngPath: true,
      tempFilePaths: kept,
    );
  }

  /// Clears draft session after a successful upload so next post starts fresh.
  Future<void> softClearAfterUploadSuccess() async {
    // Delete current selected thumbnail file (if any).
    final thumbPath = state.selectedThumbnailFile?.path ?? '';
    if (thumbPath.isNotEmpty) {
      await _deleteFileIfExists(thumbPath);
    }

    // Delete preview thumbnail.
    final previewPath = state.previewThumbnailFile?.path ?? '';
    if (previewPath.isNotEmpty) {
      await _deleteFileIfExists(previewPath);
    }

    // Delete composition thumbnail files.
    final compositionPaths =
        state.compositionThumbnails
            ?.map((f) => f.path)
            .where((p) => p.isNotEmpty)
            .toList() ??
        [];
    for (final p in compositionPaths) {
      await _deleteFileIfExists(p);
    }

    // Delete overlay PNG (if any).
    final overlayPath = state.overlayPngPath ?? '';
    if (overlayPath.isNotEmpty) {
      await _deleteFileIfExists(overlayPath);
    }

    // Clean up any lingering AI preview or processed file before resetting export state.
    final export = ref.read(videoExportProvider);
    final aiPreviewPath = export.aiPreviewFile?.path ?? '';
    if (aiPreviewPath.isNotEmpty) {
      await _deleteFileIfExists(aiPreviewPath);
    }
    final processedPath = export.processedFile?.path ?? '';

    // Reset export state so next flow starts clean.
    ref.read(videoExportProvider.notifier).reset();

    if (processedPath.isNotEmpty) {
      await _deleteFileIfExists(processedPath);
    }

    // Delete remaining tracked temp files.
    for (final p in state.tempFilePaths) {
      if (p.isEmpty) continue;
      await _deleteFileIfExists(p);
    }

    // Start a new empty draft session.
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    state = CreatePostDraftState(draftId: id);
  }

  Future<void> discardDraftAndCleanupEverything() async {
    // Clean media outputs first (deletes processed file + selected thumb, resets export).
    await cleanupMediaOutputsButKeepDetails();

    // Delete any other temp files we tracked.
    for (final p in state.tempFilePaths) {
      await _deleteFileIfExists(p);
    }

    // Reset to initial empty draft.
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    state = CreatePostDraftState(draftId: id);
  }
}

final createPostDraftProvider =
    NotifierProvider<CreatePostDraftNotifier, CreatePostDraftState>(
      CreatePostDraftNotifier.new,
    );
