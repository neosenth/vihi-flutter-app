import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

class UserVideosState {
  final List<videov1.Video> videos;
  final bool isLoading;
  final String? error;

  const UserVideosState({
    this.videos = const [],
    this.isLoading = false,
    this.error,
  });

  UserVideosState copyWith({
    List<videov1.Video>? videos,
    bool? isLoading,
    String? error,
  }) {
    return UserVideosState(
      videos: videos ?? this.videos,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class UserVideosNotifier extends StateNotifier<UserVideosState> {
  final VideoRepository _repository;
  final String? _userId;
  Timer? _pollingTimer;

  UserVideosNotifier(this._repository, this._userId)
    : super(const UserVideosState()) {
    if (_userId != null) {
      fetchVideos();
    }
  }

  Future<void> fetchVideos() async {
    if (_userId == null) return;

    print('DEBUG: Fetching videos for userId: $_userId');
    state = state.copyWith(isLoading: true, error: null);

    // Fetch both public and private videos for the owner's profile
    final result = await _repository.getUserVideos(
      userId: _userId,
      visibility: videov1.VideoVisibility.VIDEO_VISIBILITY_UNSPECIFIED,
    );

    if (result.isSuccess && result.data != null) {
      print('DEBUG: Successfully fetched ${result.data!.videos.length} videos');
      state = state.copyWith(isLoading: false, videos: result.data!.videos);

      // Check if we need to poll (any video not READY or FAILED)
      final hasPending = result.data!.videos.any(
        (v) =>
            v.status != videov1.VideoStatus.VIDEO_STATUS_READY &&
            v.status != videov1.VideoStatus.VIDEO_STATUS_FAILED,
      );

      if (hasPending) {
        _startPolling();
      } else {
        _stopPolling();
      }
    } else {
      print('DEBUG: Failed to fetch videos: ${result.error}');
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Failed to fetch videos',
      );
      _stopPolling();
    }
  }

  void _startPolling() {
    if (_pollingTimer != null) return;
    print('DEBUG: Starting polling for pending videos...');
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      fetchVideos();
    });
  }

  void _stopPolling() {
    if (_pollingTimer != null) {
      print('DEBUG: Stopping polling.');
      _pollingTimer?.cancel();
      _pollingTimer = null;
    }
  }

  @override
  void dispose() {
    _stopPolling();
    super.dispose();
  }

  Future<void> deleteVideo(String videoId) async {
    print('DEBUG: Deleting video: $videoId');

    // Optimistic Update: Remove from local state immediately so it vanishes from UI
    final currentVideos = List<videov1.Video>.from(state.videos);
    state = state.copyWith(
      videos: state.videos.where((v) => v.id != videoId).toList(),
    );

    final result = await _repository.deleteVideo(videoId);

    if (result.isSuccess) {
      print('DEBUG: Successfully deleted video: $videoId');
      await fetchVideos();
    } else {
      final isNotFound =
          result.error?.toLowerCase().contains('not found') ?? false;

      if (isNotFound) {
        print(
          'DEBUG: Video already gone from server (not found). Keeping it removed from UI.',
        );
        // Don't rollback. The video is effectively gone.
        state = state.copyWith(error: null);
      } else {
        print('DEBUG: Actual failure to delete: ${result.error}');
        // Rollback only for real errors (Network, Auth, etc.)
        state = state.copyWith(
          videos: currentVideos,
          error: result.error ?? 'Failed to delete video',
        );
      }
    }
  }

  Future<void> reconfirmVideo(String videoId) async {
    print('DEBUG: Reconfirming video: $videoId');
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.reConfirmVideo(videoId);

    if (result.isSuccess) {
      print('DEBUG: Reconfirm success for $videoId');
      await fetchVideos();
    } else {
      print('DEBUG: Reconfirm failed: ${result.error}');
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Failed to reconfirm video',
      );
    }
  }

  Future<void> deleteAllVideos() async {
    if (state.videos.isEmpty) return;

    print('DEBUG: Bulk deleting ALL ${state.videos.length} videos');
    state = state.copyWith(isLoading: true);

    for (var video in state.videos) {
      await _repository.deleteVideo(video.id);
    }

    print('DEBUG: Bulk delete of all videos complete.');
    await fetchVideos();
  }

  Future<void> deleteAllEmptyDescriptionVideos() async {
    final toDelete = state.videos
        .where((v) => v.description.trim().isEmpty)
        .toList();
    if (toDelete.isEmpty) return;

    print(
      'DEBUG: Bulk deleting ${toDelete.length} videos with empty description',
    );
    state = state.copyWith(isLoading: true);

    for (var video in toDelete) {
      await _repository.deleteVideo(video.id);
    }

    print('DEBUG: Bulk delete complete.');
    await fetchVideos();
  }
}

final userVideosProvider =
    StateNotifierProvider<UserVideosNotifier, UserVideosState>((ref) {
      final repository = ref.watch(videoRepositoryProvider);
      final authState = ref.watch(authStateProvider);
      final userId = authState.user?.id;

      return UserVideosNotifier(repository, userId);
    });
