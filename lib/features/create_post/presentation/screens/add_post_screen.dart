import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../shared/widgets/media_picker/camera_capture_result.dart';
import '../../../../shared/widgets/media_picker/limited_photo_access_banner.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../first_use_assistance/domain/first_use_intent.dart';
import '../../../first_use_assistance/presentation/widgets/first_use_nudge.dart';
import '../../domain/media_picker_filter.dart';
import '../../domain/entities/create_post_flow.dart';
import '../widgets/select_album_bottom_sheet.dart';

class AddPostScreen extends StatefulWidget {
  final bool isPicker;
  final PostFlowKind flowKind;
  final bool allowMultiSelect;
  final String? title;
  final List<String> initialSelectedIds;

  const AddPostScreen({
    super.key,
    this.isPicker = false,
    this.flowKind = PostFlowKind.normal,
    this.allowMultiSelect = false,
    this.title,
    this.initialSelectedIds = const [],
  });

  bool get isTask => flowKind.isGig;

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen>
    with WidgetsBindingObserver {
  static const int _pageSize = 80;
  static const int _loadMoreThreshold = 200;

  static const Color _darkBg = Color(0xFF1C1C1E);
  static const Color _darkSurface = Color(0xFF2C2C2E);
  static const Color _darkText = Color(0xFFFFFFFF);

  AssetPathEntity? _pathRecents;
  AssetPathEntity? _pathPhotos;
  AssetPathEntity? _pathVideos;

  MediaPickerFilter _currentFilter = MediaPickerFilter.recents;
  List<AssetEntity> _mediaList = [];
  List<AssetEntity> _selectedMediaList = [];
  bool _isLoading = true;
  bool _hasMediaPermission = false;
  bool _autoRequestedMediaPermission = false;
  bool _isRequestingMediaPermission = false;
  bool _awaitingSettingsPermissionRefresh = false;
  PermissionAccessStatus _mediaPermissionStatus = PermissionAccessStatus.denied;
  int _page = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  int _loadGeneration = 0;
  final ScrollController _scrollController = ScrollController();
  final Map<String, Future<Uint8List?>> _thumbnailCache = {};

  Future<Uint8List?> _thumbnailFuture(AssetEntity asset) {
    return _thumbnailCache.putIfAbsent(
      asset.id,
      () => asset.thumbnailDataWithSize(const ThumbnailSize.square(400)),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    _loadInitialSelected();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_loadMediaPermissionState());
    });
  }

  Future<void> _loadInitialSelected() async {
    if (widget.initialSelectedIds.isEmpty) return;
    for (final id in widget.initialSelectedIds) {
      final AssetEntity? asset = await AssetEntity.fromId(id);
      if (asset != null && mounted) {
        setState(() {
          _selectedMediaList.add(asset);
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      unawaited(_reloadMediaPermissionAfterResume());
    }
  }

  bool get _hasLimitedMediaAccess =>
      _mediaPermissionStatus == PermissionAccessStatus.limited;

  RequestType get _limitedAccessRequestType =>
      widget.isPicker ? RequestType.video : RequestType.common;

  void _onScroll() {
    if (!_hasMore || _isLoadingMore || _isLoading) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - _loadMoreThreshold) {
      _loadMediaForCurrentFilter(append: true);
    }
  }

  Future<void> _loadMediaPermissionState() async {
    final status = await PermissionService.getStatus(AppPermissionKind.photos);
    if (!mounted) return;
    final shouldAutoRequest =
        !status.hasAccess &&
        !status.isBlocked &&
        !_autoRequestedMediaPermission &&
        !_isRequestingMediaPermission &&
        !PermissionService.isRequestInFlight;
    setState(() {
      _mediaPermissionStatus = status;
      _hasMediaPermission = status.hasAccess;
      _isLoading = status.hasAccess || shouldAutoRequest;
      if (!status.hasAccess) {
        _mediaList = [];
      }
    });
    if (status.hasAccess) {
      await _fetchPathsAndInitialAssets();
      return;
    }

    if (shouldAutoRequest) {
      _autoRequestedMediaPermission = true;
      await _requestMediaPermission(auto: true);
    }
  }

  Future<void> _requestMediaPermission({bool auto = false}) async {
    if (_isRequestingMediaPermission) return;
    if (_mediaPermissionStatus.isBlocked && !auto) {
      _awaitingSettingsPermissionRefresh = true;
      await PermissionService.openSettings();
      if (!mounted) return;
      await _loadMediaPermissionState();
      return;
    }

    setState(() {
      _isRequestingMediaPermission = true;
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
    setState(() => _isRequestingMediaPermission = false);
    if (outcome == PermissionRequestOutcome.granted ||
        outcome == PermissionRequestOutcome.blocked ||
        outcome == PermissionRequestOutcome.openedSettings ||
        outcome == PermissionRequestOutcome.denied) {
      await _loadMediaPermissionState();
      return;
    }
    setState(() => _isLoading = false);
  }

  Future<void> _reloadMediaPermissionAfterResume() async {
    await _loadMediaPermissionState();
    if (!_awaitingSettingsPermissionRefresh || !mounted) return;
    _awaitingSettingsPermissionRefresh = false;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    await _loadMediaPermissionState();
  }

  Future<void> _reloadMediaAfterPermissionChange() async {
    _thumbnailCache.clear();
    _loadGeneration++;
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _isLoadingMore = false;
      _mediaList = [];
      _page = 0;
      _hasMore = true;
    });
    await _loadMediaPermissionState();
  }

  Future<void> _addMoreLimitedMedia() async {
    await PermissionService.presentLimitedPhotoLibrary(
      type: _limitedAccessRequestType,
    );
    if (!mounted) return;
    await _reloadMediaAfterPermissionChange();
  }

  Future<void> _fetchPathsAndInitialAssets() async {
    final type = widget.isPicker ? RequestType.video : RequestType.common;
    final imageType = widget.isPicker ? null : RequestType.image;

    final sortNewestFirst = FilterOptionGroup(
      orders: [const OrderOption(type: OrderOptionType.createDate, asc: false)],
    );

    final commonPaths = await PhotoManager.getAssetPathList(
      type: type,
      hasAll: true,
      filterOption: sortNewestFirst,
    );
    if (!mounted) return;

    AssetPathEntity? pathRecents;
    AssetPathEntity? pathPhotos;
    AssetPathEntity? pathVideos;
    if (commonPaths.isNotEmpty) {
      pathRecents = commonPaths.first;
    }
    if (imageType != null) {
      final imagePaths = await PhotoManager.getAssetPathList(
        type: imageType,
        hasAll: true,
        filterOption: sortNewestFirst,
      );
      if (imagePaths.isNotEmpty) pathPhotos = imagePaths.first;
    }
    final videoPaths = await PhotoManager.getAssetPathList(
      type: RequestType.video,
      hasAll: true,
      filterOption: sortNewestFirst,
    );
    if (videoPaths.isNotEmpty) pathVideos = videoPaths.first;

    if (!mounted) return;
    setState(() {
      _pathRecents = pathRecents;
      _pathPhotos = pathPhotos;
      _pathVideos = pathVideos;
      _currentFilter = MediaPickerFilter.recents;
    });

    await _loadMediaForCurrentFilter(append: false);
  }

  AssetPathEntity? get _currentPath {
    switch (_currentFilter.type) {
      case MediaPickerFilterType.recents:
        return _pathRecents;
      case MediaPickerFilterType.photos:
        return _pathPhotos;
      case MediaPickerFilterType.videos:
        return _pathVideos;
      case MediaPickerFilterType.specificAlbum:
        return _currentFilter.path;
    }
  }

  Future<void> _loadMediaForCurrentFilter({required bool append}) async {
    final path = _currentPath;
    if (path == null) {
      if (mounted) {
        setState(() {
          _mediaList = [];
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
      return;
    }

    final generation = ++_loadGeneration;
    final page = append ? _page + 1 : 0;

    if (!append && mounted) {
      setState(() {
        _isLoading = true;
        _mediaList = [];
        _page = 0;
        _hasMore = true;
      });
    } else if (append && mounted) {
      setState(() => _isLoadingMore = true);
    }

    final List<AssetEntity> batch = await path.getAssetListPaged(
      page: page,
      size: _pageSize,
    );
    if (!mounted || generation != _loadGeneration) return;

    setState(() {
      if (append) {
        _mediaList = [..._mediaList, ...batch];
        _page = page;
        _isLoadingMore = false;
      } else {
        _mediaList = batch;
        _page = page;
        _isLoading = false;
      }
      _hasMore = batch.length >= _pageSize;
    });
  }

  Future<void> _onDropdownChanged(MediaPickerFilter? newFilter) async {
    if (newFilter == null) return;
    if (newFilter.type == MediaPickerFilterType.specificAlbum &&
        newFilter.path == null) {
      return;
    }
    if (newFilter.type == MediaPickerFilterType.specificAlbum) {
      setState(() => _currentFilter = newFilter);
      await _loadMediaForCurrentFilter(append: false);
      return;
    }
    setState(() => _currentFilter = newFilter);
    await _loadMediaForCurrentFilter(append: false);
  }

  Future<void> _handlePickedAssets(List<AssetEntity> assets) async {
    if (assets.isEmpty || !mounted) return;

    final nextAssets = widget.allowMultiSelect ? assets : [assets.first];
    if (widget.title != null && widget.title!.isNotEmpty) {
      _returnToPreviousRouteOrFeed(
        widget.allowMultiSelect ? nextAssets : nextAssets.first,
      );
      return;
    }

    await context.push(
      AppRoutes.editPost,
      extra: PostEditorRouteArgs(
        asset: nextAssets.first,
        flowKind: widget.flowKind,
      ),
    );
  }

  Future<AssetEntity?> _findLoadedAssetByPath(String path) async {
    final targetPath = File(path).absolute.path;
    final seenAssetIds = <String>{};
    final candidates = <AssetEntity>[..._selectedMediaList, ..._mediaList];

    for (final asset in candidates) {
      if (!seenAssetIds.add(asset.id)) continue;
      final file = await asset.file;
      if (file != null && File(file.path).absolute.path == targetPath) {
        return asset;
      }
    }

    return null;
  }

  Future<AssetEntity?> _findRecentVideoAssetByPath(String path) async {
    final targetPath = File(path).absolute.path;
    final candidates = <AssetPathEntity?>[_pathVideos, _pathRecents];
    final seenAlbumIds = <String>{};

    for (final album in candidates.whereType<AssetPathEntity>()) {
      if (!seenAlbumIds.add(album.id)) continue;
      final assets = await album.getAssetListPaged(page: 0, size: 20);
      for (final asset in assets) {
        final file = await asset.file;
        if (file != null && File(file.path).absolute.path == targetPath) {
          return asset;
        }
      }
    }

    return null;
  }

  Future<AssetEntity?> _assetForPickedVideo(XFile file) async {
    final existingAsset =
        await _findLoadedAssetByPath(file.path) ??
        await _findRecentVideoAssetByPath(file.path);
    if (existingAsset != null) {
      return existingAsset;
    }

    final savedAsset = await PhotoManager.editor.saveVideo(
      File(file.path),
      title: 'vihi_${DateTime.now().millisecondsSinceEpoch}',
    );
    return savedAsset;
  }

  Future<void> _openSharedCamera() async {
    final cameraOutcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.camera,
      deniedRationale: PermissionService.defaultDeniedRationale(
        context,
        AppPermissionKind.camera,
      ),
    );
    if (cameraOutcome != PermissionRequestOutcome.granted || !mounted) {
      return;
    }

    final result = await context.push<CameraCaptureResult>(
      AppRoutes.camera,
      extra: {
        'fromMediaPicker': true,
        'pickerRequestType': RequestType.video,
        'mediaFlow': MediaFlow.attachments,
      },
    );
    if (!mounted) return;

    final files = result?.files ?? const <XFile>[];
    if (files.isEmpty) return;

    final assets = <AssetEntity>[];
    for (final file in files) {
      final asset = await _assetForPickedVideo(file);
      if (asset != null) {
        assets.add(asset);
      }
    }
    if (!mounted || assets.isEmpty) return;

    await _handlePickedAssets(assets);
  }

  Future<void> _openAllAlbumsSheet() async {
    final requestType = widget.isPicker
        ? RequestType.video
        : RequestType.common;
    final selected = await SelectAlbumBottomSheet.show(
      context,
      requestType: requestType,
    );
    if (!mounted || selected == null) return;
    await _onDropdownChanged(MediaPickerFilter.album(selected));
  }

  String _screenTitle() {
    if (widget.title != null && widget.title!.isNotEmpty) return widget.title!;
    return AppLocalizations.of(context)!.addPost;
  }

  void _returnToPreviousRouteOrFeed([Object? result]) {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop(result);
      return;
    }
    context.go(AppRoutes.feed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recentsLabel = l10n.mediaPickerRecents;
    final photosLabel = l10n.mediaPickerPhotos;
    final videosLabel = l10n.mediaPickerVideos;
    final allAlbumsLabel = l10n.mediaPickerAllAlbums;

    return Theme(
      data: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.dark(
          surface: _darkSurface,
          onSurface: _darkText,
          primary: AppColors.primary,
          onPrimary: _darkText,
        ),
        dropdownMenuTheme: DropdownMenuThemeData(
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: _darkSurface,
          ),
          menuStyle: MenuStyle(
            backgroundColor: WidgetStateProperty.all(_darkSurface),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            elevation: WidgetStateProperty.all(8),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: _darkBg,
        appBar: AppBar(
          backgroundColor: _darkBg,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Iconsax.arrow_left_2_copy, color: _darkText),
            onPressed: _returnToPreviousRouteOrFeed,
          ),
          title: Text(
            _screenTitle(),
            style: TextStyle(
              color: _darkText,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          actions: [
            if (widget.allowMultiSelect)
              TextButton(
                onPressed: () {},
                child: Text(l10n.select, style: TextStyle(color: _darkText)),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isDense: true,
                        alignment: Alignment.centerLeft,
                        value:
                            _currentFilter.type ==
                                MediaPickerFilterType.specificAlbum
                            ? 'album'
                            : _currentFilter.type.name,
                        icon: const Padding(
                          padding: EdgeInsets.only(left: 8, top: 2),
                          child: Icon(
                            Iconsax.arrow_down_1_copy,
                            color: _darkText,
                            size: 20,
                          ),
                        ),
                        dropdownColor: _darkSurface,
                        underline: const SizedBox(),
                        borderRadius: BorderRadius.circular(12),
                        style: TextStyle(
                          color: _darkText,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        onChanged: (String? value) async {
                          if (value == null) return;
                          if (value == 'allAlbums') {
                            await _openAllAlbumsSheet();
                            return;
                          }
                          if (value == 'album') return;
                          MediaPickerFilter? filter;
                          switch (value) {
                            case 'recents':
                              filter = MediaPickerFilter.recents;
                              break;
                            case 'photos':
                              filter = MediaPickerFilter.photos;
                              break;
                            case 'videos':
                              filter = MediaPickerFilter.videos;
                              break;
                            default:
                              return;
                          }
                          await _onDropdownChanged(filter);
                        },
                        selectedItemBuilder: (BuildContext context) {
                          const textStyle = TextStyle(
                            color: _darkText,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          );
                          final list = <Widget>[];
                          if (_currentFilter.type ==
                                  MediaPickerFilterType.specificAlbum &&
                              _currentFilter.path != null) {
                            final name = _currentFilter.path!.name.length > 20
                                ? '${_currentFilter.path!.name.substring(0, 18)}...'
                                : _currentFilter.path!.name;
                            list.add(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Iconsax.gallery_copy,
                                    color: _darkText,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      name,
                                      style: textStyle,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          list.add(Text(recentsLabel, style: textStyle));
                          if (!widget.isPicker) {
                            list.add(Text(photosLabel, style: textStyle));
                          }
                          list.add(Text(videosLabel, style: textStyle));
                          list.add(Text(allAlbumsLabel, style: textStyle));
                          return list;
                        },
                        items: [
                          if (_currentFilter.type ==
                                  MediaPickerFilterType.specificAlbum &&
                              _currentFilter.path != null)
                            DropdownMenuItem<String>(
                              value: 'album',
                              child: Row(
                                children: [
                                  const Icon(
                                    Iconsax.gallery_copy,
                                    color: _darkText,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _currentFilter.path!.name.length > 20
                                          ? '${_currentFilter.path!.name.substring(0, 18)}...'
                                          : _currentFilter.path!.name,
                                      style: TextStyle(
                                        color: _darkText,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          DropdownMenuItem(
                            value: 'recents',
                            child: Row(
                              children: [
                                const Icon(
                                  Iconsax.gallery_copy,
                                  color: _darkText,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    recentsLabel,
                                    style: TextStyle(
                                      color: _darkText,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!widget.isPicker)
                            DropdownMenuItem(
                              value: 'photos',
                              child: Row(
                                children: [
                                  const Icon(
                                    Iconsax.image_copy,
                                    color: _darkText,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      photosLabel,
                                      style: TextStyle(
                                        color: _darkText,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          DropdownMenuItem(
                            value: 'videos',
                            child: Row(
                              children: [
                                const Icon(
                                  Iconsax.video_play_copy,
                                  color: _darkText,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    videosLabel,
                                    style: TextStyle(
                                      color: _darkText,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'allAlbums',
                            child: Row(
                              children: [
                                const Icon(
                                  Iconsax.grid_1_copy,
                                  color: _darkText,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    allAlbumsLabel,
                                    style: TextStyle(
                                      color: _darkText,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              if (_hasLimitedMediaAccess)
                LimitedPhotoAccessBanner(
                  dark: true,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  onAddMore: _addMoreLimitedMedia,
                ),
              Expanded(
                child: Stack(
                  children: [
                    if (_isLoading)
                      const VihiSkeletonVideoGrid(
                        itemCount: 15,
                        spacing: 2,
                        padding: EdgeInsets.fromLTRB(2, 2, 2, 80),
                        aspectRatio: 9 / 16,
                        tone: VihiSkeletonTone.dark,
                      )
                    else if (!_hasMediaPermission)
                      _buildPermissionState(l10n)
                    else
                      GridView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(2, 2, 2, 80),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 2,
                              mainAxisSpacing: 2,
                              childAspectRatio: 9 / 16,
                            ),
                        itemCount:
                            _mediaList.length + 1 + (_isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == 0) return _buildCameraItem();
                          if (index > _mediaList.length) {
                            return const VihiSkeletonGroup(
                              tone: VihiSkeletonTone.dark,
                              child: VihiSkeletonVideoTile(
                                tone: VihiSkeletonTone.dark,
                              ),
                            );
                          }
                          return _buildMediaItem(index - 1);
                        },
                      ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 96,
                      child: FirstUseNudge(
                        surfaceId: 'client_media_picker_clear_video',
                        icon: Iconsax.camera_copy,
                        title: l10n.firstUseMediaPickerNudgeTitle,
                        body: l10n.firstUseMediaPickerNudgeBody,
                        onlyForIntent: FirstUseIntent.getHelp,
                        showWhenSkipped: false,
                        tone: FirstUseNudgeTone.dark,
                      ),
                    ),
                    Positioned(
                      bottom: 32,
                      right: 16,
                      child: SizedBox(
                        width: 120,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _selectedMediaList.isNotEmpty
                              ? () async {
                                  await _handlePickedAssets(
                                    List<AssetEntity>.from(_selectedMediaList),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: _darkSurface,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Text(
                            widget.isPicker ? l10n.add : l10n.next,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraItem() {
    return VihiPressable(
      onTap: _openSharedCamera,
      color: _darkSurface,
      child: Center(
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(Iconsax.camera_copy, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _buildPermissionState(AppLocalizations l10n) {
    final primaryLabel = _mediaPermissionStatus.isBlocked
        ? l10n.openSettings
        : l10n.continueButton;

    final message = _mediaPermissionStatus.isBlocked
        ? l10n.mediaPickerPermissionBlockedMessage
        : l10n.mediaPickerPermissionMessage;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.gallery_copy,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.photoLibraryAccess,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _darkText,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            VihiButton(
              text: primaryLabel,
              onPressed: _isRequestingMediaPermission
                  ? null
                  : () => _requestMediaPermission(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaItem(int index) {
    final asset = _mediaList[index];
    final isSelected = _selectedMediaList.any((e) => e.id == asset.id);
    final selectedIndex = _selectedMediaList.indexWhere(
      (e) => e.id == asset.id,
    );

    return GestureDetector(
      key: ValueKey(asset.id),
      onTap: () {
        setState(() {
          if (widget.allowMultiSelect) {
            if (isSelected) {
              _selectedMediaList.removeWhere((e) => e.id == asset.id);
            } else {
              _selectedMediaList.add(asset);
            }
          } else {
            if (isSelected) {
              _selectedMediaList.clear();
            } else {
              _selectedMediaList = [asset];
            }
          }
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          AssetEntityImage(
            asset,
            thumbnailFuture: _thumbnailFuture(asset),
            isOriginal: false,
            thumbnailSize: const ThumbnailSize.square(400),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey.shade300,
                child: const Icon(Iconsax.danger_copy),
              );
            },
          ),
          if (asset.type == AssetType.video)
            Positioned(
              bottom: 5,
              right: 5,
              child: Row(
                children: [
                  const Icon(Iconsax.video_copy, size: 12, color: Colors.white),
                  const SizedBox(width: 2),
                  Text(
                    _formatDuration(asset.duration),
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ),
            ),
          if (isSelected) Container(color: Colors.black.withValues(alpha: 0.3)),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center, // Center contents
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected && !widget.allowMultiSelect
                  ? const Center(
                      child: Icon(
                        Iconsax.tick_circle_copy,
                        size: 16,
                        color: Colors.white,
                      ),
                    )
                  : isSelected && widget.allowMultiSelect
                  ? Center(
                      child: Text(
                        '${selectedIndex + 1}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontFamily: Theme.of(
                            context,
                          ).textTheme.titleLarge?.fontFamily,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final min = duration.inMinutes;
    final sec = duration.inSeconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }
}

class AssetEntityImage extends StatelessWidget {
  const AssetEntityImage(
    this.asset, {
    super.key,
    this.thumbnailFuture,
    this.isOriginal = false,
    this.thumbnailSize,
    this.fit = BoxFit.cover,
    this.errorBuilder,
  });

  final AssetEntity asset;
  final Future<Uint8List?>? thumbnailFuture;
  final bool isOriginal;
  final ThumbnailSize? thumbnailSize;
  final BoxFit fit;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  @override
  Widget build(BuildContext context) {
    final future =
        thumbnailFuture ??
        asset.thumbnailDataWithSize(
          thumbnailSize ?? const ThumbnailSize.square(400),
        );
    return FutureBuilder<Uint8List?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          return Image.memory(
            snapshot.data!,
            fit: fit,
            errorBuilder:
                errorBuilder ??
                (context, error, stackTrace) => const SizedBox(),
          );
        }
        return Container(color: Colors.grey.shade200);
      },
    );
  }
}
