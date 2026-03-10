import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import 'package:image_picker/image_picker.dart';
import '../screens/media_preview_screen.dart';

class ChatMediaPicker extends StatefulWidget {
  final Function(
    List<dynamic> assets,
    String caption,
    bool isHd,
    List<String>? captions,
    Map<int, String>? videoThumbnails,
  )
  onSend;
  final VoidCallback onCancel;
  final bool skipPreview;

  const ChatMediaPicker({
    super.key,
    required this.onSend,
    required this.onCancel,
    this.skipPreview = false,
    this.initialSelectedPaths = const [],
    this.showCameraTile = true,
  });

  final List<String> initialSelectedPaths;
  final bool showCameraTile;

  @override
  State<ChatMediaPicker> createState() => _ChatMediaPickerState();
}

class _ChatMediaPickerState extends State<ChatMediaPicker> {
  // ... existing fields ...
  List<AssetEntity> _assets = [];
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _selectedAlbum;
  final List<AssetEntity> _selectedAssets = [];
  final TextEditingController _captionController = TextEditingController();
  final bool _isHd = false;
  bool _isPhotoSelected = true;
  bool _isViewingAlbumContent = false;
  bool _hasPermission = false;
  bool _isLoading = true;
  bool _isConverting = false;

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
    debugPrint('[ChatMediaPicker] _requestAssets started');
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    debugPrint('[ChatMediaPicker] Permission result: $ps');
    if (!mounted) return;

    if (ps.isAuth || ps.hasAccess) {
      if (mounted) setState(() => _hasPermission = true);
      _fetchAssets();
    } else {
      debugPrint('[ChatMediaPicker] Permission denied or limited');
      if (mounted) {
        setState(() {
          _hasPermission = false;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchAssets() async {
    debugPrint('[ChatMediaPicker] _fetchAssets started');
    if (mounted) setState(() => _isLoading = true);
    final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
      type: RequestType.common,
      filterOption: FilterOptionGroup(
        orders: [
          const OrderOption(type: OrderOptionType.createDate, asc: false),
        ],
      ),
    );

    debugPrint('[ChatMediaPicker] Found ${paths.length} paths');
    if (paths.isNotEmpty) {
      _albums = paths;
      _selectedAlbum ??= paths[0];

      final List<AssetEntity> assets = await _selectedAlbum!.getAssetListPaged(
        page: 0,
        size: 80,
      );
      debugPrint('[ChatMediaPicker] Fetched ${assets.length} assets');
      if (mounted) {
        setState(() {
          _assets = assets;
          _isLoading = false;

          // Pre-select assets if paths were provided
          if (widget.initialSelectedPaths.isNotEmpty) {
            for (final asset in assets) {
              asset.file.then((f) {
                if (f != null && widget.initialSelectedPaths.contains(f.path)) {
                  if (mounted) {
                    setState(() {
                      if (!_selectedAssets.contains(asset)) {
                        _selectedAssets.add(asset);
                      }
                    });
                  }
                }
              });
            }
          }
        });
      }
    } else {
      debugPrint('[ChatMediaPicker] No paths found');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _switchAlbum(AssetPathEntity album) async {
    setState(() {
      _isLoading = true;
      _selectedAlbum = album;
      if (!_isPhotoSelected) {
        _isViewingAlbumContent = true;
      }
    });

    final List<AssetEntity> assets = await album.getAssetListPaged(
      page: 0,
      size: 80,
    );

    if (mounted) {
      setState(() {
        _assets = assets;
        _isLoading = false;
      });
    }
  }

  void _toggleSelection(AssetEntity asset) {
    setState(() {
      if (_selectedAssets.contains(asset)) {
        _selectedAssets.remove(asset);
      } else {
        if (_selectedAssets.length < 30) {
          _selectedAssets.add(asset);
        }
      }
    });
  }

  String _formatDuration(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _syncSelectedAssetsWithFiles(List<XFile> updatedFiles) async {
    final paths = updatedFiles.map((f) => f.path).toSet();

    final List<AssetEntity> newSelected = [];
    final results = await Future.wait(
      _selectedAssets.map((asset) async {
        final file = await asset.file;
        return (asset, file?.path);
      }),
    );

    for (final result in results) {
      final asset = result.$1;
      final path = result.$2;
      if (path != null && paths.contains(path)) {
        newSelected.add(asset);
      }
    }

    if (mounted) {
      setState(() {
        _selectedAssets.clear();
        _selectedAssets.addAll(newSelected);
      });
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
            // Header
            Padding(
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
                          if (_albums.isNotEmpty) {
                            _switchAlbum(_albums[0]);
                          }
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
                  const SizedBox(width: 60),
                  /*
                  SizedBox(
                    width: 60,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => setState(() => _isHd = !_isHd),
                        // Note: The HD toggle currently only updates the UI state.
                        // Actual high-quality vs compressed logic is not yet implemented
                        // in the message sending process.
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
                    ),
                  ),
                  */
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : (!_hasPermission
                        ? const Center(child: Text('Permission denied'))
                        : (_isPhotoSelected || _isViewingAlbumContent)
                        ? CustomScrollView(
                            slivers: [
                              // Special Hero Row: 1x2 Camera Tile + 4 square Photo Tiles
                              if (_isPhotoSelected && widget.showCameraTile)
                                SliverPadding(
                                  padding: const EdgeInsets.all(2),
                                  sliver: SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      child: LayoutBuilder(
                                        builder: (context, constraints) {
                                          final double totalWidth =
                                              constraints.maxWidth;
                                          final double tileWidth =
                                              (totalWidth - 4) / 3;
                                          // Square tiles for the main grid
                                          final double tileHeight = tileWidth;

                                          return Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // 1x2 CAMERA TILE (Large Portrait)
                                              GestureDetector(
                                                onTap: () async {
                                                  final result = await context
                                                      .push(AppRoutes.camera);
                                                  if (result != null &&
                                                      mounted) {
                                                    if (result is Map) {
                                                      final files =
                                                          (result['files']
                                                                  as List)
                                                              .cast<XFile>();
                                                      final caption =
                                                          result['caption']
                                                              as String? ??
                                                          '';
                                                      widget.onSend(
                                                        files,
                                                        caption,
                                                        _isHd,
                                                        null,
                                                        result['videoThumbnails']
                                                            as Map<
                                                              int,
                                                              String
                                                            >?,
                                                      );
                                                    } else if (result
                                                        is List<XFile>) {
                                                      _syncSelectedAssetsWithFiles(
                                                        result,
                                                      );
                                                    }
                                                  }
                                                },
                                                child: Container(
                                                  width: tileWidth,
                                                  height: tileHeight * 2 + 2,
                                                  color: const Color(
                                                    0xFF4A4A4A,
                                                  ),
                                                  child: Stack(
                                                    children: [
                                                      Positioned(
                                                        top: 10,
                                                        right: 10,
                                                        child: Icon(
                                                          Iconsax
                                                              .record_circle_copy,
                                                          color: Colors.white,
                                                          size: 24,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 2),
                                              // Column 2
                                              Column(
                                                children: [
                                                  if (_assets.isNotEmpty)
                                                    SizedBox(
                                                      width: tileWidth,
                                                      height: tileHeight,
                                                      child: _buildPhotoTile(
                                                        _assets[0],
                                                      ),
                                                    ),
                                                  if (_assets.length > 2) ...[
                                                    const SizedBox(height: 2),
                                                    SizedBox(
                                                      width: tileWidth,
                                                      height: tileHeight,
                                                      child: _buildPhotoTile(
                                                        _assets[2],
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              const SizedBox(width: 2),
                                              // Column 3
                                              Column(
                                                children: [
                                                  if (_assets.length > 1)
                                                    SizedBox(
                                                      width: tileWidth,
                                                      height: tileHeight,
                                                      child: _buildPhotoTile(
                                                        _assets[1],
                                                      ),
                                                    ),
                                                  if (_assets.length > 3) ...[
                                                    const SizedBox(height: 2),
                                                    SizedBox(
                                                      width: tileWidth,
                                                      height: tileHeight,
                                                      child: _buildPhotoTile(
                                                        _assets[3],
                                                      ),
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
                                ),

                              // Remaining Grid (3 Columns, Square)
                              SliverPadding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 2,
                                        mainAxisSpacing: 2,
                                        childAspectRatio: 1.0, // Square
                                      ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final bool shouldShowHero =
                                          _isPhotoSelected &&
                                          widget.showCameraTile;
                                      final assetIndex = shouldShowHero
                                          ? index + 4
                                          : index;
                                      if (assetIndex < _assets.length) {
                                        return _buildPhotoTile(
                                          _assets[assetIndex],
                                        );
                                      }
                                      return null;
                                    },
                                    childCount:
                                        (_isPhotoSelected &&
                                            widget.showCameraTile)
                                        ? (_assets.length > 4
                                              ? _assets.length - 4
                                              : 0)
                                        : _assets.length,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : _albums.isEmpty
                        ? const Center(child: Text('No albums found'))
                        : Container(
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
                                child: Divider(
                                  height: 1,
                                  color: Colors.grey[200],
                                ),
                              ),
                              itemBuilder: (context, index) {
                                final album = _albums[index];
                                return InkWell(
                                  onTap: () => _switchAlbum(album),
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.md,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            color: Colors.grey[100],
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: FutureBuilder<Uint8List?>(
                                            future: album
                                                .getAssetListPaged(
                                                  page: 0,
                                                  size: 1,
                                                )
                                                .then(
                                                  (assets) => assets.isNotEmpty
                                                      ? assets.first
                                                            .thumbnailDataWithSize(
                                                              const ThumbnailSize.square(
                                                                120,
                                                              ),
                                                            )
                                                      : null,
                                                ),
                                            builder: (context, snapshot) {
                                              if (snapshot.connectionState ==
                                                      ConnectionState.done &&
                                                  snapshot.data != null) {
                                                return Image.memory(
                                                  snapshot.data!,
                                                  fit: BoxFit.cover,
                                                );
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
                                        Icon(
                                          Icons.chevron_right,
                                          color: Colors.grey[400],
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          )),
            ),

            // Footer
            if (_selectedAssets.isNotEmpty)
              Container(
                padding: EdgeInsets.only(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  top: AppSpacing.sm,
                  bottom: MediaQuery.of(context).padding.bottom + AppSpacing.md,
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
                            child: ChatAssetEntityImage(
                              _selectedAssets.first,
                              thumbnailSize: const ThumbnailSize.square(100),
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 6,
                            child: GestureDetector(
                              onTap: () async {
                                // Convert selected assets to XFiles and navigate to preview
                                final List<XFile> xFiles = [];
                                final files = await Future.wait(
                                  _selectedAssets.map((asset) => asset.file),
                                );
                                for (final file in files) {
                                  if (file != null) {
                                    xFiles.add(XFile(file.path));
                                  }
                                }

                                if (xFiles.isNotEmpty && context.mounted) {
                                  if (widget.skipPreview) {
                                    widget.onSend(
                                      xFiles,
                                      '',
                                      _isHd,
                                      null,
                                      null,
                                    );
                                    return;
                                  }
                                  final result = await context.push(
                                    AppRoutes.mediaPreview,
                                    extra: {
                                      'files': xFiles,
                                      'source': MediaPreviewSource.gallery,
                                    },
                                  );

                                  if (result != null && mounted) {
                                    if (result is Map) {
                                      final files = (result['files'] as List)
                                          .cast<XFile>();
                                      final caption =
                                          result['caption'] as String? ?? '';
                                      final captions =
                                          (result['captions'] as List?)
                                              ?.cast<String>();
                                      widget.onSend(
                                        files,
                                        caption,
                                        _isHd,
                                        captions,
                                        result['videoThumbnails']
                                            as Map<int, String>?,
                                      );
                                    } else if (result is List<XFile>) {
                                      _syncSelectedAssetsWithFiles(result);
                                    }
                                  }
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.sm),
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
                      ),
                      const SizedBox(width: AppSpacing.md),
                      GestureDetector(
                        onTap: () async {
                          if (_isConverting) return;
                          setState(() => _isConverting = true);
                          try {
                            final List<XFile> xFiles = [];
                            final files = await Future.wait(
                              _selectedAssets.map((asset) => asset.file),
                            );
                            for (final file in files) {
                              if (file != null) {
                                xFiles.add(XFile(file.path));
                              }
                            }
                            if (mounted && xFiles.isNotEmpty) {
                              widget.onSend(
                                xFiles,
                                _captionController.text,
                                false, // _isHd commented out as it's not functional
                                null,
                                null,
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _isConverting = false);
                          }
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary,
                          ),
                          child: _isConverting
                              ? const Padding(
                                  padding: EdgeInsets.all(12.0),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Iconsax.send_1_copy,
                                  color: Colors.white,
                                  size: 24,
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
    final selectionIndex = _selectedAssets.indexOf(asset);

    return GestureDetector(
      onTap: () => _toggleSelection(asset),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ChatAssetEntityImage(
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
                        '${selectionIndex + 1}',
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

class ChatAssetEntityImage extends StatefulWidget {
  final AssetEntity asset;
  final ThumbnailSize? thumbnailSize;
  final BoxFit fit;

  const ChatAssetEntityImage(
    this.asset, {
    super.key,
    this.thumbnailSize,
    this.fit = BoxFit.cover,
  });

  @override
  State<ChatAssetEntityImage> createState() => _ChatAssetEntityImageState();
}

class _ChatAssetEntityImageState extends State<ChatAssetEntityImage> {
  Uint8List? _data;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(ChatAssetEntityImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final data = await widget.asset.thumbnailDataWithSize(
      widget.thumbnailSize ?? const ThumbnailSize.square(200),
    );
    if (mounted) {
      setState(() {
        _data = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_data != null) {
      return Image.memory(_data!, fit: widget.fit, gaplessPlayback: true);
    }
    return Container(color: Colors.grey[200]);
  }
}
