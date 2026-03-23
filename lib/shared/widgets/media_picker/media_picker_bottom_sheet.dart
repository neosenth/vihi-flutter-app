import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_routes.dart';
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

class _MediaPickerBottomSheetState extends State<MediaPickerBottomSheet> {
  List<AssetEntity> _assets = [];
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _selectedAlbum;
  final List<AssetEntity> _selectedAssets = [];
  final TextEditingController _captionController = TextEditingController();
  bool _isHd = false;
  bool _isPhotoSelected = true;
  bool _isViewingAlbumContent = false;
  bool _hasPermission = false;
  bool _isLoading = true;
  bool _isConverting = false;

  MediaPickerConfig get _config => widget.config;

  @override
  void initState() {
    super.initState();
    _requestAssets();
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _requestAssets() async {
    final ps = await PhotoManager.requestPermissionExtend();
    if (!mounted) return;

    if (ps.isAuth || ps.hasAccess) {
      if (mounted) setState(() => _hasPermission = true);
      _fetchAssets();
    } else {
      if (mounted) {
        setState(() {
          _hasPermission = false;
          _isLoading = false;
        });
      }
    }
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
      } else if (_selectedAssets.length < max) {
        if (max == 1) {
          _selectedAssets.clear();
        }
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

    final result = await context.push(
      AppRoutes.camera,
      extra: {
        'fromMediaPicker': true,
        'pickerRequestType': _config.effectiveRequestType,
      },
    );
    if (!mounted) return;
    if (result is Map) {
      final list = result['files'] as List?;
      if (list != null) {
        final files = list.cast<XFile>();
        final caption =
            result['caption'] as String? ??
            (result['captions'] as List?)?.cast<String>().firstOrNull ??
            '';
        final vThumbs = result['videoThumbnails'] as Map<int, String>?;
        if (files.isNotEmpty) {
          widget.onResult(
            MediaPickerResult(
              files: files,
              caption: caption,
              isHd: _isHd,
              videoThumbnails: vThumbs,
            ),
          );
        }
      }
    } else if (result is List<XFile> && result.isNotEmpty) {
      // Camera returned List<XFile> (e.g. user closed media preview with X).
      // These are newly captured files not in gallery - sync would clear them.
      // Return them to the caller instead.
      widget.onResult(MediaPickerResult(files: result));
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
      widget.onResult(
        MediaPickerResult(
          files: xFiles,
          caption: _captionController.text,
          isHd: _isHd,
        ),
      );
      return;
    }

    final onPreview = _config.onNavigateToPreview;
    if (onPreview != null) {
      final r = await onPreview(xFiles);
      if (r != null && mounted) {
        widget.onResult(
          MediaPickerResult(
            files: r.files,
            caption: r.caption,
            isHd: _isHd,
            captions: r.captions,
            videoThumbnails: r.videoThumbnails,
          ),
        );
      }
    } else {
      widget.onResult(
        MediaPickerResult(
          files: xFiles,
          caption: _captionController.text,
          isHd: _isHd,
        ),
      );
    }
  }

  Future<void> _onSendTapped() async {
    if (_isConverting) return;
    setState(() => _isConverting = true);
    try {
      final files = await Future.wait(_selectedAssets.map((a) => a.file));
      final xFiles = files.whereType<File>().map((f) => XFile(f.path)).toList();
      if (mounted && xFiles.isNotEmpty) {
        widget.onResult(
          MediaPickerResult(
            files: xFiles,
            caption: _captionController.text,
            isHd: _isHd,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isConverting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildContent()),
            if (_selectedAssets.isNotEmpty) _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
                  ? const Row(
                      children: [
                        Icon(
                          Icons.arrow_back_ios,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                        Text(
                          'Back',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildToggleButton('Photos', _isPhotoSelected, () {
                  setState(() {
                    _isPhotoSelected = true;
                    _isViewingAlbumContent = false;
                  });
                  if (_albums.isNotEmpty) _switchAlbum(_albums[0]);
                }),
                _buildToggleButton('Albums', !_isPhotoSelected, () {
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
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'HD',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: _isHd
                                ? AppColors.primary
                                : AppColors.textPrimary,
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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_hasPermission) {
      return const Center(child: Text('Permission denied'));
    }
    if (_isPhotoSelected || _isViewingAlbumContent) {
      return CustomScrollView(
        slivers: [
          if (_isPhotoSelected && _config.showCameraTile) _buildHeroRow(),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
                childAspectRatio: 1.0,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final showHero = _isPhotoSelected && _config.showCameraTile;
                  final assetIndex = showHero ? index + 4 : index;
                  if (assetIndex < _assets.length) {
                    return _buildPhotoTile(_assets[assetIndex]);
                  }
                  return null;
                },
                childCount: (_isPhotoSelected && _config.showCameraTile)
                    ? (_assets.length > 4 ? _assets.length - 4 : 0)
                    : _assets.length,
              ),
            ),
          ),
        ],
      );
    }
    if (_albums.isEmpty) {
      return const Center(child: Text('No albums found'));
    }
    return Container(
      margin: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        itemCount: _albums.length,
        padding: EdgeInsets.zero,
        separatorBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(left: 88),
          child: Divider(height: 1, color: Colors.grey[200]),
        ),
        itemBuilder: (context, index) {
          final album = _albums[index];
          return InkWell(
            onTap: () => _switchAlbum(album),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey[100],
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
                        return const Icon(
                          Icons.image_outlined,
                          color: Colors.grey,
                          size: 28,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      album.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroRow() {
    return SliverPadding(
      padding: const EdgeInsets.all(2),
      sliver: SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = (constraints.maxWidth - 4) / 3;
              final tileHeight = tileWidth;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: _onCameraTileTapped,
                    child: Container(
                      width: tileWidth,
                      height: tileHeight * 2 + 2,
                      color: const Color(0xFF4A4A4A),
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(
                              Iconsax.camera_copy,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Icon(
                              Iconsax.record_circle_copy,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Column(
                    children: [
                      if (_assets.isNotEmpty)
                        SizedBox(
                          width: tileWidth,
                          height: tileHeight,
                          child: _buildPhotoTile(_assets[0]),
                        ),
                      if (_assets.length > 2) ...[
                        const SizedBox(height: 2),
                        SizedBox(
                          width: tileWidth,
                          height: tileHeight,
                          child: _buildPhotoTile(_assets[2]),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(width: 2),
                  Column(
                    children: [
                      if (_assets.length > 1)
                        SizedBox(
                          width: tileWidth,
                          height: tileHeight,
                          child: _buildPhotoTile(_assets[1]),
                        ),
                      if (_assets.length > 3) ...[
                        const SizedBox(height: 2),
                        SizedBox(
                          width: tileWidth,
                          height: tileHeight,
                          child: _buildPhotoTile(_assets[3]),
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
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
                    border: Border.all(color: AppColors.border),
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
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            if (_config.showCaption)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    controller: _captionController,
                    decoration: const InputDecoration(
                      hintText: 'Add a caption...',
                      hintStyle: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: Text(
                  _config.effectiveMaxSelection == 1
                      ? '1 selected'
                      : '${_selectedAssets.length} selected',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            const SizedBox(width: AppSpacing.md),
            GestureDetector(
              onTap: _onSendTapped,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
                child: _isConverting
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        _config.effectiveMaxSelection == 1
                            ? Icons.check
                            : Iconsax.send_1_copy,
                        color: Colors.white,
                        size: 24,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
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
            color: isSelected ? AppColors.textPrimary : AppColors.textTertiary,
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
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: isSelected
                  ? Center(
                      child: Text(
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
    return Container(color: Colors.grey[200]);
  }
}
