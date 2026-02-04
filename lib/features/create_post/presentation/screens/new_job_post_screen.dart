import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import '../../../onboarding/data/repositories/onboarding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/openstreetmap_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../providers/video_post_provider.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;
import '../../domain/entities/post_metadata.dart';
import '../widgets/post_input_widgets.dart';
import '../widgets/urgency_selection_widgets.dart';

class NewJobPostScreen extends ConsumerStatefulWidget {
  final Object extra;
  final bool isTask;

  const NewJobPostScreen({super.key, required this.extra, this.isTask = false});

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
    if (extra is AssetEntity) {
      return extra as AssetEntity;
    }
    return null;
  }

  @override
  ConsumerState<NewJobPostScreen> createState() => _NewJobPostScreenState();
}

class _NewJobPostScreenState extends ConsumerState<NewJobPostScreen> {
  late final MentionTextEditingController _descriptionController;
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _estimatedAmountController =
      TextEditingController();
  final FocusNode _descriptionFocusNode = FocusNode();
  final FocusNode _locationFocusNode = FocusNode();

  // Media Player
  late final Player _player;
  late final VideoController _controller;

  // Mentions logic
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  List<PublicUser> _mentionSuggestions = [];
  Timer? _debounce;
  final List<String> _selectedMentions = []; // Store User IDs

  // Location suggestions
  OverlayEntry? _locationOverlayEntry;
  final LayerLink _locationLayerLink = LayerLink();
  List<Map<String, dynamic>> _locationSuggestions = [];
  Timer? _locationDebounce;
  Map<String, dynamic>? _selectedLocation; // Store selected location data
  bool _isLocationJustSelected =
      false; // Flag to prevent suggestions after selection

  // Job post fields
  String _selectedUrgency = ''; // 'urgent', 'high_priority', or 'custom'
  bool _isGeneratingDescription = false;

  @override
  void initState() {
    super.initState();
    _descriptionController = MentionTextEditingController();
    _player = Player();
    _controller = VideoController(
      _player,
      configuration: const VideoControllerConfiguration(
        enableHardwareAcceleration: false,
      ),
    );

    _initMedia();

    // Listen for mentions/hashtags
    _descriptionController.addListener(_onTextChanged);

    // Listen for location input
    _locationController.addListener(_onLocationTextChanged);
  }

  void _initMedia() {
    // 1. Existing Video from Backend
    if (widget.video != null) {
      final v = widget.video!;
      _descriptionController.text = v.description;
      if (v.hasLocation()) {
        _locationController.text = v.location.placeName;
      }
      if (v.videoUrl.isNotEmpty) {
        _player.open(Media(v.videoUrl));
        _player.setPlaylistMode(PlaylistMode.loop);
      }
      return;
    }

    // 2. New Edited Video
    final file = widget.metadata?.processedFile;
    if (file != null && file.existsSync()) {
      _player.open(Media(file.path));
      _player.setPlaylistMode(PlaylistMode.loop);
      // _player.play(); // Auto-play might be annoying, maybe pause?
      // Screenshot shows static image, but usually preview plays.
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _descriptionFocusNode.dispose();
    _removeOverlay();
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _handleMentions();
    });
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

  // Location Suggestion Methods
  void _onLocationTextChanged() {
    // Skip if location was just selected from dropdown
    if (_isLocationJustSelected) {
      _isLocationJustSelected = false;
      return;
    }

    _locationDebounce?.cancel();
    _locationDebounce = Timer(const Duration(milliseconds: 500), () async {
      final query = _locationController.text.trim();

      if (query.isEmpty) {
        _removeLocationOverlay();
        return;
      }

      final suggestions = await OpenStreetMapService.getLocationSuggestions(
        query,
      );

      if (suggestions.isNotEmpty && mounted) {
        setState(() {
          _locationSuggestions = suggestions;
        });
        _showLocationOverlay();
      } else {
        _removeLocationOverlay();
      }
    });
  }

  void _showLocationOverlay() {
    _removeLocationOverlay();

    _locationOverlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width - 48,
        child: CompositedTransformFollower(
          link: _locationLayerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 60),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _locationSuggestions.length,
                itemBuilder: (context, index) {
                  final suggestion = _locationSuggestions[index];
                  return ListTile(
                    dense: true,
                    leading: const Icon(
                      Iconsax.location_copy,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    title: Text(
                      suggestion['display_name'] ?? '',
                      style: const TextStyle(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _selectLocation(suggestion),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_locationOverlayEntry!);
  }

  void _removeLocationOverlay() {
    _locationOverlayEntry?.remove();
    _locationOverlayEntry = null;
  }

  void _selectLocation(Map<String, dynamic> location) {
    _selectedLocation = location;
    _isLocationJustSelected = true; // Set flag to prevent suggestions
    _locationController.text = location['display_name'] ?? '';
    _removeLocationOverlay();
  }

  // AI Description Generation
  void _generateAIDescription() async {
    setState(() {
      _isGeneratingDescription = true;
    });

    // Simulate AI generation (replace with actual AI API call)
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        // Mock AI-generated content
        _descriptionController.text =
            'My sink is broken and causing leak due to which whole floor is getting wet.';
        _estimatedAmountController.text = '500';
        _selectedUrgency = 'urgent';
        _isGeneratingDescription = false;
      });
    }
  }

  // Build Urgency Button

  @override
  Widget build(BuildContext context) {
    final postState = ref.watch(videoPostProvider);
    final authState = ref.watch(authStateProvider).value;
    final isUploading = postState.isUploading;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'New Job Post',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          children: [
            // Video Preview
            Center(
              child: Container(
                width: 200,
                height: 320,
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
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Video Player
                      if (widget.metadata?.processedFile != null)
                        GestureDetector(
                          onTap: () => _player.playOrPause(),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Video
                              Video(
                                controller: _controller,
                                fit: BoxFit.cover,
                                fill: Colors.black,
                              ),

                              // Play/Pause overlay
                              StreamBuilder<bool>(
                                stream: _player.stream.playing,
                                builder: (context, snapshot) {
                                  final isPlaying = snapshot.data ?? false;
                                  if (!isPlaying) {
                                    return Center(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black45,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        child: const Icon(
                                          Iconsax.play_copy,
                                          color: Colors.white,
                                          size: 32,
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ],
                          ),
                        )
                      else if (widget.asset != null)
                        AssetEntityImage(widget.asset!, fit: BoxFit.cover)
                      else
                        Container(color: Colors.black),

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
                              colors: [Color(0xFFF44336), Color(0xFF2196F3)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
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
                          onTap: () {
                            if (widget.asset != null) {
                              context.pop(); // Go back to EditScreen
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF16D34),
                              borderRadius: BorderRadius.circular(20),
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

            const SizedBox(height: 32),

            // Description with pencil icon
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Description Field
                CompositedTransformTarget(
                  link: _layerLink,
                  child: TextField(
                    controller: _descriptionController,
                    focusNode: _descriptionFocusNode,
                    maxLines: 4,
                    enabled: !isUploading,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: 'Description(AI Generated)',
                      labelStyle: const TextStyle(color: Color(0xFFE91E63)),
                      hintText: 'Description',
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFE91E63),
                          width: 2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFE91E63),
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFE91E63),
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.all(16),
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
                          colors: [Color(0xFFF44336), Color(0xFF673AB7)],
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
                                    valueColor: AlwaysStoppedAnimation<Color>(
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
                          const Icon(Iconsax.edit_copy, color: Colors.white, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Location
            CompositedTransformTarget(
              link: _locationLayerLink,
              child: TextField(
                controller: _locationController,
                focusNode: _locationFocusNode,
                enabled: !isUploading,
                decoration: InputDecoration(
                  hintText: 'Location',
                  hintStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Estimated Amount (Only for Task Posts)
            if (widget.isTask) ...[
              TextField(
                controller: _estimatedAmountController,
                enabled: !isUploading,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Estimated amount',
                  hintStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(16),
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
                    onTap: () => setState(() => _selectedUrgency = 'urgent'),
                  ),
                  const SizedBox(width: 12),
                  UrgencyButton(
                    label: 'High Priority',
                    icon: Iconsax.electricity_copy,
                    value: 'high_priority',
                    color: const Color(0xFF00BCD4),
                    isSelected: _selectedUrgency == 'high_priority',
                    onTap: () =>
                        setState(() => _selectedUrgency = 'high_priority'),
                  ),
                  const SizedBox(width: 12),
                  UrgencyButton(
                    label: 'Custom',
                    icon: Iconsax.edit_2_copy,
                    value: 'custom',
                    color: AppColors.primary,
                    isSelected: _selectedUrgency == 'custom',
                    onTap: () => setState(() => _selectedUrgency = 'custom'),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 100), // Spacer for bottom buttons
            // Buttons
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: TextButton(
                      onPressed: isUploading ? null : () => context.pop(),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(
                          0xFFFFF5F0,
                        ), // Light background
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
                      onPressed: isUploading
                          ? null
                          : () => _handlePost(authState?.username ?? ''),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF16D34), // Orange
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: isUploading
                          ? const CircularProgressIndicator(color: Colors.white)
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
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _handlePost(String username) async {
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please add a description')));
      return;
    }

    // Extract hashtags locally
    final regex = RegExp(r'\#\w+');
    final matches = regex.allMatches(description);
    final List<String> hashtags = matches.map((m) => m.group(0)!).toList();

    // File
    File? fileToUpload = widget.metadata?.processedFile;
    if (widget.asset != null) {
      fileToUpload ??= await widget.asset!.file;
    }

    if (fileToUpload == null) return;

    // Use selected location or geocode if needed
    double? latitude;
    double? longitude;
    String? locationName;

    if (_selectedLocation != null) {
      // Use already selected location from suggestions
      latitude = _selectedLocation!['latitude'];
      longitude = _selectedLocation!['longitude'];
      locationName = _selectedLocation!['display_name'];
    } else if (_locationController.text.trim().isNotEmpty) {
      // Geocode manually entered location
      locationName = _locationController.text.trim();
      final geocodeResult = await OpenStreetMapService.searchLocation(
        locationName,
      );
      if (geocodeResult != null) {
        latitude = geocodeResult['latitude'];
        longitude = geocodeResult['longitude'];
        locationName =
            geocodeResult['display_name']; // Use full address from OSM
      }
    }

    // Start upload in background and navigate immediately
    ref
        .read(videoPostProvider.notifier)
        .createPost(
          file: fileToUpload,
          description: description,
          locationName: locationName,
          latitude: latitude,
          longitude: longitude,
          hashtags: hashtags,
          mentions: _selectedMentions,
          estimatedAmount: widget.isTask
              ? _estimatedAmountController.text.trim()
              : null,
          urgency: widget.isTask ? _selectedUrgency : null,
        );

    // Navigate to feed immediately
    if (mounted) {
      context.go(AppRoutes.feed);
    }
  }
}
