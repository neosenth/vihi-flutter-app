import 'dart:async';
import 'package:flutter/foundation.dart';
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

/// User videos notifier (Riverpod 3 AsyncNotifier – initial load + polling)
class UserVideosNotifier extends AsyncNotifier<UserVideosState> {
  Timer? _pollingTimer;

  String? get _userId => ref.read(authStateProvider).value?.user?.id;
  VideoRepository get _repository => ref.read(videoRepositoryProvider);

  @override
  Future<UserVideosState> build() async {
    ref.watch(authStateProvider);
    final userId = _userId;
    if (userId == null) return const UserVideosState();

    ref.onDispose(_stopPolling);

    final state = await _doFetch(userId);
    if (state != null) {
      final hasPending = state.videos.any(
        (v) =>
            v.status != videov1.VideoStatus.VIDEO_STATUS_READY &&
            v.status != videov1.VideoStatus.VIDEO_STATUS_FAILED,
      );
      if (hasPending) _startPolling();
    }
    return state ?? const UserVideosState();
  }

  Future<UserVideosState?> _doFetch(String userId) async {
    debugPrint('DEBUG: Fetching videos for userId: $userId');
    final result = await _repository.getUserVideos(
      userId: userId,
      visibility: videov1.VideoVisibility.VIDEO_VISIBILITY_UNSPECIFIED,
    );

    if (result.isSuccess && result.data != null) {
      debugPrint(
        'DEBUG: Successfully fetched ${result.data!.videos.length} videos',
      );
      return UserVideosState(isLoading: false, videos: result.data!.videos);
    } else {
      debugPrint('DEBUG: Failed to fetch videos: ${result.error}');
      return UserVideosState(
        isLoading: false,
        error: result.error ?? 'Failed to fetch videos',
      );
    }
  }

  void _startPolling() {
    if (_pollingTimer != null) return;
    debugPrint('DEBUG: Starting polling for pending videos...');
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      fetchVideos();
    });
  }

  void _stopPolling() {
    if (_pollingTimer != null) {
      debugPrint('DEBUG: Stopping polling.');
      _pollingTimer?.cancel();
      _pollingTimer = null;
    }
  }

  Future<void> fetchVideos() async {
    final userId = _userId;
    if (userId == null) return;

    state = AsyncValue.data(
      state.value!.copyWith(isLoading: true, error: null),
    );
    final newState = await _doFetch(userId);
    if (newState != null) {
      state = AsyncValue.data(newState);
      final hasPending = newState.videos.any(
        (v) =>
            v.status != videov1.VideoStatus.VIDEO_STATUS_READY &&
            v.status != videov1.VideoStatus.VIDEO_STATUS_FAILED,
      );
      if (hasPending) {
        _startPolling();
      } else {
        _stopPolling();
      }
    }
  }

  Future<void> deleteVideo(String videoId) async {
    debugPrint('DEBUG: Deleting video: $videoId');
    final current = state.value!;
    final currentVideos = List<videov1.Video>.from(current.videos);
    state = AsyncValue.data(
      current.copyWith(
        videos: current.videos.where((v) => v.id != videoId).toList(),
      ),
    );

    final result = await _repository.deleteVideo(videoId);

    if (result.isSuccess) {
      debugPrint('DEBUG: Successfully deleted video: $videoId');
      await fetchVideos();
    } else {
      final isNotFound =
          result.error?.toLowerCase().contains('not found') ?? false;
      if (isNotFound) {
        state = AsyncValue.data(state.value!.copyWith(error: null));
      } else {
        state = AsyncValue.data(
          current.copyWith(
            videos: currentVideos,
            error: result.error ?? 'Failed to delete video',
          ),
        );
      }
    }
  }

  Future<void> reconfirmVideo(String videoId) async {
    debugPrint('DEBUG: Reconfirming video: $videoId');
    state = AsyncValue.data(
      state.value!.copyWith(isLoading: true, error: null),
    );
    final result = await _repository.reConfirmVideo(videoId);
    if (result.isSuccess) {
      await fetchVideos();
    } else {
      state = AsyncValue.data(
        state.value!.copyWith(
          isLoading: false,
          error: result.error ?? 'Failed to reconfirm video',
        ),
      );
    }
  }

  Future<void> deleteAllVideos() async {
    final current = state.value!;
    if (current.videos.isEmpty) return;
    state = AsyncValue.data(current.copyWith(isLoading: true));
    for (var video in current.videos) {
      await _repository.deleteVideo(video.id);
    }
    await fetchVideos();
  }

  Future<void> deleteAllEmptyDescriptionVideos() async {
    final current = state.value!;
    final toDelete = current.videos
        .where((v) => v.description.trim().isEmpty)
        .toList();
    if (toDelete.isEmpty) return;
    state = AsyncValue.data(current.copyWith(isLoading: true));
    for (var video in toDelete) {
      await _repository.deleteVideo(video.id);
    }
    await fetchVideos();
  }
}

final userVideosProvider =
    AsyncNotifierProvider<UserVideosNotifier, UserVideosState>(
      UserVideosNotifier.new,
    );
