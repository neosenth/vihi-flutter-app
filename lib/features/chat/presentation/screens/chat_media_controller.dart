part of 'chat_screen.dart';

/// Media & attachment flows (gallery/camera/file/location pickers, optimistic
/// media messages, upload + thumbnailing, document sheet) — extracted from
/// _ChatScreenState. Holds a back-reference to the host State and mirrors the
/// State members the moved methods use, so the method bodies are unchanged from
/// their original form (behaviour-preserving extraction). Same-library (part of)
/// so private State access is preserved.
class ChatMediaController {
  ChatMediaController._(this._s);

  final _ChatScreenState _s;

  // Host-State facade (identical names so moved bodies need no edits).
  WidgetRef get ref => _s.ref;
  BuildContext get context => _s.context;
  ChatScreen get widget => _s.widget;
  void setState(VoidCallback fn) => _s.applyState(fn);
  List<ChatMessage> get _msg => _s._msg;
  String? get _effectiveConversationId => _s._effectiveConversationId;
  ChatSessionNotifier get _chatSn => _s._chatSn;
  set _isPickerOpen(bool v) => _s._isPickerOpen = v;
  set _isSendingMedia(bool v) => _s._isSendingMedia = v;
  set _sendingMediaCurrent(int v) => _s._sendingMediaCurrent = v;
  set _sendingMediaTotal(int v) => _s._sendingMediaTotal = v;
  set _showAttributes(bool v) => _s._showAttributes = v;

  /// Build list of image/video media items from current messages (for gallery).
  List<ChatMediaItem> _buildMediaItems() {
    final items = <ChatMediaItem>[];
    for (final m in _msg) {
      if (m.type != MessageType.image && m.type != MessageType.video) continue;
      final path = m.data?['path'] as String?;
      if (path == null || path.isEmpty) continue;
      items.add(
        ChatMediaItem(
          path: path,
          isVideo: m.type == MessageType.video,
          thumbnailPath: m.data?['thumbnail'] as String?,
        ),
      );
    }
    return items;
  }

  Future<void> _openFile(ChatMessage msg) async {
    final data = msg.data;
    final path = data?['path'];
    if (path is! String || path.isEmpty) return;

    // Optimistic document (local file) -> open directly.
    final isUrl = path.startsWith('http://') || path.startsWith('https://');
    if (!isUrl) {
      await OpenFilex.open(path);
      return;
    }

    // Remote document -> download to chat cache, then open local file.
    final key = mediaCacheKey(path);
    try {
      final file = await AppMediaCacheManager.instance.getSingleFile(
        path,
        key: key,
      );
      await OpenFilex.open(file.path);
    } catch (e) {
      if (!_s.mounted) return;
      ScaffoldMessenger.of(_s.context).showSnackBar(
        SnackBar(content: Text(_s.context.l10n.failedToOpenFileWithError('$e'))),
      );
    }
  }

  // ignore: unused_element
  void _retrySendMediaMessage(ChatMessage msg) {
    _retryQueuedMessage(msg);
  }

  void _retryQueuedMessage(ChatMessage msg) {
    final localMessageId = msg.data?['localMessageId'] as String?;
    if (localMessageId == null || localMessageId.isEmpty) return;
    final outbox = ref.read(chatOutboxServiceProvider);
    if (outbox == null) return;
    unawaited(outbox.retryLocalMessage(localMessageId));
  }

  Future<void> _queueOutgoingMediaMessage({
    required String filePath,
    required String uploadFilename,
    required String caption,
    required String contentType,
    required MessageType messageType,
    required Map<String, String> mediaMetadata,
    String? localThumbnailPath,
    bool isHd = false,
  }) async {
    final outbox = ref.read(chatOutboxServiceProvider);
    if (outbox == null) {
      if (_s.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      }
      return;
    }
    await outbox.queueMessage(
      type: messageType,
      conversationId: _effectiveConversationId,
      otherUserId: widget.args.otherUserId,
      content: caption,
      payload: isHd ? <String, dynamic>{'isHd': true} : null,
      mediaMetadata: mediaMetadata,
      localFilePath: filePath,
      localThumbnailPath: localThumbnailPath,
      uploadFilename: uploadFilename,
      uploadContentType: contentType,
    );
  }

  void _openMediaPreview(ChatMessage msg) {
    if (msg.type != MessageType.image && msg.type != MessageType.video) return;
    final items = _buildMediaItems();
    if (items.isEmpty) return;
    int index = 0;
    for (int i = 0; i < _msg.length; i++) {
      if (_msg[i] == msg) {
        int count = 0;
        for (int j = 0; j <= i; j++) {
          if (_msg[j].type == MessageType.image ||
              _msg[j].type == MessageType.video) {
            count++;
          }
        }
        index = count - 1;
        break;
      }
    }
    if (index < 0) index = 0;
    if (index >= items.length) index = items.length - 1;
    context.push(
      AppRoutes.chatMediaPreview,
      extra: {
        'mediaItems': items.map((e) => e.toJson()).toList(),
        'initialIndex': index,
      },
    );
  }

  /// Upload result: success with URLs or failure with reason (Phase 3).
  Future<({String? mediaUrl, String? thumbnailUrl, String? error})>
  _uploadMediaFile({
    required String filePath,
    required String filename,
    required String contentType,
    required MessageType messageType,
    void Function(double progress)? onProgress,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      return (mediaUrl: null, thumbnailUrl: null, error: 'File not found');
    }
    final fileSize = await file.length();
    final repo = ref.read(chatRepositoryProvider);
    final initResult = await repo.initiateMediaUpload(
      filename: filename,
      fileSize: fileSize,
      contentType: contentType,
      messageType: _ChatScreenState._toProtoMessageType(messageType),
    );
    if (!initResult.isSuccess || initResult.data == null) {
      return (
        mediaUrl: null,
        thumbnailUrl: null,
        error: initResult.error ?? 'Upload not allowed',
      );
    }
    final uploadId = initResult.data!.uploadId;
    final uploadUrl = initResult.data!.uploadUrl;
    final headers = initResult.data!.headers;
    if (uploadUrl.isEmpty) {
      return (mediaUrl: null, thumbnailUrl: null, error: 'No upload URL');
    }

    try {
      final queue = BackgroundMediaQueue.instance;
      final task = await queue.enqueueUpload(
        filePath: filePath,
        uploadUrl: uploadUrl,
        headers: Map<String, String>.from(headers),
        fileSize: fileSize,
        tag: 'chat_media',
      );

      StreamSubscription<MediaTask>? progressSub;
      if (onProgress != null) {
        progressSub = queue.watchTask(task.id).listen((update) {
          onProgress(update.progress);
        });
      }

      try {
        final completed = await queue.awaitTask(task.id);
        if (completed.status != MediaTaskStatus.completed) {
          return (
            mediaUrl: null,
            thumbnailUrl: null,
            error: completed.error ?? 'Upload failed',
          );
        }

        var etag = (completed as UploadTask).etag ?? '';
        etag = etag.replaceAll('"', '');
        if (etag.isEmpty) {
          return (
            mediaUrl: null,
            thumbnailUrl: null,
            error: 'Upload response invalid',
          );
        }
        final confirmResult = await repo.confirmMediaUpload(
          uploadId: uploadId,
          etag: etag,
        );
        if (!confirmResult.isSuccess || confirmResult.data == null) {
          return (
            mediaUrl: null,
            thumbnailUrl: null,
            error: confirmResult.error ?? 'Confirm failed',
          );
        }
        return (
          mediaUrl: confirmResult.data!.mediaUrl,
          thumbnailUrl: confirmResult.data!.thumbnailUrl.isNotEmpty
              ? confirmResult.data!.thumbnailUrl
              : null,
          error: null,
        );
      } finally {
        await progressSub?.cancel();
      }
    } catch (e) {
      return (mediaUrl: null, thumbnailUrl: null, error: e.toString());
    }
  }

  Future<String?> _generateVideoThumbnailJpeg(String videoPath) async {
    try {
      final dir = await getTemporaryDirectory();
      final thumb = await VideoThumbnailService.thumbnailFile(
        videoPath: videoPath,
        thumbnailDirectory: dir.path,
        maxWidth: 480,
        quality: 75,
      );
      if (thumb == null || thumb.isEmpty) return null;
      final f = File(thumb);
      if (!f.existsSync()) return null;
      return thumb;
    } catch (_) {
      return null;
    }
  }

  Future<File?> _waitForPreviewMediaFile(String path) async {
    try {
      await MediaExportTracker.waitFor(path);
      final file = File(path);
      if (!await file.exists()) {
        debugPrint('[ChatScreen] Preview media missing after export: $path');
        return null;
      }
      if (await file.length() <= 0) {
        debugPrint('[ChatScreen] Preview media empty after export: $path');
        return null;
      }
      return file;
    } catch (error) {
      debugPrint('[ChatScreen] Preview media is not ready: $error');
      return null;
    }
  }

  void _showMediaPrepareFailedSnack() {
    if (!_s.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.couldNotPrepareMedia)));
  }

  Future<String?> _generateImageThumbnailJpeg(String imagePath) async {
    try {
      final dir = await getTemporaryDirectory();
      final target =
          '${dir.path}/thumb_${DateTime.now().microsecondsSinceEpoch}.jpg';
      final out = await ImageCompressionService.compressToJpegFile(
        imagePath,
        target,
        quality: 75,
        maxWidth: 480,
        maxHeight: 480,
        // Do not preserve EXIF (privacy + smaller files).
      );
      if (out == null) return null;
      final f = File(out.path);
      if (!f.existsSync()) return null;
      return f.path;
    } catch (_) {
      return null;
    }
  }

  static bool _looksLikeVideoPath(String pathOrName) {
    final p = pathOrName.toLowerCase();
    return p.endsWith('.mp4') ||
        p.endsWith('.mov') ||
        p.endsWith('.m4v') ||
        p.endsWith('.webm') ||
        p.endsWith('.mkv') ||
        p.endsWith('.avi');
  }

  static String _contentTypeFromPath(
    String pathOrName, {
    required bool isVideo,
  }) {
    if (!isVideo) return 'image/jpeg';
    final p = pathOrName.toLowerCase();
    if (p.endsWith('.mov')) return 'video/quicktime';
    if (p.endsWith('.webm')) return 'video/webm';
    return 'video/mp4';
  }

  static String _preferredExtensionForContentType(String contentType) {
    switch (contentType) {
      case 'image/jpeg':
        return '.jpg';
      case 'image/png':
        return '.png';
      case 'image/gif':
        return '.gif';
      case 'image/webp':
        return '.webp';
      case 'image/heic':
        return '.heic';
      case 'video/mp4':
        return '.mp4';
      case 'video/quicktime':
        return '.mov';
      case 'video/webm':
        return '.webm';
      default:
        return '';
    }
  }

  static String _normalizeFilenameExtension(String name, String contentType) {
    final ext = _preferredExtensionForContentType(contentType);
    if (ext.isEmpty) return name;
    final lower = name.toLowerCase();
    if (lower.endsWith(ext)) return name;
    // Accept .jpeg as equivalent to .jpg for image/jpeg.
    if (contentType == 'image/jpeg' && lower.endsWith('.jpeg')) return name;
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    return '$base$ext';
  }

  static Map<String, String> _buildChatMediaMetadata({
    required String originalFilename,
    required String contentType,
    required int fileSize,
  }) {
    return {
      'original_filename': originalFilename,
      'content_type': contentType,
      'file_size': fileSize.toString(),
    };
  }

  /// Gallery: open gallery only for photos and videos; add optimistic bubble with loader, then upload.
  Future<void> _handleGallery() async {
    debugPrint('[ChatScreen] _handleGallery called');
    if (_effectiveConversationId == null &&
        (widget.args.otherUserId?.trim().isEmpty ?? true)) {
      debugPrint('[ChatScreen] _effectiveConversationId is null');
      return;
    }

    List<XFile> assets = [];
    List<String>? captions;
    Map<int, String>? videoThumbnails;
    var isHd = false;

    try {
      setState(() {
        _isPickerOpen = true;
        _showAttributes = false;
      });

      final result = await MediaPickerBottomSheet.show(
        context,
        config: MediaPickerConfig.chat(
          onNavigateToPreview: (files) async {
            final r = await context.push(
              AppRoutes.mediaPreview,
              extra: {
                'files': files,
                'source': MediaPreviewSource.gallery,
                'mediaFlow': MediaFlow.chat,
              },
            );
            if (r == null || r is! Map) return null;
            final resultFiles = (r['files'] as List?)?.cast<XFile>() ?? [];
            final resultCaptions = (r['captions'] as List?)?.cast<String>();
            final resultThumbs = r['videoThumbnails'] as Map<int, String>?;
            return MediaPickerPreviewResult(
              files: resultFiles,
              captions: resultCaptions,
              videoThumbnails: resultThumbs,
            );
          },
        ),
      );

      setState(() => _isPickerOpen = false);

      if (result == null || result.files.isEmpty) {
        return;
      }

      assets = result.files;
      captions = result.captions;
      videoThumbnails = result.videoThumbnails;
      isHd = result.isHd;
    } catch (e, stack) {
      debugPrint('[ChatScreen] Error showing gallery picker: $e\n$stack');
      if (_s.mounted) {
        ScaffoldMessenger.of(_s.context).showSnackBar(
          SnackBar(
            content: Text(_s.context.l10n.failedToOpenGalleryWithError('$e')),
          ),
        );
      }
      return;
    }

    for (int i = 0; i < assets.length; i++) {
      if (!_s.mounted) break;
      final xFile = assets[i];
      final path = xFile.path;
      if (path.isEmpty) continue;
      final file = await _waitForPreviewMediaFile(path);
      if (file == null) {
        _showMediaPrepareFailedSnack();
        continue;
      }
      final sniffed = await ChatFileSniffer.sniff(
        filePath: path,
        filename: xFile.name,
      );
      if (sniffed.kind != SniffedFileKind.image &&
          sniffed.kind != SniffedFileKind.video) {
        continue;
      }
      final isVideo = sniffed.kind == SniffedFileKind.video;
      final mimeType = sniffed.contentType;
      final fallbackName =
          '${isVideo ? 'media_video' : 'media_image'}_${DateTime.now().millisecondsSinceEpoch}_$i';
      final uploadFilename = _normalizeFilenameExtension(
        xFile.name.isNotEmpty ? xFile.name : fallbackName,
        mimeType,
      );
      final mediaMetadata = _buildChatMediaMetadata(
        originalFilename: uploadFilename,
        contentType: mimeType,
        fileSize: await file.length(),
      );

      String? localThumb;
      if (isVideo) {
        localThumb = await _generateVideoThumbnailJpeg(file.path);
        // Fallback to the editor's thumbnail if native thumbnail extraction fails.
        if (localThumb == null && videoThumbnails != null) {
          localThumb = videoThumbnails[i];
        }
      } else {
        localThumb = await _generateImageThumbnailJpeg(file.path);
        if (localThumb == null && videoThumbnails != null) {
          localThumb = videoThumbnails[i];
        }
      }

      final itemCaption = captions != null && captions.length > i
          ? captions[i].trim()
          : '';

      await _queueOutgoingMediaMessage(
        filePath: file.path,
        uploadFilename: uploadFilename,
        caption: itemCaption,
        contentType: mimeType,
        messageType: isVideo ? MessageType.video : MessageType.image,
        mediaMetadata: mediaMetadata,
        localThumbnailPath: localThumb,
        isHd: isHd,
      );
      _s._scheduleAppendAutoScrollToBottom();
    }
  }

  // ignore: unused_element
  void _addOptimisticMediaMessage({
    required MessageType type,
    required String localPath,
    required String text,
    required String uploadKey,
    Map<String, String>? mediaMetadata,
    Map<String, dynamic>? extraData,
  }) {
    final sentMessage = ChatMessage(
      text: text,
      isMe: true,
      time: DateTime.now(),
      type: type,
      mediaMetadata: mediaMetadata,
      data: {
        'path': localPath,
        'thumbnail': null,
        'uploading': true,
        'uploadKey': uploadKey,
        ...?extraData,
      },
    );
    _chatSn.appendOutgoingMessage(sentMessage);
  }

  // ignore: unused_element
  Future<void> _uploadAndUpdateMediaMessage({
    required String filePath,
    required String uploadFilename,
    required String caption,
    required String contentType,
    required MessageType messageType,
    required String uploadKey,
    required Map<String, String> mediaMetadata,
    bool isHd = false,
  }) async {
    var effectiveMessageType = messageType;
    var effectiveContentType = contentType;

    // Safety: if something looks like a video, force correct type/contentType.
    if (effectiveMessageType == MessageType.image &&
        _looksLikeVideoPath(filePath)) {
      effectiveMessageType = MessageType.video;
      effectiveContentType = _contentTypeFromPath(
        uploadFilename.isNotEmpty ? uploadFilename : filePath,
        isVideo: true,
      );
    }

    try {
      await BackgroundMediaQueue.instance.acquireServerProcessingHold(
        phase: 'chat_media',
      );
    } catch (e) {
      debugPrint('[ChatScreen] Failed to acquire hold: $e');
      if (!_s.mounted) return;
      final idx = _msg.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
      if (idx >= 0) {
        final existing = _msg[idx];
        _chatSn.updateMessageAt(
          idx,
          existing.copyWith(
            type: effectiveMessageType,
            mediaMetadata: mediaMetadata,
            data: {
              'path': filePath,
              'thumbnail': null,
              'uploadKey': uploadKey,
              'uploadFailed': true,
              'uploadError': _s.context.l10n.chatUploadStartFailed,
              'uploadFilename': uploadFilename,
              'uploadContentType': effectiveContentType,
            },
          ),
        );
        ScaffoldMessenger.of(_s.context).showSnackBar(
          SnackBar(
            content: Text(_s.context.l10n.chatUploadStartFailed),
            action: SnackBarAction(
              label: _s.context.l10n.retry,
              onPressed: () => _retryUploadMediaMessage(uploadKey),
            ),
          ),
        );
      }
      return;
    }

    try {
      // Wait for any background export to finish
      await MediaExportTracker.waitFor(filePath);

      // Compress before upload if applicable
      String uploadPath = filePath;
      String uploadContentType = effectiveContentType;
      final queue = BackgroundMediaQueue.instance;

      if (effectiveMessageType == MessageType.image) {
        try {
          String? compressedPath;
          final task = await queue.enqueueProcessing(
            tag: 'chat_compress',
            execute: (onProgress) async {
              final result = await ImageCompressionService.compressForChat(
                filePath,
                isHd: isHd,
              );
              compressedPath = result.path;
              return ProcessingResult(outputPath: result.path);
            },
          );
          final completed = await queue.awaitTask(task.id);
          if (completed.status == MediaTaskStatus.completed &&
              compressedPath != null) {
            uploadPath = compressedPath!;
          }
          if (uploadContentType == 'image/heic' ||
              uploadContentType == 'image/heif') {
            uploadContentType = 'image/jpeg';
          }
        } catch (e) {
          debugPrint(
            '[ChatScreen] Image compression failed, using original: $e',
          );
        }
      } else if (effectiveMessageType == MessageType.video &&
          !MediaExportTracker.wasProcessed(filePath)) {
        final videoFile = File(filePath);
        final videoSize = await videoFile.length();
        const maxSkipSize = 5 * 1024 * 1024; // 5 MB
        if (isHd || videoSize >= maxSkipSize) {
          try {
            String? compressedPath;
            final task = await queue.enqueueProcessing(
              tag: 'chat_compress',
              execute: (onProgress) async {
                final (
                  file,
                  error,
                ) = await VideoCompressionService.compressForChat(
                  filePath,
                  isHd: isHd,
                  onProgress: onProgress,
                );
                if (error != null) {
                  return ProcessingResult(error: error);
                }
                compressedPath = file?.path;
                return ProcessingResult(outputPath: file?.path);
              },
            );
            final completed = await queue.awaitTask(task.id);
            if (completed.status == MediaTaskStatus.completed &&
                compressedPath != null) {
              uploadPath = compressedPath!;
            }
          } catch (e) {
            debugPrint(
              '[ChatScreen] Video compression failed, using original: $e',
            );
          }
        }
      }

      // Generate/upload thumbnails client-side for images & videos.
      String? localThumbPath;
      if (effectiveMessageType == MessageType.video ||
          effectiveMessageType == MessageType.image) {
        final idx0 = _msg.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
        String? existingThumb;
        if (idx0 >= 0) {
          final d = _msg[idx0].data;
          final t = d != null ? d['thumbnail'] : null;
          if (t is String) existingThumb = t;
        }
        if (existingThumb != null &&
            existingThumb.isNotEmpty &&
            !existingThumb.startsWith('http')) {
          localThumbPath = existingThumb;
        } else {
          if (effectiveMessageType == MessageType.video) {
            await MediaExportTracker.waitFor(filePath);
          }
          localThumbPath = effectiveMessageType == MessageType.video
              ? await _generateVideoThumbnailJpeg(filePath)
              : await _generateImageThumbnailJpeg(filePath);
        }
      }

      final result = await _uploadMediaFile(
        filePath: uploadPath,
        filename: uploadFilename,
        contentType: uploadContentType,
        messageType: effectiveMessageType,
        onProgress: (progress) {
          if (!_s.mounted) return;
          final i = _msg.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
          if (i < 0) return;
          final msg = _msg[i];
          final updatedData = <String, dynamic>{
            ...?msg.data,
            'uploadProgress': progress,
          };
          _chatSn.updateMessageAt(i, msg.copyWith(data: updatedData));
        },
      );
      if (!_s.mounted) return;
      final idx = _msg.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
      if (idx < 0) return;
      if (result.error == null && result.mediaUrl != null) {
        final normalizedMediaUrl =
            _ChatScreenState._normalizeMediaUrl(result.mediaUrl!) ?? result.mediaUrl!;
        String? uploadedThumbUrl;
        if (localThumbPath != null &&
            localThumbPath.isNotEmpty &&
            File(localThumbPath).existsSync()) {
          final thumbName =
              'thumb_${DateTime.now().microsecondsSinceEpoch}.jpg';
          final thumbUpload = await _uploadMediaFile(
            filePath: localThumbPath,
            filename: thumbName,
            contentType: 'image/jpeg',
            messageType: MessageType.image,
          );
          if (thumbUpload.error == null && thumbUpload.mediaUrl != null) {
            uploadedThumbUrl = thumbUpload.mediaUrl;
          }
        }

        // Prefer separately uploaded thumbnail; fall back safely.
        String? normalizedThumbUrl = _ChatScreenState._normalizeMediaUrl(uploadedThumbUrl);
        if (normalizedThumbUrl == null || normalizedThumbUrl.isEmpty) {
          if (effectiveMessageType == MessageType.image) {
            normalizedThumbUrl = normalizedMediaUrl; // image is safe fallback
          } else {
            normalizedThumbUrl = null; // never use mp4 as thumbnail
          }
        }
        final nextData = <String, dynamic>{
          'path': normalizedMediaUrl,
          'thumbnail': normalizedThumbUrl,
        };
        final existing = _msg[idx];
        final updated = existing.copyWith(
          type: effectiveMessageType,
          data: nextData,
          mediaMetadata: mediaMetadata,
        );
        _chatSn.updateMessageAt(idx, updated);
        final cid = _effectiveConversationId;
        if (cid != null) {
          ref
              .read(chatRepositoryProvider)
              .sendMessage(
                conversationId: cid,
                content: caption.trim(),
                messageType: _ChatScreenState._toProtoMessageType(effectiveMessageType),
                mediaUrl: normalizedMediaUrl,
                mediaThumbnailUrl: normalizedThumbUrl,
                mediaMetadata: mediaMetadata,
              )
              .then((sendResult) {
                if (!_s.mounted) return;
                if (sendResult.isSuccess &&
                    sendResult.data != null &&
                    sendResult.data!.hasMessage()) {
                  _chatSn.reconcileOutgoingMessageWithServerMessage(
                    optimistic: updated,
                    serverMessage: sendResult.data!.message,
                  );
                  return;
                }
                if (!sendResult.isSuccess && idx < _msg.length) {
                  final existing = _msg[idx];
                  final updated = existing.copyWith(
                    data: {
                      ...?existing.data,
                      'path': normalizedMediaUrl,
                      'thumbnail': normalizedThumbUrl,
                      'sendFailed': true,
                    },
                    mediaMetadata: mediaMetadata,
                  );
                  _chatSn.updateMessageAt(idx, updated);
                  ScaffoldMessenger.of(_s.context).showSnackBar(
                    SnackBar(
                      content: Text(
                        sendResult.error ?? _s.context.l10n.messageSendFailed,
                      ),
                    ),
                  );
                }
              });
        }
      } else {
        // Phase 3: Keep message, mark upload failed, show reason + Retry.
        final existing = _msg[idx];
        final updated = existing.copyWith(
          type: effectiveMessageType,
          mediaMetadata: mediaMetadata,
          data: {
            'path': filePath,
            'thumbnail': null,
            'uploadKey': uploadKey,
            'uploadFailed': true,
            'uploadError': result.error ?? 'Upload failed',
            'uploadFilename': uploadFilename,
            'uploadContentType': effectiveContentType,
          },
        );
        _chatSn.updateMessageAt(idx, updated);
        final errorReason = result.error ?? _s.context.l10n.uploadFailed;
        if (_s.mounted) {
          ScaffoldMessenger.of(_s.context).showSnackBar(
            SnackBar(
              content: Text(_s.context.l10n.uploadFailedWithError(errorReason)),
              action: SnackBarAction(
                label: _s.context.l10n.retry,
                onPressed: () => _retryUploadMediaMessage(uploadKey),
              ),
            ),
          );
        }
      }
      _s._scheduleScrollToBottom();
    } finally {
      BackgroundMediaQueue.instance.releaseServerProcessingHold();
    }
  }

  void _retryUploadMediaMessage(String uploadKey) {
    final idx = _msg.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
    if (idx < 0) return;
    _retryQueuedMessage(_msg[idx]);
  }

  Future<void> _handleCamera() async {
    if (_effectiveConversationId == null &&
        (widget.args.otherUserId?.trim().isEmpty ?? true)) {
      return;
    }
    final CameraCaptureResult? result = await context.push<CameraCaptureResult>(
      AppRoutes.camera,
      extra: {
        'mediaFlow': MediaFlow.chat,
        'pickerRequestType': RequestType.common,
      },
    );
    if (result == null || !_s.mounted) return;

    final files = result.files;
    if (files.isEmpty) return;

    final captions = result.captions;
    final videoThumbnails = result.videoThumbnails;

    for (int i = 0; i < files.length; i++) {
      final file = files[i];
      if (!_s.mounted) break;
      final readyFile = await _waitForPreviewMediaFile(file.path);
      if (readyFile == null) {
        _showMediaPrepareFailedSnack();
        continue;
      }
      final sniffed = await ChatFileSniffer.sniff(
        filePath: file.path,
        filename: file.name,
      );

      if (sniffed.kind != SniffedFileKind.image &&
          sniffed.kind != SniffedFileKind.video) {
        if (_s.mounted) {
          ScaffoldMessenger.of(_s.context).showSnackBar(
            SnackBar(content: Text(_s.context.l10n.unsupportedMediaType)),
          );
        }
        continue;
      }

      final actualIsVideo = sniffed.kind == SniffedFileKind.video;
      final mimeType = sniffed.contentType;
      final ext = _preferredExtensionForContentType(mimeType).isNotEmpty
          ? _preferredExtensionForContentType(mimeType)
          : (actualIsVideo ? '.mp4' : '.jpg');
      final rawName = file.name.isNotEmpty
          ? file.name
          : 'camera_${DateTime.now().millisecondsSinceEpoch}$ext';
      final uploadFilename = _normalizeFilenameExtension(rawName, mimeType);
      final caption = captions != null && captions.length > i
          ? captions[i].trim()
          : '';
      final mediaMetadata = _buildChatMediaMetadata(
        originalFilename: uploadFilename,
        contentType: mimeType,
        fileSize: await readyFile.length(),
      );
      String? localThumb;
      if (actualIsVideo) {
        localThumb = await _generateVideoThumbnailJpeg(file.path);
        if (localThumb == null && videoThumbnails != null) {
          localThumb = videoThumbnails[i];
        }
      } else {
        localThumb = await _generateImageThumbnailJpeg(file.path);
      }
      await _queueOutgoingMediaMessage(
        filePath: file.path,
        uploadFilename: uploadFilename,
        caption: caption,
        contentType: mimeType,
        messageType: actualIsVideo ? MessageType.video : MessageType.image,
        mediaMetadata: mediaMetadata,
        localThumbnailPath: localThumb,
      );
      _s._scheduleAppendAutoScrollToBottom();
    }
  }

  static String _geoUrl(double lat, double lng, {String? label}) {
    final q = (label == null || label.trim().isEmpty)
        ? ''
        : '?q=${Uri.encodeComponent(label.trim())}';
    return 'geo:$lat,$lng$q';
  }

  static ({double? lat, double? lng, String? label}) _parseGeoUrl(String? geo) {
    if (geo == null || geo.isEmpty) return (lat: null, lng: null, label: null);
    if (!geo.startsWith('geo:')) return (lat: null, lng: null, label: null);
    final noScheme = geo.substring('geo:'.length);
    final parts = noScheme.split('?');
    final coords = parts.first.split(',');
    if (coords.length < 2) return (lat: null, lng: null, label: null);
    final lat = double.tryParse(coords[0]);
    final lng = double.tryParse(coords[1]);
    String? label;
    if (parts.length > 1) {
      final qp = Uri.splitQueryString(parts.sublist(1).join('?'));
      label = qp['q'];
    }
    return (lat: lat, lng: lng, label: label);
  }

  Future<void> _sendPickedLocation(SharedLocationPickerResult picked) async {
    final lat = picked.latitude;
    final lng = picked.longitude;
    final address = picked.preciseDisplayLabel.trim();
    final name = address.isNotEmpty ? address : picked.displayLabel.trim();
    final placeId = picked.placeId;
    final thumbPath = picked.snapshotPath;

    final label = address.isNotEmpty ? address : name;
    final geo = _geoUrl(lat, lng, label: label);

    await _s._sendMessage(
      address.isNotEmpty ? address : label,
      type: MessageType.location,
      data: {
        'lat': lat,
        'lon': lng,
        'name': name,
        'address': address.isNotEmpty ? address : label,
        'placeId': placeId,
        'geo': geo,
        'thumbnail': thumbPath,
      },
      mediaUrl: geo,
    );
  }

  Future<void> _handleLocation() async {
    if (!_s.mounted) return;
    final picked = await context.push<SharedLocationPickerResult>(
      AppRoutes.chatLocationPicker,
    );
    if (!_s.mounted || picked == null) return;
    await _sendPickedLocation(picked);
  }

  Future<void> _handleFile() async {
    if (_effectiveConversationId == null &&
        (widget.args.otherUserId?.trim().isEmpty ?? true)) {
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: const BoxDecoration(
            color: Color(0xFFF2F5F8),
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.chooseDocument,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    _buildDocumentOption(
                      title: context.l10n.chooseFromFiles,
                      icon: Iconsax.document_copy,
                      onTap: () {
                        Navigator.pop(context);
                        _pickAndSendFiles();
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: Colors.grey.withValues(alpha: 0.1),
                    ),
                    _buildDocumentOption(
                      title: context.l10n.choosePhotoOrVideo,
                      icon: Iconsax.gallery_copy,
                      onTap: () {
                        Navigator.pop(context);
                        _handleGallery();
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentOption({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
          Icon(icon, color: const Color(0xFF262A30), size: 28),
        ],
      ),
    );
  }

  Future<void> _pickAndSendFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null || result.files.isEmpty) return;
    const kMaxBatch = 10;
    final allFiles = result.files
        .where((f) => f.path != null && f.path!.isNotEmpty)
        .take(kMaxBatch)
        .toList();

    if (allFiles.isEmpty) return;

    // Separate media files that can be previewed from other documents
    final List<XFile> previewableMedia = [];
    final List<PlatformFile> otherDocuments = [];

    for (final f in allFiles) {
      final path = f.path!.toLowerCase();
      final isMedia =
          path.endsWith('.jpg') ||
          path.endsWith('.jpeg') ||
          path.endsWith('.png') ||
          path.endsWith('.webp') ||
          path.endsWith('.heic') ||
          path.endsWith('.mp4') ||
          path.endsWith('.mov') ||
          path.endsWith('.avi');

      if (isMedia) {
        previewableMedia.add(XFile(f.path!));
      } else {
        otherDocuments.add(f);
      }
    }

    // Handle previewable media
    if (previewableMedia.isNotEmpty) {
      if (!_s.mounted) return;
      final previewResult = await _s.context.push(
        AppRoutes.mediaPreview,
        extra: {
          'files': previewableMedia,
          'isDocument': true,
          'source': MediaPreviewSource.document,
          'mediaFlow': MediaFlow.chat,
        },
      );

      if (previewResult != null && _s.mounted && previewResult is Map) {
        final files = (previewResult['files'] as List).cast<XFile>();
        final captions = (previewResult['captions'] as List?)?.cast<String>();
        final videoThumbnails =
            previewResult['videoThumbnails'] as Map<int, String>?;
        final source = previewResult['source'] as MediaPreviewSource?;
        final isDocSource = source == MediaPreviewSource.document;

        // Send these as media messages but with file treatment if needed?
        // Actually, user said "select the document should also show media preview".
        // Usually, in WhatsApp, sending as document sends as document even if it's an image.
        // But for UI preview, we go to preview screen.
        for (int i = 0; i < files.length; i++) {
          final file = files[i];
          final caption = captions != null && captions.length > i
              ? captions[i].trim()
              : '';
          final readyFile = await _waitForPreviewMediaFile(file.path);
          if (readyFile == null) {
            _showMediaPrepareFailedSnack();
            continue;
          }

          final sniffed = await ChatFileSniffer.sniff(
            filePath: file.path,
            filename: file.name,
          );

          final isVideo = sniffed.kind == SniffedFileKind.video;
          final uploadFilename = _normalizeFilenameExtension(
            file.name,
            sniffed.contentType,
          );
          final mediaMetadata = _buildChatMediaMetadata(
            originalFilename: uploadFilename,
            contentType: sniffed.contentType,
            fileSize: await readyFile.length(),
          );
          String? localThumb;
          if (isVideo) {
            localThumb = await _generateVideoThumbnailJpeg(file.path);
            if (localThumb == null && videoThumbnails != null) {
              localThumb = videoThumbnails[i];
            }
          } else {
            localThumb = await _generateImageThumbnailJpeg(file.path);
          }

          await _queueOutgoingMediaMessage(
            filePath: file.path,
            uploadFilename: uploadFilename,
            caption: caption,
            contentType: sniffed.contentType,
            messageType: isDocSource
                ? MessageType.file
                : (isVideo ? MessageType.video : MessageType.image),
            mediaMetadata: mediaMetadata,
            localThumbnailPath: localThumb,
          );
        }
      }
    }

    // Handle other documents (send directly)
    if (otherDocuments.isNotEmpty) {
      if (!_s.mounted) return;
      setState(() {
        _isSendingMedia = true;
        _sendingMediaTotal = otherDocuments.length;
        _sendingMediaCurrent = 0;
      });

      for (int i = 0; i < otherDocuments.length; i++) {
        if (!_s.mounted) break;
        setState(() => _sendingMediaCurrent = i + 1);
        final file = otherDocuments[i];
        final path = file.path!;
        final sniffed = await ChatFileSniffer.sniff(
          filePath: path,
          filename: file.name,
          forceMessageType: MessageType.file,
        );
        final contentType = sniffed.contentType;
        if (!ChatFileSniffer.allowedContentTypes.contains(contentType)) {
          if (_s.mounted) {
            ScaffoldMessenger.of(_s.context).showSnackBar(
              SnackBar(
                content: Text(
                  _s.context.l10n.unsupportedFileTypeWithName(file.name),
                ),
              ),
            );
          }
          continue;
        }
        final mediaMetadata = _buildChatMediaMetadata(
          originalFilename: file.name,
          contentType: contentType,
          fileSize: file.size,
        );
        await _queueOutgoingMediaMessage(
          filePath: path,
          uploadFilename: file.name,
          caption: '',
          contentType: contentType,
          messageType: MessageType.file,
          mediaMetadata: mediaMetadata,
        );
        _s._scheduleAppendAutoScrollToBottom();
      }
      if (_s.mounted) setState(() => _isSendingMedia = false);
    }
  }

}
