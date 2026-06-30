import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../app.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/theme/vihi_colors.dart';
import '../skeletons.dart';
import 'camera_capture_result.dart';
import 'limited_photo_access_banner.dart';
import '../vihi_button.dart';
import '../vihi_pressable.dart';
import 'media_picker_config.dart';
import 'media_picker_result.dart';

/// Reusable media picker bottom sheet. Use [show] to display.
class MediaPickerBottomSheet extends StatefulWidget {
  const MediaPickerBottomSheet({
    super.key,
    required this.config,
    required this.onResult,
    required this.onCancel,
  });

  final MediaPickerConfig config;
  final void Function(MediaPickerResult) onResult;
  final VoidCallback onCancel;

  /// Shows the media picker and returns the result, or null if dismissed.
  static Future<MediaPickerResult?> show(
    BuildContext context, {
    required MediaPickerConfig config,
    bool useRootNavigator = true,
  }) async {
    return showModalBottomSheet<MediaPickerResult?>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: useRootNavigator,
      enableDrag: config.enableDrag,
      backgroundColor: Colors.transparent,
      builder: (context) => MediaPickerBottomSheet(
        config: config,
        onResult: (r) => Navigator.of(context).pop(r),
        onCancel: () => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  State<MediaPickerBottomSheet> createState() => _MediaPickerBottomSheetState();
}

class _MediaPickerBottomSheetState extends State<MediaPickerBottomSheet>
    with WidgetsBindingObserver {
  List<AssetEntity> _assets = [];
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _selectedAlbum;
  final List<AssetEntity> _selectedAssets = [];
  bool _isHd = false;
  bool _isPhotoSelected = true;
  bool _isViewingAlbumContent = false;
  bool _hasPermission = false;
  bool _didRequestPermission = false;
  bool _autoRequestedPermission = false;
  bool _isRequestingPermission = false;
  bool _awaitingSettingsPermissionRefresh = false;
  bool _isLoading = true;
  bool _isConverting = false;
  PermissionAccessStatus _permissionStatus = PermissionAccessStatus.denied;

  MediaPickerConfig get _config => widget.config;
  bool get _isSingleSelection => _config.effectiveMaxSelection == 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPermissionState();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      unawaited(_reloadPermissionAfterResume());
    }
  }

  bool get _hasLimitedMediaAccess =>
      _permissionStatus == PermissionAccessStatus.limited;

  Future<void> _loadPermissionState() async {
    final status = await PermissionService.getStatus(AppPermissionKind.photos);
    if (!mounted) return;
    final shouldAutoRequest =
        !status.hasAccess &&
        !status.isBlocked &&
        !_autoRequestedPermission &&
        !_isRequestingPermission &&
        !PermissionService.isRequestInFlight;

    setState(() {
      _permissionStatus = status;
      _hasPermission = status.hasAccess;
      _isLoading = status.hasAccess || shouldAutoRequest;
      if (!status.hasAccess) {
        _assets = [];
        _albums = [];
        _selectedAlbum = null;
      }
    });

    if (status.hasAccess) {
      await _fetchAssets();
      return;
    }

    if (shouldAutoRequest) {
      _autoRequestedPermission = true;
      await _requestPhotoAccess(auto: true);
    }
  }

  Future<void> _requestPhotoAccess({bool auto = false}) async {
    if (_isRequestingPermission) return;
    if (_permissionStatus.isBlocked && !auto) {
      setState(() => _didRequestPermission = true);
      _awaitingSettingsPermissionRefresh = true;
      await PermissionService.openSettings();
      if (!mounted) return;
      await _loadPermissionState();
      return;
    }

    setState(() {
      _didRequestPermission = true;
      _isRequestingPermission = true;
      if (auto) {
        _isLoading = true;
      }
    });
    final outcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.photos,
      deniedRationale: null,
    );
    if (!mounted) return;
    setState(() => _isRequestingPermission = false);
    if (outcome == PermissionRequestOutcome.granted ||
        outcome == PermissionRequestOutcome.openedSettings ||
        outcome == PermissionRequestOutcome.blocked ||
        outcome == PermissionRequestOutcome.denied) {
      await _loadPermissionState();
      return;
    }
    setState(() => _isLoading = false);
  }

  Future<void> _reloadPermissionAfterResume() async {
    await _loadPermissionState();
    if (!_awaitingSettingsPermissionRefresh || !mounted) return;
    _awaitingSettingsPermissionRefresh = false;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    await _loadPermissionState();
  }

  Future<void> _reloadMediaAfterPermissionChange() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _assets = [];
      _albums = [];
      _selectedAlbum = null;
      _isViewingAlbumContent = false;
    });
    await _loadPermissionState();
  }

  Future<void> _addMoreLimitedMedia() async {
    await PermissionService.presentLimitedPhotoLibrary(
      type: _config.effectiveRequestType,
    );
    if (!mounted) return;
    await _reloadMediaAfterPermissionChange();
  }

  Future<void> _fetchAssets() async {
    if (mounted) setState(() => _isLoading = true);
    final paths = await PhotoManager.getAssetPathList(
      type: _config.effectiveRequestType,
      filterOption: FilterOptionGroup(
        orders: [
          const OrderOption(type: OrderOptionType.createDate, asc: false),
        ],
      ),
    );

    if (paths.isNotEmpty && mounted) {
      _albums = paths;
      _selectedAlbum ??= paths[0];

      final assets = await _selectedAlbum!.getAssetListPaged(page: 0, size: 80);
      if (mounted) {
        setState(() {
          _assets = assets;
          _isLoading = false;
          if (_config.initialSelectedPaths.isNotEmpty) {
            for (final asset in assets) {
              asset.file.then((f) {
                if (f != null &&
                    _config.initialSelectedPaths.contains(f.path) &&
                    mounted) {
                  setState(() {
                    if (!_selectedAssets.contains(asset)) {
                      _selectedAssets.add(asset);
                    }
                  });
                }
              });
            }
          }
        });
      }
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _switchAlbum(AssetPathEntity album) async {
    setState(() {
      _isLoading = true;
      _selectedAlbum = album;
      if (!_isPhotoSelected) _isViewingAlbumContent = true;
    });

    final assets = await album.getAssetListPaged(page: 0, size: 80);
    if (mounted) {
      setState(() {
        _assets = assets;
        _isLoading = false;
      });
    }
  }

  void _toggleSelection(AssetEntity asset) {
    final max = _config.effectiveMaxSelection;
    setState(() {
      if (_selectedAssets.contains(asset)) {
        _selectedAssets.remove(asset);
      } else if (_isSingleSelection) {
        _selectedAssets
          ..clear()
          ..add(asset);
      } else if (_selectedAssets.length < max) {
        _selectedAssets.add(asset);
      }
    });
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _onCameraTileTapped() async {
    if (_config.onNavigateToCamera != null) {
      final files = await _config.onNavigateToCamera!();
      if (files != null && files.isNotEmpty && mounted) {
        widget.onResult(MediaPickerResult(files: files));
      }
      return;
    }

    final cameraOutcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.camera,
      deniedRationale: PermissionService.defaultDeniedRationale(
        context,
        AppPermissionKind.camera,
      ),
    );
    if (!mounted || cameraOutcome != PermissionRequestOutcome.granted) {
      return;
    }

    final result = await context.push<CameraCaptureResult>(
      AppRoutes.camera,
      extra: {
        'fromMediaPicker': true,
        'pickerRequestType': _config.effectiveRequestType,
        'mediaFlow': _config.flow,
      },
    );
    if (!mounted) return;
    if (result != null && result.files.isNotEmpty) {
      widget.onResult(
        MediaPickerResult(
          files: result.files,
          isHd: _isHd,
          captions: result.captions,
          videoThumbnails: result.videoThumbnails,
        ),
      );
    }
  }

  Future<void> _onEditTapped() async {
    final xFiles = <XFile>[];
    final files = await Future.wait(_selectedAssets.map((a) => a.file));
    for (final f in files) {
      if (f != null) xFiles.add(XFile(f.path));
    }
    if (xFiles.isEmpty || !context.mounted) return;

    if (_config.skipPreview) {
      widget.onResult(MediaPickerResult(files: xFiles, isHd: _isHd));
      return;
    }

    final onPreview = _config.onNavigateToPreview;
    if (onPreview != null) {
      final r = await onPreview(xFiles);
      if (r != null && mounted) {
        widget.onResult(
          MediaPickerResult(
            files: r.files,
            isHd: _isHd,
            captions: r.captions,
            videoThumbnails: r.videoThumbnails,
          ),
        );
      }
    } else {
      widget.onResult(MediaPickerResult(files: xFiles, isHd: _isHd));
    }
  }

  Future<void> _onSendTapped() async {
    if (_isConverting) return;
    setState(() => _isConverting = true);
    try {
      final files = await Future.wait(_selectedAssets.map((a) => a.file));
      final xFiles = files.whereType<File>().map((f) => XFile(f.path)).toList();
      if (mounted && xFiles.isNotEmpty) {
        if (_config.requiresPreview) {
          final onPreview = _config.onNavigateToPreview;
          if (onPreview != null) {
            final previewResult = await onPreview(xFiles);
            if (previewResult != null && mounted) {
              widget.onResult(
                MediaPickerResult(
                  files: previewResult.files,
                  isHd: _isHd,
                  captions: previewResult.captions,
                  videoThumbnails: previewResult.videoThumbnails,
                ),
              );
            }
          } else {
            widget.onResult(MediaPickerResult(files: xFiles, isHd: _isHd));
          }
          return;
        }
        widget.onResult(MediaPickerResult(files: xFiles, isHd: _isHd));
      }
    } finally {
      if (mounted) setState(() => _isConverting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              _buildHeader(),
              if (_hasLimitedMediaAccess)
                LimitedPhotoAccessBanner(
                  margin: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  onAddMore: _addMoreLimitedMedia,
                ),
              Expanded(child: _buildContent()),
              if (_selectedAssets.isNotEmpty) _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final l10n = context.l10n;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: GestureDetector(
              onTap: _isViewingAlbumContent
                  ? () => setState(() => _isViewingAlbumContent = false)
                  : widget.onCancel,
              child: _isViewingAlbumContent
                  ? Row(
                      children: [
                        Icon(
                          Icons.arrow_back_ios,
                          size: 16,
                          color: colors.textPrimary,
                        ),
                        Text(
                          l10n.back,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      l10n.cancel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                    ),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildToggleButton(l10n.photosTab, _isPhotoSelected, () {
                  setState(() {
                    _isPhotoSelected = true;
                    _isViewingAlbumContent = false;
                  });
                  if (_albums.isNotEmpty) _switchAlbum(_albums[0]);
                }),
                _buildToggleButton(l10n.albumsTab, !_isPhotoSelected, () {
                  setState(() {
                    _isPhotoSelected = false;
                    _isViewingAlbumContent = false;
                  });
                }),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 60,
            child: _config.showHdToggle
                ? Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => setState(() => _isHd = !_isHd),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _isHd
                                ? colors.primary
                                : colors.textPrimary,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          context.l10n.mediaPickerHdLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: _isHd
                                ? colors.primary
                                : colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final colors = context.colors;
    if (_isLoading) {
      return const VihiSkeletonVideoGrid(
        itemCount: 12,
        spacing: 2,
        padding: EdgeInsets.symmetric(horizontal: 2),
        aspectRatio: 1,
      );
    }
    if (!_hasPermission) {
      return _buildPermissionState();
    }
    if (_isPhotoSelected || _isViewingAlbumContent) {
      final showCameraTile = _isPhotoSelected && _config.showCameraTile;
      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
                childAspectRatio: 1.0,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                if (showCameraTile && index == 0) {
                  return _buildCameraTile();
                }
                final assetIndex = index - (showCameraTile ? 1 : 0);
                if (assetIndex >= 0 && assetIndex < _assets.length) {
                  return _buildPhotoTile(_assets[assetIndex]);
                }
                return null;
              }, childCount: _assets.length + (showCameraTile ? 1 : 0)),
            ),
          ),
        ],
      );
    }
    if (_albums.isEmpty) {
      return Center(
        child: Text(
          context.l10n.mediaPickerNoAlbumsFound,
          style: context.appTypography.bodyMedium.copyWith(
            color: colors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        itemCount: _albums.length,
        padding: EdgeInsets.zero,
        separatorBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(left: 88),
          child: Divider(height: 1, color: colors.line),
        ),
        itemBuilder: (context, index) {
          final album = _albums[index];
          return VihiPressable(
            onTap: () => _switchAlbum(album),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: colors.surface2,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: FutureBuilder<Uint8List?>(
                    future: album
                        .getAssetListPaged(page: 0, size: 1)
                        .then(
                          (a) => a.isNotEmpty
                              ? a.first.thumbnailDataWithSize(
                                  const ThumbnailSize.square(120),
                                )
                              : null,
                        ),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.done &&
                          snap.data != null) {
                        return Image.memory(snap.data!, fit: BoxFit.cover);
                      }
                      return Icon(
                        Icons.image_outlined,
                        color: colors.muted,
                        size: 28,
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    album.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: colors.textTertiary, size: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPermissionState() {
    final l10n = context.l10n;
    final colors = context.colors;
    final primaryLabel = _permissionStatus.isBlocked
        ? l10n.openSettings
        : l10n.continueButton;
    final message = _permissionStatus.isBlocked
        ? l10n.mediaPickerPermissionBlockedMessage
        : l10n.mediaPickerPermissionMessage;
    final showCameraShortcut =
        _config.showCameraTile &&
        (_permissionStatus.isBlocked || _didRequestPermission);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.gallery_copy,
                color: colors.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.photoLibraryAccess,
              textAlign: TextAlign.center,
              style: context.appTypography.h6.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.appTypography.bodyMedium.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            VihiButton(
              text: primaryLabel,
              onPressed: _isRequestingPermission
                  ? null
                  : () => _requestPhotoAccess(),
            ),
            if (showCameraShortcut) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: _onCameraTileTapped,
                child: Text(
                  l10n.useCamera,
                  style: context.appTypography.buttonMedium.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCameraTile() {
    return GestureDetector(
      onTap: _onCameraTileTapped,
      child: Container(
        color: const Color(0xFF4A4A4A),
        child: const Center(
          child: Icon(Iconsax.camera_copy, color: Colors.white, size: 32),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.only(right: AppSpacing.sm),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: _AssetThumbnail(
                  _selectedAssets.first,
                  thumbnailSize: const ThumbnailSize.square(100),
                  fit: BoxFit.cover,
                ),
              ),
              if (_config.showPreviewButton)
                Positioned.fill(
                  child: Center(
                    child: GestureDetector(
                      onTap: _onEditTapped,
                      child: const Icon(
                        Iconsax.edit_2_copy,
                        size: 20,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          if (_isSingleSelection)
            const Spacer()
          else
            Expanded(
              child: Text(
                context.l10n.mediaPickerSelectedCount(_selectedAssets.length),
                style: TextStyle(
                  fontSize: 14,
                  color: colors.textSecondary,
                ),
              ),
            ),
          const SizedBox(width: AppSpacing.md),
          GestureDetector(
            onTap: _onSendTapped,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primary,
              ),
              child: _isConverting
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        color: colors.iconOnPrimary,
                        strokeWidth: 2,
                      ),
                    )
                  : Icon(
                      _isSingleSelection ? Icons.check : Iconsax.send_1_copy,
                      color: colors.iconOnPrimary,
                      size: 24,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String label, bool isSelected, VoidCallback onTap) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? colors.textPrimary : colors.textTertiary,
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoTile(AssetEntity asset) {
    final isSelected = _selectedAssets.contains(asset);
    final idx = _selectedAssets.indexOf(asset);

    return GestureDetector(
      onTap: () => _toggleSelection(asset),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _AssetThumbnail(
            asset,
            thumbnailSize: const ThumbnailSize.square(200),
            fit: BoxFit.cover,
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? context.colors.primary : Colors.transparent,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: isSelected
                  ? Center(
                      child: _isSingleSelection
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            )
                          : Text(
                              '${idx + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    )
                  : null,
            ),
          ),
          if (asset.type == AssetType.video)
            Positioned(
              bottom: 8,
              left: 8,
              child: Text(
                _formatDuration(asset.duration),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AssetThumbnail extends StatefulWidget {
  final AssetEntity asset;
  final ThumbnailSize? thumbnailSize;
  final BoxFit fit;

  const _AssetThumbnail(
    this.asset, {
    this.thumbnailSize,
    this.fit = BoxFit.cover,
  });

  @override
  State<_AssetThumbnail> createState() => _AssetThumbnailState();
}

class _AssetThumbnailState extends State<_AssetThumbnail> {
  Uint8List? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_AssetThumbnail old) {
    super.didUpdateWidget(old);
    if (old.asset != widget.asset) _load();
  }

  Future<void> _load() async {
    final data = await widget.asset.thumbnailDataWithSize(
      widget.thumbnailSize ?? const ThumbnailSize.square(200),
    );
    if (mounted) setState(() => _data = data);
  }

  @override
  Widget build(BuildContext context) {
    if (_data != null) {
      return Image.memory(_data!, fit: widget.fit, gaplessPlayback: true);
    }
    return Container(color: context.colors.shimmer);
  }
}
