import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/chat_route_args.dart';
import '../../../../l10n/app_localizations.dart';

import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;
import 'package:vihi/features/chat/domain/media_export_tracker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/services/image_compression_service.dart';
import '../../../video_editor/data/native_export_config.dart';
import '../../../video_editor/data/video_export_service.dart';
import '../../../video_editor/domain/video_editor_composition.dart';
import '../../../video_editor/domain/video_segment.dart';

import '../../../../shared/widgets/app_snackbar.dart';
import '../../domain/entities/chat_media_item.dart';
import '../../domain/entities/chat_message.dart';
import '../chat_stream_connection.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../media/chat_file_sniffer.dart';
import '../widgets/chat_input_widgets.dart';
import 'media_preview_screen.dart';
import '../widgets/dialogs/cancel_job_bottom_sheet.dart';
import '../widgets/job_ribbon.dart';
import '../widgets/dialogs/happy_code_dialog.dart';
import '../widgets/dialogs/hire_dialog.dart';
import '../widgets/dialogs/job_details_dialog.dart';
import '../widgets/dialogs/job_offer_dialog.dart';

import '../widgets/dialogs/rating_dialog.dart';
import '../widgets/dialogs/report_block_dialogs.dart';
import '../widgets/dialogs/schedule_dialog.dart';
import '../widgets/dialogs/verification_dialog.dart';

import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../shared/widgets/media_picker/media_picker_result.dart';
import '../widgets/message_bubbles/file_message_bubble.dart';
import '../providers/chat_job_ribbon_provider.dart';
import '../providers/chat_peer_resolver.dart';
import '../providers/chat_providers.dart';
import '../providers/in_app_chat_notification_provider.dart';
import '../providers/inbox_state_notifier.dart';
import '../providers/presence_store.dart';
import '../../domain/presence_state.dart';
import '../widgets/message_bubbles/image_message_bubble.dart';
import '../widgets/message_bubbles/location_message_bubble.dart';
import '../widgets/message_bubbles/misc_message_bubbles.dart';
import '../widgets/message_bubbles/schedule_message_bubble.dart';
import '../widgets/message_bubbles/video_message_bubble.dart';
import '../widgets/message_bubbles/video_share_message_bubble.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/chat_repository.dart';
import '../../../../core/network/media_token_provider.dart';
import '../../../job/data/repositories/job_repository.dart';
import '../../../job/presentation/providers/job_providers.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';
import '../../../profile/presentation/providers/user_job_done_videos_list_provider.dart';
import '../../../profile/presentation/providers/user_job_posted_videos_list_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final ChatRouteArgs args;

  const ChatScreen({super.key, required this.args});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

Future<void> _openLocationInExternalApps({
  required double lat,
  required double lon,
  required String label,
}) async {
  final safeLabel = label.trim().isEmpty ? 'Location' : label.trim();
  final encodedLabel = Uri.encodeComponent(safeLabel);

  // Android: geo: intent typically triggers the system chooser for installed map/navigation apps.
  final geoUri = Uri.parse('geo:$lat,$lon?q=$lat,$lon($encodedLabel)');

  // Cross-platform fallback: https URL that many apps can handle.
  final httpsUri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=$lat,$lon',
  );

  if (Platform.isAndroid) {
    if (await canLaunchUrl(geoUri)) {
      final ok = await launchUrl(
        geoUri,
        mode: LaunchMode.externalNonBrowserApplication,
      );
      if (ok) return;
    }
  }

  if (await canLaunchUrl(httpsUri)) {
    await launchUrl(httpsUri, mode: LaunchMode.externalApplication);
  }
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  /// Max messages kept in view to avoid unbounded growth in long-running chats.
  static const int _kMaxMessagesInView = 500;
  static const int _kInitialPageSize = 50;

  final TextEditingController _textController = TextEditingController();
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
      ItemPositionsListener.create();
  final List<ChatMessage> _messages = [];

  /// Cached for use in stream callback and dispose (ref is unsafe after unmount).
  ChatMessagesCacheNotifier? _cacheNotifier;
  CurrentOpenChatNotifier? _openChatNotifier;
  String _cachedCurrentUserId = '';

  // Unread divider + viewport-based read marking
  Timer? _markReadDebounce;
  int _latestSeenUnreadIndex = -1;
  String? _latestSeenUnreadMessageId;
  int _lastMarkedUpToIndex = -1;
  bool _markReadInFlight = false;

  bool _userScrolledManually = false;
  bool _listInitialized = false;
  int _initialItemIndex = 0;
  double _initialAlignment = 1.0;

  static const int _kHeaderItems = 1; // top loading/spacer row

  int? _firstUnreadIndex() {
    for (int i = 0; i < _messages.length; i++) {
      final m = _messages[i];
      if (m.isMe) continue;
      final id = m.id;
      if (id == null || id.isEmpty) continue;
      if (!m.readByMe) return i;
    }
    return null;
  }

  int _totalListItemCount() {
    final dividerIdx = _firstUnreadIndex();
    return _kHeaderItems + _messages.length + (dividerIdx != null ? 1 : 0);
  }

  int _virtualIndexForMessageIndex(int messageIndex) {
    final dividerIdx = _firstUnreadIndex();
    final shift = (dividerIdx != null && messageIndex >= dividerIdx) ? 1 : 0;
    return _kHeaderItems + messageIndex + shift;
  }

  int? _messageIndexForVirtualIndex(int virtualIndex) {
    final idx = virtualIndex - _kHeaderItems;
    if (idx < 0) return null;
    final dividerIdx = _firstUnreadIndex();
    if (dividerIdx == null) {
      if (idx >= _messages.length) return null;
      return idx;
    }
    if (idx == dividerIdx) return null; // divider row
    final msgIdx = idx > dividerIdx ? idx - 1 : idx;
    if (msgIdx < 0 || msgIdx >= _messages.length) return null;
    return msgIdx;
  }

  bool _isAtBottom() {
    if (!_itemScrollController.isAttached) return true;
    final last = _totalListItemCount() - 1;
    if (last < 0) return true;
    final positions = _itemPositionsListener.itemPositions.value;
    for (final p in positions) {
      if (p.index == last && p.itemTrailingEdge >= 0.95) return true;
    }
    return false;
  }

  void _ensureInitialListPosition() {
    if (_listInitialized) return;
    if (_messages.isEmpty) {
      _initialItemIndex = 0;
      _initialAlignment = 1.0;
      _listInitialized = true;
      return;
    }
    final unreadIdx = _firstUnreadIndex();
    if (unreadIdx != null) {
      _initialItemIndex = _kHeaderItems + unreadIdx; // divider row index
      _initialAlignment = 0.15;
    } else {
      _initialItemIndex = _totalListItemCount() - 1; // last message
      _initialAlignment = 1.0;
    }
    _listInitialized = true;
  }

  List<ChatMessage> _trimToLastChunk(List<ChatMessage> list) {
    if (list.length <= _kInitialPageSize) return list;
    return list.sublist(list.length - _kInitialPageSize);
  }

  bool _loadedFromApi = false;
  bool _isLoadingMessagesInBackground = false;
  int _olderPageLoaded = 1;
  bool _hasMoreOlder = true;
  bool _isLoadingOlder = false;
  StreamSubscription<ChatStreamMessageEvent>? _streamSubscription;
  StreamSubscription<void>? _reconnectedSubscription;

  /// Resolved from getOrCreateConversation when opening by otherUserId (e.g. from profile).
  String? _resolvedConversationId;
  bool _resolveConversationInProgress = false;
  String? _resolveConversationError;

  /// When set (e.g. from "Share to ViHi chat"), send one VIDEO_SHARE once conversation is ready.
  String? _pendingShareVideoId;

  /// Display name, userId, and avatar of the other participant — set in build() via ref.watch.
  /// All methods that need the peer details access these instead of calling ref.read.
  String _peerDisplayName = '';
  String _peerUserId = '';
  String? _peerAvatarUrl;

  bool _showAttributes = false;
  bool _isTyping = false;
  bool _isHired = false;
  bool _jobInProgress = false;
  final bool _isJobSeeker = false;
  bool _isJobCompleted = false;
  bool _isPickerOpen = false;

  /// Index for job ribbon carousel when multiple items.
  int _ribbonIndex = 0;

  /// True while one or more media uploads are in progress.
  bool _isSendingMedia = false;
  int _sendingMediaCurrent = 0;
  int _sendingMediaTotal = 0;
  final Set<String> _preloadedVideoIds = <String>{};

  // Defensive normalization for already-stored bad URLs (e.g. https://https://...).
  static String? _normalizeMediaUrl(String? url) {
    if (url == null || url.isEmpty) return url;
    if (url.startsWith('https://https://')) {
      return 'https://${url.substring('https://https://'.length)}';
    }
    if (url.startsWith('http://http://')) {
      return 'http://${url.substring('http://http://'.length)}';
    }
    return url;
  }

  void _preloadHlsForMessage(ChatMessage msg) {
    final directPath = (msg.data?['path'] as String?)?.trim() ?? '';
    if (directPath.contains('.m3u8')) {
      unawaited(
        ref.read(videoPlaybackPreloadServiceProvider).preloadResolvedUrls([
          directPath,
        ], max: 1),
      );
    }
    final sharedId = (msg.data?['video_share_id'] as String?)?.trim() ?? '';
    if (sharedId.isEmpty || _preloadedVideoIds.contains(sharedId)) return;
    _preloadedVideoIds.add(sharedId);
    unawaited(
      ref.read(videoPlaybackPreloadServiceProvider).preloadByVideoIds([
        sharedId,
      ], max: 1),
    );
  }

  /// Effective conversation id: from widget args (inbox) or resolved (profile/deep link).
  String? get _effectiveConversationId =>
      widget.args.conversationId ?? _resolvedConversationId;

  /// Cache key for messages: conversationId or "user:$otherUserId" before resolve.
  String? get _effectiveCacheKey {
    final cid = _effectiveConversationId;
    if (cid != null) return cid;
    final uid = widget.args.otherUserId?.trim();
    if (uid != null && uid.isNotEmpty) return 'user:$uid';
    return null;
  }

  @override
  void initState() {
    super.initState();
    final shareId = widget.args.shareVideoId?.trim();
    _pendingShareVideoId = shareId != null && shareId.isNotEmpty ? shareId : null;
    // Job flow: when jobId is present, job ribbons are shown.
    if (widget.args.jobId != null && widget.args.jobId!.trim().isNotEmpty) {
      _isHired = true;
    }

    _textController.addListener(_onTextChanged);
    _itemPositionsListener.itemPositions.addListener(_maybeLoadOlderOnScroll);

    // Defer provider updates to avoid "modify provider during build" (run after first frame).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(currentOpenChatNotifierProvider.notifier)
          .setOpenChat(
            conversationId: widget.args.conversationId,
            otherUserId: widget.args.otherUserId?.trim().isNotEmpty == true
                ? widget.args.otherUserId!.trim()
                : null,
          );
      final pending = ref.read(inAppChatNotificationNotifierProvider);
      if (pending != null) {
        final sameConv =
            widget.args.conversationId != null &&
            widget.args.conversationId == pending.conversationId;
        final sameUser =
            widget.args.otherUserId?.trim().isNotEmpty == true &&
            widget.args.otherUserId!.trim() == pending.senderId;
        if (sameConv || sameUser) {
          ref.read(inAppChatNotificationNotifierProvider.notifier).clear();
        }
      }
    });

    if (widget.args.conversationId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _hydrateFromCacheThenLoad();
        _flushPendingShareVideo();
      });
    } else if (widget.args.otherUserId != null &&
        widget.args.otherUserId!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _resolveConversationAndLoadMessages();
      });
    }
  }

  void _flushPendingShareVideo() {
    final videoId = _pendingShareVideoId;
    if (videoId == null || videoId.isEmpty) return;
    if (_effectiveConversationId == null) return;
    _pendingShareVideoId = null;
    _sendMessage('', type: MessageType.videoShare, videoShareId: videoId);
  }

  /// Show cached messages immediately, then fetch in background (instant UI).
  void _hydrateFromCacheThenLoad() {
    final key = _effectiveCacheKey;
    if (key != null && mounted) {
      final cached = ref.read(conversationMessagesProvider(key));
      if (cached.isNotEmpty) {
        setState(() {
          _messages.clear();
          _messages.addAll(_trimToLastChunk(cached));
          _ensureInitialListPosition();
        });
      }
    }
    _loadMessagesFromApi();
  }

  Future<void> _resolveConversationAndLoadMessages() async {
    final otherUserId = widget.args.otherUserId!.trim();
    if (_resolveConversationInProgress || otherUserId.isEmpty) return;
    // Hydrate from cache for "user:$otherUserId" so we show previous state immediately.
    final userKey = 'user:$otherUserId';
    if (mounted) {
      final cached = ref.read(conversationMessagesProvider(userKey));
      if (cached.isNotEmpty) {
        setState(() {
          _messages.clear();
          _messages.addAll(_trimToLastChunk(cached));
          _ensureInitialListPosition();
        });
      }
    }
    setState(() {
      _resolveConversationInProgress = true;
      _resolveConversationError = null;
    });
    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.getOrCreateConversation(otherUserId);
    if (!mounted) return;
    if (result.isSuccess && result.data != null) {
      final conv = result.data!.conversation;
      final cid = conv.id;
      ref.read(chatMessagesCacheProvider.notifier).copyKey(userKey, cid);
      setState(() {
        _resolvedConversationId = cid;
        _resolveConversationInProgress = false;
        _resolveConversationError = null;
        // Note: display name is now handled by ChatPeerResolverNotifier — no update here.
      });
      ref
          .read(currentOpenChatNotifierProvider.notifier)
          .setOpenChat(
            conversationId: cid,
            otherUserId: widget.args.otherUserId?.trim(),
          );
      _loadMessagesFromApi();
      _flushPendingShareVideo();
    } else {
      setState(() {
        _resolveConversationInProgress = false;
        _resolveConversationError =
            result.error ?? 'Could not start conversation';
      });
    }
  }

  void _onTextChanged() {
    setState(() {
      _isTyping = _textController.text.trim().isNotEmpty;
      if (_showAttributes && _textController.text.isNotEmpty) {
        _showAttributes = false;
      }
    });
  }

  @override
  void dispose() {
    // Use cached notifier; ref is unsafe in dispose.
    final openNotifier = _openChatNotifier;
    if (openNotifier != null) {
      Future.microtask(() => openNotifier.clear());
    }
    _itemPositionsListener.itemPositions.removeListener(
      _maybeLoadOlderOnScroll,
    );
    _streamSubscription?.cancel();
    _reconnectedSubscription?.cancel();
    _markReadDebounce?.cancel();
    _textController.dispose();
    super.dispose();
  }

  void _onUnreadMessageVisible(int index, ChatMessage msg) {
    if (msg.isMe) return;
    final id = msg.id;
    if (id == null || id.isEmpty) return;
    if (msg.readByMe) return;
    if (index <= _latestSeenUnreadIndex) return;

    _latestSeenUnreadIndex = index;
    _latestSeenUnreadMessageId = id;

    _markReadDebounce?.cancel();
    _markReadDebounce = Timer(const Duration(milliseconds: 450), () {
      _flushMarkReadUpTo();
    });
  }

  Future<void> _flushMarkReadUpTo() async {
    final cid = _effectiveConversationId;
    final msgId = _latestSeenUnreadMessageId;
    final upToIndex = _latestSeenUnreadIndex;
    if (cid == null || msgId == null || msgId.isEmpty) return;
    if (upToIndex <= _lastMarkedUpToIndex) return;
    if (_markReadInFlight) return;

    _markReadInFlight = true;
    try {
      // Server-side semantics: mark unread inbound messages up to (and including) msgId.
      await ref
          .read(chatRepositoryProvider)
          .markAsRead(conversationId: cid, messageId: msgId);
    } finally {
      _markReadInFlight = false;
    }

    if (!mounted) return;
    // Optimistically update local state so divider moves/disappears immediately.
    bool changed = false;
    final next = List<ChatMessage>.from(_messages);
    for (int i = 0; i <= upToIndex && i < next.length; i++) {
      final m = next[i];
      if (m.isMe) continue;
      final id = m.id;
      if (id == null || id.isEmpty) continue;
      if (m.readByMe) continue;
      next[i] = ChatMessage(
        id: m.id,
        text: m.text,
        isMe: m.isMe,
        time: m.time,
        type: m.type,
        data: m.data,
        readByMe: true,
      );
      changed = true;
    }
    if (!changed) return;

    setState(() {
      _messages
        ..clear()
        ..addAll(next);
      _lastMarkedUpToIndex = upToIndex;
    });
    final cacheKey = _effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .setMessages(cacheKey, List<ChatMessage>.from(_messages));
    }
  }

  void _refetchMessagesAfterReconnect() {
    if (_effectiveConversationId == null) return;
    _loadedFromApi = false;
    _loadMessagesFromApi();
  }

  /// Match our optimistic message (no server id) for stream echo replacement.
  static const int _kStreamEchoTimeWindowMs = 30000;

  void _onStreamMessage(ChatStreamMessageEvent event) {
    if (event.conversationId != _effectiveConversationId) return;
    if (event.message.id.isNotEmpty &&
        _messages.any((m) => m.id == event.message.id)) {
      return;
    }
    if (!mounted) return;
    // Use cached values; ref is unsafe in async/stream callbacks after unmount.
    final currentUserId = _cachedCurrentUserId;
    final cacheNotifier = _cacheNotifier;
    final msg = chatMessageFromProto(
      event.message,
      event.isFromMe,
      currentUserId: currentUserId,
    );

    // Phase 1: When server echoes our own message, replace the optimistic bubble instead of appending.
    if (event.isFromMe) {
      final proto = event.message;
      final serverTimeMs = proto.createdAt.toInt();
      for (int i = _messages.length - 1; i >= 0; i--) {
        final m = _messages[i];
        if (!m.isMe || m.id != null) continue;
        if (m.type != msg.type) continue;
        final mTimeMs = m.time.millisecondsSinceEpoch;
        if ((serverTimeMs - mTimeMs).abs() > _kStreamEchoTimeWindowMs) continue;
        final contentMatch = proto.content == (m.text ?? '');
        final mediaMatch =
            proto.mediaUrl.isNotEmpty &&
            (m.data?['path'] == proto.mediaUrl ||
                (m.text ?? '') == proto.content);
        if (msg.type == MessageType.text
            ? contentMatch
            : (mediaMatch || contentMatch)) {
          setState(() => _messages[i] = msg);
          final cacheKey = _effectiveCacheKey;
          if (cacheKey != null && cacheNotifier != null) {
            cacheNotifier.setMessages(
              cacheKey,
              List<ChatMessage>.from(_messages),
            );
          }
          if (event.isFromMe || _isAtBottom()) {
            _scrollToBottom();
          }
          return;
        }
      }
    }

    setState(() {
      _messages.add(msg);
      if (_messages.length > _kMaxMessagesInView) {
        _messages.removeRange(0, _messages.length - _kMaxMessagesInView);
      }
    });
    if (cacheNotifier != null) {
      cacheNotifier.appendMessage(event.conversationId, msg);
    }
    if (event.isFromMe || _isAtBottom()) {
      _scrollToBottom();
    }
  }

  static chatpb.MessageType _toProtoMessageType(MessageType t) {
    switch (t) {
      case MessageType.image:
        return chatpb.MessageType.MESSAGE_TYPE_IMAGE;
      case MessageType.video:
        return chatpb.MessageType.MESSAGE_TYPE_VIDEO;
      case MessageType.videoShare:
        return chatpb.MessageType.MESSAGE_TYPE_VIDEO_SHARE;
      case MessageType.file:
        return chatpb.MessageType.MESSAGE_TYPE_DOCUMENT;
      case MessageType.location:
        return chatpb.MessageType.MESSAGE_TYPE_LOCATION;
      default:
        return chatpb.MessageType.MESSAGE_TYPE_TEXT;
    }
  }

  void _sendMessage(
    String text, {
    MessageType type = MessageType.text,
    Map<String, dynamic>? data,
    String? mediaUrl,
    String? mediaThumbnailUrl,
    String? videoShareId,
  }) {
    final isVideoShare = type == MessageType.videoShare;
    if (!isVideoShare &&
        text.trim().isEmpty &&
        data == null &&
        mediaUrl == null) {
      return;
    }
    if (isVideoShare && (videoShareId == null || videoShareId.isEmpty)) {
      return;
    }

    final isFirstMessageSent = !_messages.any((m) => m.isMe);
    final conversationId = _effectiveConversationId;
    final normalizedMediaUrl = _normalizeMediaUrl(mediaUrl);
    final normalizedThumbUrl = _normalizeMediaUrl(mediaThumbnailUrl);
    final messageData = isVideoShare
        ? (data ?? {'video_share_id': videoShareId})
        : (data ??
              (normalizedMediaUrl != null
                  ? {
                      'path': normalizedMediaUrl,
                      'thumbnail': normalizedThumbUrl,
                    }
                  : null));
    final sentMessage = ChatMessage(
      text: text,
      isMe: true,
      time: DateTime.now(),
      type: type,
      data: messageData,
    );

    setState(() {
      _messages.add(sentMessage);
      _textController.clear();
      _isTyping = false;
      _showAttributes = false;
    });
    final cacheKey = _effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .appendMessage(cacheKey, sentMessage);
    }

    _scrollToBottom();

    if (conversationId != null) {
      ref
          .read(chatRepositoryProvider)
          .sendMessage(
            conversationId: conversationId,
            content: text,
            messageType: _toProtoMessageType(type),
            mediaUrl: normalizedMediaUrl,
            mediaThumbnailUrl: normalizedThumbUrl,
            videoShareId: isVideoShare ? videoShareId : null,
          )
          .then((result) {
            if (!result.isSuccess && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(result.error ?? 'Failed to send')),
              );
            }
          });
    }

    if (conversationId == null && isFirstMessageSent && _isJobSeeker) {
      _showAcceptOfferDialog();
    }

    // Demo auto-reply only when not in a real API conversation
    if (conversationId == null &&
        (text.toLowerCase().contains('fix') ||
            text.toLowerCase().contains('sink'))) {
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() {
          _messages.add(
            ChatMessage(
              text: 'I can definitely help with that. When are you available?',
              isMe: false,
              time: DateTime.now(),
              type: MessageType.text,
            ),
          );
        });
        _scrollToBottom();
      });
    }
  }

  /// [animated] false: jump to bottom immediately (use when opening chat so list doesn't scroll from top).
  void _scrollToBottom({bool animated = true}) {
    if (!_itemScrollController.isAttached) return;
    if (_messages.isEmpty) return;
    final targetIndex = _totalListItemCount() - 1;
    if (targetIndex < 0) return;
    if (animated) {
      _itemScrollController.scrollTo(
        index: targetIndex,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignment: 1.0,
      );
    } else {
      _itemScrollController.jumpTo(index: targetIndex, alignment: 1.0);
    }
  }

  /// Build list of image/video media items from current messages (for gallery).
  List<ChatMediaItem> _buildMediaItems() {
    final items = <ChatMediaItem>[];
    for (final m in _messages) {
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
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to open file: $e')));
    }
  }

  void _retrySendMediaMessage(ChatMessage msg) {
    if (msg.data?['sendFailed'] != true) return;
    final cid = _effectiveConversationId;
    if (cid == null) return;
    final path = msg.data?['path'] as String?;
    if (path == null || path.isEmpty) return;
    final idx = _messages.indexWhere((m) => m == msg);
    if (idx < 0) return;
    ref
        .read(chatRepositoryProvider)
        .sendMessage(
          conversationId: cid,
          content: msg.text ?? '',
          messageType: _toProtoMessageType(msg.type),
          mediaUrl: path,
          mediaThumbnailUrl: msg.data?['thumbnail'] as String?,
        )
        .then((result) {
          if (!mounted || idx >= _messages.length) return;
          if (result.isSuccess) {
            final existing = _messages[idx];
            final updated = ChatMessage(
              id: existing.id,
              text: existing.text,
              isMe: true,
              time: existing.time,
              type: existing.type,
              data:
                  (existing.data != null
                        ? Map<String, dynamic>.from(existing.data!)
                        : <String, dynamic>{})
                    ..remove('sendFailed'),
            );
            setState(() => _messages[idx] = updated);
            final cacheKey = _effectiveCacheKey;
            if (cacheKey != null) {
              ref
                  .read(chatMessagesCacheProvider.notifier)
                  .setMessages(cacheKey, List<ChatMessage>.from(_messages));
            }
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(result.error ?? 'Failed to send')),
            );
          }
        });
  }

  void _openMediaPreview(ChatMessage msg) {
    if (msg.type != MessageType.image && msg.type != MessageType.video) return;
    final items = _buildMediaItems();
    if (items.isEmpty) return;
    int index = 0;
    for (int i = 0; i < _messages.length; i++) {
      if (_messages[i] == msg) {
        int count = 0;
        for (int j = 0; j <= i; j++) {
          if (_messages[j].type == MessageType.image ||
              _messages[j].type == MessageType.video) {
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
      messageType: _toProtoMessageType(messageType),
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

  Future<({String? mediaUrl, String? thumbnailUrl, String? error})>
  _uploadReviewMediaFile({
    required String filePath,
    required String filename,
    required String contentType,
    required bool isVideo,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      return (mediaUrl: null, thumbnailUrl: null, error: 'File not found');
    }
    final fileSize = await file.length();
    final repo = ref.read(jobRepositoryProvider);
    final initResult = await repo.initiateReviewMediaUpload(
      filename: filename,
      fileSize: fileSize,
      contentType: contentType,
      isVideo: isVideo,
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
        tag: 'review_media',
      );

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
      final confirmResult = await repo.confirmReviewMediaUpload(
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
    } catch (e) {
      return (mediaUrl: null, thumbnailUrl: null, error: e.toString());
    }
  }

  Future<String?> _generateVideoThumbnailJpeg(String videoPath) async {
    try {
      final dir = await getTemporaryDirectory();
      final thumb = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: dir.path,
        imageFormat: ImageFormat.JPEG,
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

  Future<String?> _generateImageThumbnailJpeg(String imagePath) async {
    try {
      final dir = await getTemporaryDirectory();
      final target =
          '${dir.path}/thumb_${DateTime.now().microsecondsSinceEpoch}.jpg';
      final out = await FlutterImageCompress.compressAndGetFile(
        imagePath,
        target,
        format: CompressFormat.jpeg,
        quality: 75,
        minWidth: 480,
        minHeight: 480,
        // Do not preserve EXIF (privacy + smaller files).
        keepExif: false,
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

  /// Gallery: open gallery only for photos and videos; add optimistic bubble with loader, then upload.
  Future<void> _handleGallery() async {
    debugPrint('[ChatScreen] _handleGallery called');
    if (_effectiveConversationId == null) {
      debugPrint('[ChatScreen] _effectiveConversationId is null');
      return;
    }

    List<XFile> assets = [];
    String caption = '';
    List<String>? captions;
    Map<int, String>? videoThumbnails;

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
              extra: {'files': files, 'source': MediaPreviewSource.gallery},
            );
            if (r == null || r is! Map) return null;
            final resultFiles = (r['files'] as List?)?.cast<XFile>() ?? [];
            final resultCaptions = (r['captions'] as List?)?.cast<String>();
            final resultThumbs = r['videoThumbnails'] as Map<int, String>?;
            return MediaPickerPreviewResult(
              files: resultFiles,
              caption: r['caption'] as String? ?? '',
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
      caption = result.caption;
      captions = result.captions;
      videoThumbnails = result.videoThumbnails;
    } catch (e, stack) {
      debugPrint('[ChatScreen] Error showing gallery picker: $e\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to open gallery: $e')));
      }
      return;
    }

    // If we have distinct captions for items, stick to item-based sending.
    final usePerItemCaptions =
        captions != null && captions.length == assets.length;

    // Send global caption only if NOT using per-item captions and it's not empty
    if (!usePerItemCaptions && caption.trim().isNotEmpty) {
      _sendMessage(caption.trim());
    }

    for (int i = 0; i < assets.length; i++) {
      if (!mounted) break;
      final xFile = assets[i];
      final path = xFile.path;
      if (path.isEmpty) continue;
      final file = File(path);
      final pathExt = path.toLowerCase();
      final isVideo =
          pathExt.endsWith('.mp4') ||
          pathExt.endsWith('.mov') ||
          pathExt.endsWith('.avi');

      final mimeType = isVideo ? 'video/mp4' : 'image/jpeg';
      final ext = isVideo ? '.mp4' : '.jpg';
      final name =
          '${isVideo ? 'video' : 'image'}_${DateTime.now().millisecondsSinceEpoch}_$i$ext';

      final uploadKey =
          'upload_${file.path}_${DateTime.now().millisecondsSinceEpoch}_$i';

      String? localThumb;
      if (isVideo) {
        localThumb = await _generateVideoThumbnailJpeg(file.path);
        // Fallback to pre-generated thumb from editor if the path doesn't exist yet (background export)
        if (localThumb == null && videoThumbnails != null) {
          localThumb = videoThumbnails[i];
        }
      } else {
        localThumb = await _generateImageThumbnailJpeg(file.path);
        if (localThumb == null && videoThumbnails != null) {
          localThumb = videoThumbnails[i];
        }
      }

      String itemCaption = '';
      if (usePerItemCaptions) {
        itemCaption = captions[i];
      }

      _addOptimisticMediaMessage(
        type: isVideo ? MessageType.video : MessageType.image,
        localPath: file.path,
        text: itemCaption.isNotEmpty ? itemCaption : name,
        uploadKey: uploadKey,
        extraData: {
          ...?(localThumb == null ? null : {'thumbnail': localThumb}),
        },
      );
      _scrollToBottom();
      _uploadAndUpdateMediaMessage(
        filePath: file.path,
        filename: name,
        contentType: mimeType,
        messageType: isVideo ? MessageType.video : MessageType.image,
        uploadKey: uploadKey,
      );
    }
  }

  void _addOptimisticMediaMessage({
    required MessageType type,
    required String localPath,
    required String text,
    required String uploadKey,
    Map<String, dynamic>? extraData,
  }) {
    final sentMessage = ChatMessage(
      text: text,
      isMe: true,
      time: DateTime.now(),
      type: type,
      data: {
        'path': localPath,
        'thumbnail': null,
        'uploading': true,
        'uploadKey': uploadKey,
        ...?extraData,
      },
    );
    setState(() => _messages.add(sentMessage));
    final cacheKey = _effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .appendMessage(cacheKey, sentMessage);
    }
  }

  Future<void> _uploadAndUpdateMediaMessage({
    required String filePath,
    required String filename,
    required String contentType,
    required MessageType messageType,
    required String uploadKey,
    bool isHd = false,
  }) async {
    // Safety: if something looks like a video, force correct type/contentType.
    if (messageType == MessageType.image && _looksLikeVideoPath(filePath)) {
      messageType = MessageType.video;
      contentType = _contentTypeFromPath(
        filename.isNotEmpty ? filename : filePath,
        isVideo: true,
      );
    }

    try {
      await BackgroundMediaQueue.instance
          .acquireServerProcessingHold(phase: 'chat_media');
    } catch (e) {
      debugPrint('[ChatScreen] Failed to acquire hold: $e');
      if (!mounted) return;
      final idx = _messages.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
      if (idx >= 0) {
        final existing = _messages[idx];
        final existingData = existing.data;
        setState(() {
          _messages[idx] = ChatMessage(
            id: existing.id,
            text: existing.text,
            isMe: true,
            time: existing.time,
            type: messageType,
            data: {
              'path': filePath,
              'thumbnail': null,
              'uploadKey': uploadKey,
              'uploadFailed': true,
              'uploadError': 'Could not start upload. Please keep the app open and retry.',
              'uploadFilename': filename,
              'uploadContentType': contentType,
              if (messageType == MessageType.file) ...{
                'name': (existingData?['name'] as String?) ?? filename,
                if (existingData?['size'] != null) 'size': existingData?['size'],
              },
            },
          );
        });
        final cacheKey = _effectiveCacheKey;
        if (cacheKey != null) {
          ref
              .read(chatMessagesCacheProvider.notifier)
              .setMessages(cacheKey, List<ChatMessage>.from(_messages));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Could not start upload. Please keep the app open and retry.',
            ),
            action: SnackBarAction(
              label: 'Retry',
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
      String uploadContentType = contentType;
      final queue = BackgroundMediaQueue.instance;

      if (messageType == MessageType.image) {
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
        debugPrint('[ChatScreen] Image compression failed, using original: $e');
      }
    } else if (messageType == MessageType.video &&
        !MediaExportTracker.wasProcessed(filePath)) {
      final videoFile = File(filePath);
      final videoSize = await videoFile.length();
      const maxSkipSize = 5 * 1024 * 1024; // 5 MB
      if (isHd || videoSize >= maxSkipSize) {
        try {
          String? compressedPath;
          final config = isHd
              ? const NativeExportConfig.ultra()
              : const NativeExportConfig.balanced();
          final task = await queue.enqueueProcessing(
            tag: 'chat_compress',
            execute: (onProgress) async {
              final composition = VideoEditorComposition(
                segments: [
                  VideoSegment(
                    id: 'chat_compress_seg',
                    videoPath: filePath,
                  ),
                ],
              );
              final service = VideoExportService();
              final (file, error) = await service.exportWithConfig(
                composition,
                config: config,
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
    if (messageType == MessageType.video || messageType == MessageType.image) {
      final idx0 = _messages.indexWhere(
        (m) => m.data?['uploadKey'] == uploadKey,
      );
      String? existingThumb;
      if (idx0 >= 0) {
        final d = _messages[idx0].data;
        final t = d != null ? d['thumbnail'] : null;
        if (t is String) existingThumb = t;
      }
      if (existingThumb != null &&
          existingThumb.isNotEmpty &&
          !existingThumb.startsWith('http')) {
        localThumbPath = existingThumb;
      } else {
        if (messageType == MessageType.video) {
          await MediaExportTracker.waitFor(filePath);
        }
        localThumbPath = messageType == MessageType.video
            ? await _generateVideoThumbnailJpeg(filePath)
            : await _generateImageThumbnailJpeg(filePath);
      }
    }

    final result = await _uploadMediaFile(
      filePath: uploadPath,
      filename: filename,
      contentType: uploadContentType,
      messageType: messageType,
      onProgress: (progress) {
        if (!mounted) return;
        final i = _messages.indexWhere(
          (m) => m.data?['uploadKey'] == uploadKey,
        );
        if (i < 0) return;
        final msg = _messages[i];
        final updatedData = <String, dynamic>{...?msg.data, 'uploadProgress': progress};
        setState(() {
          _messages[i] = ChatMessage(
            id: msg.id,
            text: msg.text,
            isMe: msg.isMe,
            time: msg.time,
            type: msg.type,
            data: updatedData,
          );
        });
      },
    );
    if (!mounted) return;
    final idx = _messages.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
    if (idx < 0) return;
    if (result.error == null && result.mediaUrl != null) {
      final normalizedMediaUrl =
          _normalizeMediaUrl(result.mediaUrl!) ?? result.mediaUrl!;
      String? uploadedThumbUrl;
      if (localThumbPath != null &&
          localThumbPath.isNotEmpty &&
          File(localThumbPath).existsSync()) {
        final thumbName = 'thumb_${DateTime.now().microsecondsSinceEpoch}.jpg';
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
      String? normalizedThumbUrl = _normalizeMediaUrl(uploadedThumbUrl);
      if (normalizedThumbUrl == null || normalizedThumbUrl.isEmpty) {
        if (messageType == MessageType.image) {
          normalizedThumbUrl = normalizedMediaUrl; // image is safe fallback
        } else {
          normalizedThumbUrl = null; // never use mp4 as thumbnail
        }
      }
      final existingData = _messages[idx].data;
      final nextData = <String, dynamic>{
        'path': normalizedMediaUrl,
        'thumbnail': normalizedThumbUrl,
        if (messageType == MessageType.file) ...{
          'name': (existingData?['name'] as String?) ?? filename,
          if (existingData?['size'] != null) 'size': existingData?['size'],
        },
      };
      final updated = ChatMessage(
        id: _messages[idx].id,
        text: _messages[idx].text,
        isMe: true,
        time: _messages[idx].time,
        type: messageType,
        data: nextData,
      );
      setState(() => _messages[idx] = updated);
      final cacheKey = _effectiveCacheKey;
      if (cacheKey != null) {
        ref
            .read(chatMessagesCacheProvider.notifier)
            .setMessages(cacheKey, List<ChatMessage>.from(_messages));
      }
      final cid = _effectiveConversationId;
      if (cid != null) {
        ref
            .read(chatRepositoryProvider)
            .sendMessage(
              conversationId: cid,
              content: filename,
              messageType: _toProtoMessageType(messageType),
              mediaUrl: normalizedMediaUrl,
              mediaThumbnailUrl: normalizedThumbUrl,
            )
            .then((sendResult) {
              if (!mounted) return;
              if (!sendResult.isSuccess && idx < _messages.length) {
                final existing = _messages[idx];
                final updated = ChatMessage(
                  id: existing.id,
                  text: existing.text,
                  isMe: true,
                  time: existing.time,
                  type: messageType,
                  data: {
                    ...?existing.data,
                    'path': normalizedMediaUrl,
                    'thumbnail': normalizedThumbUrl,
                    'sendFailed': true,
                  },
                );
                setState(() => _messages[idx] = updated);
                final cacheKey = _effectiveCacheKey;
                if (cacheKey != null) {
                  ref
                      .read(chatMessagesCacheProvider.notifier)
                      .setMessages(cacheKey, List<ChatMessage>.from(_messages));
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(sendResult.error ?? 'Message failed to send'),
                  ),
                );
              }
            });
      }
    } else {
      // Phase 3: Keep message, mark upload failed, show reason + Retry.
      final existing = _messages[idx];
      final existingData = existing.data;
      final updated = ChatMessage(
        id: existing.id,
        text: existing.text,
        isMe: true,
        time: existing.time,
        type: messageType,
        data: {
          'path': filePath,
          'thumbnail': null,
          'uploadKey': uploadKey,
          'uploadFailed': true,
          'uploadError': result.error ?? 'Upload failed',
          'uploadFilename': filename,
          'uploadContentType': contentType,
          if (messageType == MessageType.file) ...{
            'name': (existingData?['name'] as String?) ?? filename,
            if (existingData?['size'] != null) 'size': existingData?['size'],
          },
        },
      );
      setState(() => _messages[idx] = updated);
      final cacheKey = _effectiveCacheKey;
      if (cacheKey != null) {
        ref
            .read(chatMessagesCacheProvider.notifier)
            .setMessages(cacheKey, List<ChatMessage>.from(_messages));
      }
      final errorReason = result.error ?? 'Upload failed';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $errorReason'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => _retryUploadMediaMessage(uploadKey),
            ),
          ),
        );
      }
    }
    _scrollToBottom();
    } finally {
      BackgroundMediaQueue.instance.releaseServerProcessingHold();
    }
  }

  void _retryUploadMediaMessage(String uploadKey) {
    final idx = _messages.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
    if (idx < 0) return;
    final msg = _messages[idx];
    final existingData = msg.data;
    final filePath = msg.data?['path'] as String?;
    final filename = msg.data?['uploadFilename'] as String?;
    final contentType = msg.data?['uploadContentType'] as String?;
    if (filePath == null || filename == null || contentType == null) return;
    final updated = ChatMessage(
      id: msg.id,
      text: msg.text,
      isMe: true,
      time: msg.time,
      type: msg.type,
      data: {
        'path': filePath,
        'thumbnail': null,
        'uploading': true,
        'uploadKey': uploadKey,
        if (msg.type == MessageType.file) ...{
          'name': (existingData?['name'] as String?) ?? filename,
          if (existingData?['size'] != null) 'size': existingData?['size'],
        },
      },
    );
    setState(() => _messages[idx] = updated);
    final cacheKey = _effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .setMessages(cacheKey, List<ChatMessage>.from(_messages));
    }
    _uploadAndUpdateMediaMessage(
      filePath: filePath,
      filename: filename,
      contentType: contentType,
      messageType: msg.type,
      uploadKey: uploadKey,
    );
  }

  Future<void> _handleCamera() async {
    if (_effectiveConversationId == null) return;
    final Map<String, dynamic>? result = await context
        .push<Map<String, dynamic>>(AppRoutes.camera);
    if (result == null || !mounted) return;

    final List<XFile> files = [];
    if (result.containsKey('files')) {
      files.addAll((result['files'] as List).cast<XFile>());
    } else if (result.containsKey('file')) {
      files.add(result['file'] as XFile);
    }

    if (files.isEmpty) return;

    final String caption = result['caption'] as String? ?? '';
    final videoThumbnails = result['videoThumbnails'] as Map<int, String>?;

    for (int i = 0; i < files.length; i++) {
      final file = files[i];
      if (!mounted) break;
      final sniffed = await ChatFileSniffer.sniff(
        filePath: file.path,
        filename: file.name,
      );

      if (sniffed.kind != SniffedFileKind.image &&
          sniffed.kind != SniffedFileKind.video) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unsupported media type')),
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
      final name = _normalizeFilenameExtension(rawName, mimeType);
      final uploadKey =
          'upload_${file.path}_${DateTime.now().millisecondsSinceEpoch}';
      String? localThumb;
      if (actualIsVideo) {
        await MediaExportTracker.waitFor(file.path);
        localThumb = await _generateVideoThumbnailJpeg(file.path);
        if (localThumb == null && videoThumbnails != null) {
          localThumb = videoThumbnails[i];
        }
      } else {
        localThumb = await _generateImageThumbnailJpeg(file.path);
      }
      _addOptimisticMediaMessage(
        type: actualIsVideo ? MessageType.video : MessageType.image,
        localPath: file.path,
        text: caption.isNotEmpty ? caption : name,
        uploadKey: uploadKey,
        extraData: {
          ...?(localThumb == null ? null : {'thumbnail': localThumb}),
        },
      );
      _scrollToBottom();
      _uploadAndUpdateMediaMessage(
        filePath: file.path,
        filename: caption.isNotEmpty ? caption : name,
        contentType: mimeType,
        messageType: actualIsVideo ? MessageType.video : MessageType.image,
        uploadKey: uploadKey,
      );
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

  Future<void> _sendPickedLocation(Map<String, dynamic> picked) async {
    final lat = (picked['lat'] as num?)?.toDouble();
    final lng = (picked['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return;
    final name = picked['name'] as String?;
    final address = picked['address'] as String?;
    final placeId = picked['placeId'] as String?;
    final thumbPath = picked['thumbPath'] as String?;

    String? thumbUrl;
    if (thumbPath != null &&
        thumbPath.isNotEmpty &&
        File(thumbPath).existsSync()) {
      final up = await _uploadMediaFile(
        filePath: thumbPath,
        filename: 'thumb_${DateTime.now().microsecondsSinceEpoch}.jpg',
        contentType: 'image/jpeg',
        messageType: MessageType.image,
      );
      if (up.error == null && up.mediaUrl != null) {
        thumbUrl = _normalizeMediaUrl(up.mediaUrl) ?? up.mediaUrl;
      }
    }

    final label = (name != null && name.trim().isNotEmpty)
        ? name
        : (address ?? 'Location');
    final geo = _geoUrl(lat, lng, label: label);

    _sendMessage(
      address?.isNotEmpty == true ? address! : label,
      type: MessageType.location,
      data: {
        'lat': lat,
        'lon': lng,
        'name': name,
        'address': address ?? label,
        'placeId': placeId,
        'geo': geo,
        'thumbnail': thumbUrl,
      },
      mediaUrl: geo,
      mediaThumbnailUrl: thumbUrl,
    );
  }

  Future<void> _handleLocation() async {
    if (!mounted) return;
    final picked = await context.push<Map<String, dynamic>>(
      AppRoutes.chatLocationPicker,
    );
    if (!mounted || picked == null) return;
    await _sendPickedLocation(picked);
  }

  Future<void> _handleFile() async {
    if (_effectiveConversationId == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: const BoxDecoration(
          color: Color(0xFFF2F5F8),
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Choose document',
              style: TextStyle(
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
                    title: 'Choose from files',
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
                    title: 'Choose photo or video',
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
    );
  }

  Widget _buildDocumentOption({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ),
            Icon(icon, color: const Color(0xFF262A30), size: 28),
          ],
        ),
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
      if (!mounted) return;
      final previewResult = await context.push(
        AppRoutes.mediaPreview,
        extra: {
          'files': previewableMedia,
          'isDocument': true,
          'source': MediaPreviewSource.document,
        },
      );

      if (previewResult != null && mounted && previewResult is Map) {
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
              ? captions[i]
              : '';

          final sniffed = await ChatFileSniffer.sniff(
            filePath: file.path,
            filename: file.name,
          );

          final isVideo = sniffed.kind == SniffedFileKind.video;
          final uploadKey =
              'upload_${file.path}_${DateTime.now().millisecondsSinceEpoch}_$i';

          String? localThumb;
          if (isVideo) {
            await MediaExportTracker.waitFor(file.path);
            localThumb = await _generateVideoThumbnailJpeg(file.path);
            if (localThumb == null && videoThumbnails != null) {
              localThumb = videoThumbnails[i];
            }
          } else {
            localThumb = await _generateImageThumbnailJpeg(file.path);
          }

          _addOptimisticMediaMessage(
            type: isDocSource
                ? MessageType.file
                : (isVideo ? MessageType.video : MessageType.image),
            localPath: file.path,
            text: caption.isNotEmpty ? caption : file.name,
            uploadKey: uploadKey,
            extraData: {'thumbnail': ?localThumb},
          );

          _uploadAndUpdateMediaMessage(
            filePath: file.path,
            filename: caption.isNotEmpty ? caption : file.name,
            contentType: sniffed.contentType,
            messageType: isDocSource
                ? MessageType.file
                : (isVideo ? MessageType.video : MessageType.image),
            uploadKey: uploadKey,
          );
        }
      }
    }

    // Handle other documents (send directly)
    if (otherDocuments.isNotEmpty) {
      if (!mounted) return;
      setState(() {
        _isSendingMedia = true;
        _sendingMediaTotal = otherDocuments.length;
        _sendingMediaCurrent = 0;
      });

      for (int i = 0; i < otherDocuments.length; i++) {
        if (!mounted) break;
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
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Unsupported file type: ${file.name}')),
            );
          }
          continue;
        }
        final uploadKey =
            'upload_doc_${path}_${DateTime.now().millisecondsSinceEpoch}_$i';
        final sizeLabel = '${(file.size / 1024).toStringAsFixed(1)} KB';
        _addOptimisticMediaMessage(
          type: MessageType.file,
          localPath: path,
          text: file.name,
          uploadKey: uploadKey,
          extraData: {
            'name': file.name,
            'size': sizeLabel,
            'uploadFilename': file.name,
            'uploadContentType': contentType,
          },
        );
        _scrollToBottom();
        _uploadAndUpdateMediaMessage(
          filePath: path,
          filename: file.name,
          contentType: contentType,
          messageType: MessageType.file,
          uploadKey: uploadKey,
        );
      }
      if (mounted) setState(() => _isSendingMedia = false);
    }
  }

  void _showJobDetailsDialog([jobv1.ChatJobRibbonItem? ribbonItem]) {
    final item = ribbonItem;
    final isJobCompleted = item != null
        ? item.statusLabel.contains('Completed')
        : _isJobCompleted;
    final jobInProgress = item != null
        ? item.statusLabel.contains('progress')
        : _jobInProgress;
    final isHired = item != null
        ? item.statusLabel.contains('start pending') ||
            item.statusLabel.contains('progress')
        : _isHired;
    final isJobSeeker = item != null ? !item.isPoster : _isJobSeeker;
    final jobId = item?.jobId ?? widget.args.jobId;

    final hasValidJobContext =
        jobId != null && jobId.trim().isNotEmpty;
    final hasValidBidContext =
        (item?.bidId ?? '').trim().isNotEmpty;
    showDialog(
      context: context,
      builder: (context) => JobDetailsDialog(
        isJobCompleted: isJobCompleted,
        jobInProgress: jobInProgress,
        isHired: isHired,
        isJobSeeker: isJobSeeker,
        ribbonItem: item,
        hasValidJobContext: hasValidJobContext,
        hasValidBidContext: hasValidBidContext,
        conversationId: _effectiveConversationId,
        onCancelJob: () => _showCancelJobBottomSheet(jobId),
        onReject: () {
          Navigator.pop(context);
          if (item != null) _rejectBid(item.bidId);
        },
        onStart: () {
          Navigator.pop(context);
          if (isJobSeeker) {
            setState(() => _jobInProgress = true);
          } else if (isHired) {
            _showVerificationDialog();
          }
        },
        onHire: () {
          Navigator.pop(context);
          _showHireDialog(item?.bidId);
        },
        onMarkAsDone: () {
          Navigator.pop(context);
          _showHappyCodeDialog(jobId ?? '');
        },
      ),
    );
  }

  void _rejectBid(String bidId) async {
    final result = await ref.read(jobRepositoryProvider).rejectBid(bidId: bidId);
    if (!mounted) return;
    if (result.isSuccess) {
      ref.invalidate(chatJobRibbonProvider(_effectiveConversationId));
      AppSnackbar.show(context, message: 'Bid rejected');
    } else {
      AppSnackbar.show(context, message: result.error ?? 'Failed to reject bid');
    }
  }

  void _handleSmartMessageAction(ChatMessage msg, String actionId) async {
    final payloadStr = msg.data?['smart_message_payload'] as String? ?? '';
    // Basic decode logic if parseSmartMessagePayload isn't in scope
    Map<String, dynamic> payload = {};
    if (payloadStr.isNotEmpty) {
      try {
        final decoded = jsonDecode(payloadStr);
        if (decoded is Map<String, dynamic>) payload = decoded;
      } catch (_) {}
    }
    
    final bidId = payload['bid_id']?.toString() ?? msg.data?['bid_id']?.toString() ?? '';

    switch (actionId) {
      case 'ACCEPT_BID':
        if (bidId.isEmpty) return;
        final result = await ref.read(jobRepositoryProvider).acceptBid(bidId: bidId);
        if (!mounted) return;
        if (result.isSuccess) {
          AppSnackbar.show(context, message: 'Bid accepted');
          ref.invalidate(chatJobRibbonProvider(_effectiveConversationId));
        } else {
          AppSnackbar.show(context, message: result.error ?? 'Failed to accept bid');
        }
        break;
      case 'DENY_BID':
      case 'REJECT_BID':
        if (bidId.isEmpty) return;
        _rejectBid(bidId);
        break;
      case 'HIRE_BIDDER':
      case 'HIRE':
        _showHireDialog(bidId.isNotEmpty ? bidId : null);
        break;
    }
  }

  void _showVerificationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => VerificationDialog(
        onVerificationComplete: () {
          setState(() => _jobInProgress = true);
          _messages.add(
            ChatMessage(
              isMe: false,
              time: DateTime.now(),
              type: MessageType.verificationSuccess,
            ),
          );

          // For the Job Poster (Employer), also show the Happy Code
          if (!_isJobSeeker) {
            _messages.add(
              ChatMessage(
                isMe: false,
                time: DateTime.now(),
                type: MessageType.happyCode,
                data: {'code': '4560'}, // You can randomize this if needed
              ),
            );
          }
          _scrollToBottom();
        },
      ),
    );
  }

  void _showHireDialog([String? bidId]) {
    final rootContext = context;
    showDialog(
      context: context,
      builder: (context) => HireDialog(
        engineerName: _peerDisplayName,
        onHiringConfirmed: (confirmed) async {
          if (confirmed && bidId != null && bidId.isNotEmpty) {
            final result = await ref
                .read(jobRepositoryProvider)
                .hireBidder(bidId: bidId);
            if (!mounted) return;
            if (!rootContext.mounted) return;
            if (result.isSuccess) {
              ref.invalidate(chatJobRibbonProvider(_effectiveConversationId));
              ref.invalidate(jobDetailProvider(result.data!.job.id));
              ref.invalidate(jobBidsProvider(result.data!.job.id));
              ref.invalidate(myBidsProvider);
              ref.invalidate(bidQuotaProvider);
              setState(() {
                _isHired = true;
                // Remove local message insertion
              });
              _scrollToBottom();
            } else {
              AppSnackbar.show(
                rootContext,
                message: result.error ?? 'Failed to hire',
              );
            }
          } else if (confirmed) {
            // Remove local message insertion to rely on SmartMessage
          }
        },
      ),
    );
  }

  void _showHappyCodeDialog([String? jobId]) {
    final rootContext = context;
    final effectiveJobId = jobId ?? widget.args.jobId;
    showDialog(
      context: context,
      builder: (_) => HappyCodeDialog(
        onSuccess: () async {
          final jid = effectiveJobId;
          if (jid != null && jid.isNotEmpty) {
            final result = await ref
                .read(jobRepositoryProvider)
                .completeJob(jid);
            if (!mounted) return;
            if (!rootContext.mounted) return;
            if (!result.isSuccess) {
              ScaffoldMessenger.of(rootContext).showSnackBar(
                SnackBar(
                  content: Text(result.error ?? 'Failed to complete job'),
                ),
              );
              return;
            }
            final jobResult = ref.read(jobDetailProvider(jid)).value;
            final job = jobResult?.data?.job;
            if (job != null) {
              if (job.posterId.isNotEmpty) {
                ref.invalidate(userJobPostedVideosListProvider(job.posterId));
              }
              if (job.hiredUserId.isNotEmpty) {
                ref.invalidate(userJobDoneVideosListProvider(job.hiredUserId));
              }
            }
            ref.invalidate(jobDetailProvider(jid));
            ref.invalidate(jobBidsProvider(jid));
            ref.invalidate(chatJobRibbonProvider(_effectiveConversationId));
            ref.invalidate(myBidsProvider);
            ref.invalidate(bidQuotaProvider);
          }
          if (!mounted) return;
          setState(() {
            _isJobCompleted = true;
            _jobInProgress = false;
            _messages.add(
              ChatMessage(
                isMe: false,
                time: DateTime.now(),
                type: MessageType.jobCompleted,
              ),
            );
          });
          _scrollToBottom();
          _showRatingDialog(jid);
        },
      ),
    );
  }

  void _showRatingDialog([String? jobId]) {
    showDialog(
      context: context,
      builder: (context) => RatingDialog(
        engineerName: _peerDisplayName,
        onSubmit: (rating, review, attachments) async {
          await _submitJobRating(
            jobId: jobId ?? widget.args.jobId,
            rating: rating,
            review: review,
            attachments: attachments,
          );
        },
      ),
    );
  }

  Future<void> _submitJobRating({
    String? jobId,
    required int rating,
    required String review,
    required List<XFile> attachments,
  }) async {
    final jid = jobId ?? widget.args.jobId;
    if (jid == null || jid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No job context found for rating')),
      );
      return;
    }
    if (rating < 1 || rating > 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating between 1 and 5')),
      );
      return;
    }

    final photoUrls = <String>[];
    final videoUrls = <String>[];
    for (var i = 0; i < attachments.length; i++) {
      final item = attachments[i];
      final isVideo = _looksLikeVideoPath(item.path);
      final contentType = _contentTypeFromPath(item.path, isVideo: isVideo);
      final ext = _preferredExtensionForContentType(contentType);
      final filename =
          'review_${isVideo ? 'video' : 'image'}_${DateTime.now().millisecondsSinceEpoch}_$i$ext';

      final upload = await _uploadReviewMediaFile(
        filePath: item.path,
        filename: filename,
        contentType: contentType,
        isVideo: isVideo,
      );
      if (!mounted) return;
      if (upload.error != null || upload.mediaUrl == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(upload.error ?? 'Failed to upload attachment'),
          ),
        );
        return;
      }
      if (isVideo) {
        videoUrls.add(upload.mediaUrl!);
      } else {
        photoUrls.add(upload.mediaUrl!);
      }
    }

    final result = await ref
        .read(jobRepositoryProvider)
        .submitRating(
          jobId: jid,
          score: rating,
          reviewText: review,
          photoUrls: photoUrls,
          videoUrls: videoUrls,
        );
    if (!mounted) return;
    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Failed to submit rating')),
      );
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Thanks for your feedback!')));
  }

  void _showScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) => ScheduleDialog(
        onScheduleSet: (date, time) {
          final dateStr = DateFormat('MMM d').format(date);
          final timeStr = time.format(context);
          _sendMessage(
            'Schedule Request',
            type: MessageType.schedule,
            data: {'date': dateStr, 'time': timeStr},
          );
        },
      ),
    );
  }

  void _showAcceptOfferDialog() {
    showDialog(
      context: context,
      builder: (context) => JobOfferDialog(
        jobTitle: 'Sink Repair Job',
        budget: '₹1000',
        onAccept: () async {
          Navigator.pop(context); // Close offer dialog

          final confirmed = await context.push<bool>(
            AppRoutes.confirmHiring,
            extra: {'engineerName': _peerDisplayName, 'isJobSeeker': true},
          );

          if (confirmed == true && mounted) {
            setState(() {
              _isHired = true;
              // Add the Hired bubble to the chat
              _messages.add(
                ChatMessage(
                  text: 'Hired 🎉',
                  isMe: false,
                  time: DateTime.now(),
                  type: MessageType.hired,
                ),
              );
            });
            _scrollToBottom();
          }
        },
        onDecline: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showCancelJobBottomSheet([String? jobId]) {
    final rootContext = context;
    final effectiveJobId = jobId ?? widget.args.jobId;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CancelJobBottomSheet(
        onCancelJob: (reason) {
          final jid = effectiveJobId;
          if (jid != null && jid.isNotEmpty) {
            ref
                .read(jobRepositoryProvider)
                .cancelHiring(jid, reason: reason)
                .then((result) {
                  if (!mounted) return;
                  if (!rootContext.mounted) return;
                  if (result.isSuccess) {
                    final jobResult =
                        ref.read(jobDetailProvider(jid)).value;
                    final job = jobResult?.data?.job;
                    if (job != null && job.posterId.isNotEmpty) {
                      ref.invalidate(
                        userJobPostedVideosListProvider(job.posterId),
                      );
                    }
                    if (job != null && job.hiredUserId.isNotEmpty) {
                      ref.invalidate(
                        userJobDoneVideosListProvider(job.hiredUserId),
                      );
                    }
                  }
                  ref.invalidate(jobDetailProvider(jid));
                  ref.invalidate(jobBidsProvider(jid));
                  ref.invalidate(chatJobRibbonProvider(_effectiveConversationId));
                  ref.invalidate(myBidsProvider);
                  ref.invalidate(bidQuotaProvider);
                  setState(() => _isHired = false);
                  AppSnackbar.show(
                    rootContext,
                    message: result.isSuccess
                        ? 'Job cancelled successfully'
                        : (result.error ?? 'Failed to cancel hiring'),
                  );
                });
          } else {
            AppSnackbar.show(
              rootContext,
              message: 'Unable to cancel: no job context',
            );
          }
        },
      ),
    );
  }

  void _showReportDialog() {
    ReportDialog.show(
      context,
      onReport: () {
        AppSnackbar.show(context, message: 'User reported successfully');
      },
    );
  }

  void _showBlockDialog() {
    final blockContext = context;
    BlockDialog.show(
      blockContext,
      onBlock: () {
        final otherId = widget.args.otherUserId?.trim();
        if (otherId == null || otherId.isEmpty) {
          AppSnackbar.show(blockContext, message: 'Unable to block user');
          return;
        }
        ref
            .read(profileRepositoryProvider)
            .blockUser(otherId)
            .then((result) {
          if (!blockContext.mounted) return;
          ref.read(inboxStateNotifierProvider.notifier).refresh();
          blockContext.pop(); // Go back from chat
          AppSnackbar.show(
            blockContext,
            message: result.isSuccess
                ? 'User blocked'
                : (result.error ?? 'Failed to block user'),
          );
        });
      },
    );
  }

  void _loadMessagesFromApi() {
    final cid = _effectiveConversationId;
    if (cid == null || _loadedFromApi) return;
    _loadedFromApi = true;
    if (_messages.isNotEmpty) {
      setState(() => _isLoadingMessagesInBackground = true);
    }
    final repo = ref.read(chatRepositoryProvider);
    final currentUserId = ref.read(authStateProvider).value?.user?.id ?? '';
    repo.getMessages(cid, page: 1, pageSize: _kInitialPageSize).then((result) {
      if (!mounted) return;
      setState(() => _isLoadingMessagesInBackground = false);
      if (!result.isSuccess || result.data == null) return;
      final list = result.data!.messages;
      final domainList = <ChatMessage>[];
      for (final chatpb.Message m in list) {
        domainList.add(
          chatMessageFromProto(
            m,
            m.senderId == currentUserId,
            currentUserId: currentUserId,
          ),
        );
      }
      // API returns newest-first (ORDER BY created_at DESC); reverse so UI is oldest at top, newest at bottom.
      final ordered = domainList.reversed.toList();
      ref.read(chatMessagesCacheProvider.notifier).setMessages(cid, ordered);
      setState(() {
        _messages.clear();
        _messages.addAll(ordered);
        if (ordered.length < _kInitialPageSize) _hasMoreOlder = false;
        _ensureInitialListPosition();
      });
    });
  }

  Future<void> _loadOlderMessages() async {
    final cid = _effectiveConversationId;
    if (cid == null || _isLoadingOlder || !_hasMoreOlder) return;

    // Preserve viewport by anchoring the first visible message.
    String? anchorMessageId;
    double anchorAlignment = 0.0;
    final positionsBefore = _itemPositionsListener.itemPositions.value.toList();
    if (positionsBefore.isNotEmpty) {
      positionsBefore.sort((a, b) => a.index.compareTo(b.index));
      for (final p in positionsBefore) {
        if (p.index < _kHeaderItems) continue;
        final msgIdx = _messageIndexForVirtualIndex(p.index);
        if (msgIdx == null) continue;
        final id = _messages[msgIdx].id;
        if (id == null || id.isEmpty) continue;
        anchorMessageId = id;
        anchorAlignment = p.itemLeadingEdge.clamp(0.0, 1.0);
        break;
      }
    }

    _isLoadingOlder = true;
    setState(() {});
    final repo = ref.read(chatRepositoryProvider);
    final currentUserId = ref.read(authStateProvider).value?.user?.id ?? '';
    final nextPage = _olderPageLoaded + 1;
    final result = await repo.getMessages(
      cid,
      page: nextPage,
      pageSize: _kInitialPageSize,
    );
    if (!mounted) return;
    _isLoadingOlder = false;
    if (!result.isSuccess || result.data == null) {
      setState(() {});
      return;
    }
    final list = result.data!.messages;
    final olderList = <ChatMessage>[];
    for (final chatpb.Message m in list) {
      olderList.add(
        chatMessageFromProto(
          m,
          m.senderId == currentUserId,
          currentUserId: currentUserId,
        ),
      );
    }
    if (olderList.length < _kInitialPageSize) _hasMoreOlder = false;
    _olderPageLoaded = nextPage;
    setState(() {
      for (var i = olderList.length - 1; i >= 0; i--) {
        _messages.insert(0, olderList[i]);
      }
      if (_messages.length > _kMaxMessagesInView) {
        _messages.removeRange(0, _messages.length - _kMaxMessagesInView);
      }
    });
    ref.read(chatMessagesCacheProvider.notifier).setMessages(cid, _messages);
    if (anchorMessageId != null && _itemScrollController.isAttached) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final idx = _messages.indexWhere((m) => m.id == anchorMessageId);
        if (idx < 0) return;
        final virt = _virtualIndexForMessageIndex(idx);
        _itemScrollController.jumpTo(index: virt, alignment: anchorAlignment);
      });
    }
  }

  void _maybeLoadOlderOnScroll() {
    if (!_hasMoreOlder || _isLoadingOlder || _effectiveConversationId == null) {
      return;
    }
    if (!_userScrolledManually) return;
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    final minIndex = positions
        .map((p) => p.index)
        .reduce((a, b) => a < b ? a : b);
    // When the header row becomes visible, user is near the top -> load older.
    if (minIndex <= 0) {
      _loadOlderMessages();
    }
  }

  void _ensureSubscribedToStream(ChatStreamConnection? connection) {
    if (connection == null || _streamSubscription != null || !mounted) return;
    _streamSubscription = connection.events.listen(_onStreamMessage);
    _reconnectedSubscription?.cancel();
    _reconnectedSubscription = connection.reconnected.listen((_) {
      _refetchMessagesAfterReconnect();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Resolve peer identity — FutureProvider emits AsyncLoading then AsyncData.
    final resolverKey = ChatPeerResolverKey.fromArgs(widget.args);
    final peerAsync = ref.watch(chatPeerResolverProvider(resolverKey));
    // Update instance vars so methods (_showHireDialog etc.) can access them.
    _peerDisplayName = peerAsync.whenOrNull(data: (p) => p.displayName) ??
        widget.args.hintDisplayName ??
        '';
    _peerUserId = peerAsync.whenOrNull(data: (p) => p.userId) ??
        widget.args.otherUserId ??
        '';
    _peerAvatarUrl = peerAsync.whenOrNull(data: (p) => p.avatarUrl) ??
        widget.args.hintAvatarUrl;

    // Reactive presence state — rebuilds as presence events arrive.
    final presence = _peerUserId.isNotEmpty
        ? ref.watch(presenceForUserProvider(_peerUserId))
        : const PresenceUnknown();
    // Cache notifiers and userId for stream callback and dispose (ref is unsafe after unmount).
    _cacheNotifier ??= ref.read(chatMessagesCacheProvider.notifier);
    _openChatNotifier ??= ref.read(currentOpenChatNotifierProvider.notifier);
    _cachedCurrentUserId = ref.read(authStateProvider).value?.user?.id ?? '';

    final connection = ref.watch(chatStreamConnectionProvider);
    // Subscribe when we have a connection and no subscription (first open or after navigate back).
    // ref.listen doesn't fire for initial value or when value is unchanged, so we use watch + callback.
    if (connection != null && _streamSubscription == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final c = ref.read(chatStreamConnectionProvider);
        if (c != null && _streamSubscription == null) {
          _ensureSubscribedToStream(c);
        }
      });
    }
    final bool hasMessages = _messages.isNotEmpty;
    final int listItemCount = hasMessages ? _totalListItemCount() : 0;
    final showResolveError = _resolveConversationError != null;
    final showResolveLoading = _resolveConversationInProgress;

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 0,
        backgroundColor: const Color(0xFFF5F1EB),
        elevation: 0,
        bottom: (showResolveLoading || _isLoadingMessagesInBackground)
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(
                  backgroundColor: Colors.transparent,
                ),
              )
            : null,
        leadingWidth: 48,
        leading: GestureDetector(
          onTap: () {
            ref.read(inboxStateNotifierProvider.notifier).refresh();
            context.pop();
          },
          child: Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(12),
            child: const Icon(
              Iconsax.arrow_left_2_copy,
              color: Color(0xFF292D32),
              size: 24,
            ),
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(32),
            onTap: () {
              if (_peerUserId.isNotEmpty) {
                context.push(AppRoutes.viewProfileWithUser(_peerUserId));
              }
            },
            child: Row(
              children: [
                _peerAvatarUrl != null && _peerAvatarUrl!.isNotEmpty
                    ? CircleAvatar(
                        radius: 24,
                        backgroundImage: VihiImage.provider(_peerAvatarUrl!),
                      )
                    : CircleAvatar(
                        backgroundColor: AppColors.divider,
                        radius: 24,
                        child: Text(
                          _peerDisplayName.isNotEmpty
                              ? _peerDisplayName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _peerDisplayName,
                      style: const TextStyle(
                        fontFamily: AppTypography.headingFontFamily,
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.6,
                        letterSpacing: 16 * 0.02,
                      ),
                    ),
                    _buildPresenceSubtitle(context, presence),
                  ].whereType<Widget>().toList(),
                ),
              ],
            ),
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert,
              color: Color(0xFF292D32),
              size: 24,
            ),
            onSelected: (value) {
              if (value == 'report') {
                _showReportDialog();
              } else if (value == 'block') {
                _showBlockDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(
                      Iconsax.flag_copy,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text('Report'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(
                      Iconsax.forbidden_2_copy,
                      color: AppColors.error,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text('Block', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              if (showResolveError)
                Material(
                  color: AppColors.error.withValues(alpha: 0.15),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _resolveConversationError!,
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _resolveConversationError = null;
                              _resolveConversationInProgress = false;
                            });
                            _resolveConversationAndLoadMessages();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              Consumer(
                builder: (context, ref, _) {
                  final cid = _effectiveConversationId;
                  final ribbonAsync = ref.watch(chatJobRibbonProvider(cid));
                  return ribbonAsync.when(
                    data: (items) {
                      if (items.isEmpty) return const SizedBox.shrink();
                      return JobRibbon(
                        items: items,
                        currentIndex: _ribbonIndex,
                        onIndexChanged: (i) =>
                            setState(() => _ribbonIndex = i),
                        onViewDetails: (item) => _showJobDetailsDialog(item),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (err, stack) => const SizedBox.shrink(),
                  );
                },
              ),
              Expanded(
                child: Stack(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        if (_showAttributes) {
                          setState(() {
                            _showAttributes = false;
                          });
                        }
                      },
                      child: Container(
                        color: AppColors.backgroundSecondary,
                        child: !hasMessages
                            ? const Center(
                                child: Text(
                                  'Start a conversation',
                                  style: TextStyle(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              )
                            : Builder(
                                builder: (context) {
                                  if (!_listInitialized) {
                                    _ensureInitialListPosition();
                                  }
                                  final unreadIdx = _firstUnreadIndex();

                                  return NotificationListener<
                                    UserScrollNotification
                                  >(
                                    onNotification: (n) {
                                      // Close keyboard and attachment menu on any scroll
                                      if (n.direction != ScrollDirection.idle) {
                                        _userScrolledManually = true;
                                        FocusScope.of(context).unfocus();
                                        if (_showAttributes) {
                                          setState(() {
                                            _showAttributes = false;
                                          });
                                        }
                                      }
                                      return false;
                                    },
                                    child: ScrollablePositionedList.builder(
                                      itemScrollController:
                                          _itemScrollController,
                                      itemPositionsListener:
                                          _itemPositionsListener,
                                      initialScrollIndex: _initialItemIndex
                                          .clamp(
                                            0,
                                            listItemCount > 0
                                                ? listItemCount - 1
                                                : 0,
                                          ),
                                      initialAlignment: _initialAlignment,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.md,
                                      ),
                                      itemCount: listItemCount,
                                      itemBuilder: (context, index) {
                                        if (index == 0) {
                                          if (_hasMoreOlder) {
                                            return _isLoadingOlder
                                                ? const Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          vertical: 12,
                                                        ),
                                                    child: Center(
                                                      child: SizedBox(
                                                        width: 24,
                                                        height: 24,
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                            ),
                                                      ),
                                                    ),
                                                  )
                                                : const SizedBox(height: 8);
                                          }
                                          return const SizedBox(height: 8);
                                        }

                                        final virtual = index - _kHeaderItems;
                                        final hasUnread = unreadIdx != null;
                                        final dividerVirtualIndex = hasUnread
                                            ? unreadIdx
                                            : -1;
                                        if (hasUnread &&
                                            virtual == dividerVirtualIndex) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 16,
                                            ),
                                            child: Row(
                                              children: const [
                                                Expanded(
                                                  child: Divider(thickness: 1),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                  ),
                                                  child: Text(
                                                    'Unread messages',
                                                    style: TextStyle(
                                                      color: AppColors
                                                          .textTertiary,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Divider(thickness: 1),
                                                ),
                                              ],
                                            ),
                                          );
                                        }

                                        final messageIndex =
                                            hasUnread &&
                                                virtual > dividerVirtualIndex
                                            ? virtual - 1
                                            : virtual;
                                        if (messageIndex < 0 ||
                                            messageIndex >= _messages.length) {
                                          return const SizedBox.shrink();
                                        }

                                        final msg = _messages[messageIndex];
                                        final bool isSystemMessage =
                                            _isSystemMessage(msg.type);
                                        final bubble = Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 24,
                                          ),
                                          child: Column(
                                            crossAxisAlignment: isSystemMessage
                                                ? CrossAxisAlignment.center
                                                : msg.isMe
                                                ? CrossAxisAlignment.end
                                                : CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    isSystemMessage
                                                    ? MainAxisAlignment.center
                                                    : msg.isMe
                                                    ? MainAxisAlignment.end
                                                    : MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  if (!msg.isMe &&
                                                      !isSystemMessage) ...[
                                                    _peerAvatarUrl != null && _peerAvatarUrl!.isNotEmpty
                                                        ? CircleAvatar(
                                                            radius: 16,
                                                            backgroundImage: VihiImage.provider(_peerAvatarUrl!),
                                                          )
                                                        : CircleAvatar(
                                                            backgroundColor:
                                                                AppColors.divider,
                                                            radius: 16,
                                                            child: Text(
                                                              _peerDisplayName.isNotEmpty
                                                                  ? _peerDisplayName[0]
                                                                        .toUpperCase()
                                                                  : '?',
                                                              style: const TextStyle(
                                                                fontSize: 10,
                                                                fontWeight:
                                                                    FontWeight.bold,
                                                                color: AppColors
                                                                    .textPrimary,
                                                              ),
                                                            ),
                                                          ),
                                                    const SizedBox(width: 8),
                                                  ],
                                                  Flexible(
                                                    child: _buildMessageBubble(
                                                      msg,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              if (!isSystemMessage)
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    top: 4,
                                                    left: msg.isMe ? 0 : 40,
                                                    right: msg.isMe ? 8 : 0,
                                                  ),
                                                  child: Text(
                                                    DateFormat(
                                                      'h:mm a',
                                                    ).format(msg.time),
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color: AppColors
                                                          .textTertiary,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        );

                                        final shouldTrack =
                                            !msg.isMe &&
                                            msg.id != null &&
                                            msg.id!.isNotEmpty &&
                                            !msg.readByMe;
                                        if (!shouldTrack) return bubble;

                                        return VisibilityDetector(
                                          key: ValueKey<String>(
                                            'msg_${msg.id}',
                                          ),
                                          onVisibilityChanged: (info) {
                                            if (!mounted) return;
                                            if (info.visibleFraction >= 0.6) {
                                              _onUnreadMessageVisible(
                                                messageIndex,
                                                msg,
                                              );
                                              _preloadHlsForMessage(msg);
                                            }
                                          },
                                          child: bubble,
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    // Overlapping Attachment Menu
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return SlideTransition(
                            position:
                                Tween<Offset>(
                                  begin: const Offset(0, 0.2),
                                  end: Offset.zero,
                                ).animate(
                                  CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOutCubic,
                                  ),
                                ),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: _showAttributes
                            ? AttachmentMenu(
                                onGalleryTap: _handleGallery,
                                onCameraTap: _handleCamera,
                                onLocationTap: _handleLocation,
                                onFileTap: _handleFile,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),

              // Action Sections & Input
              if (!_isPickerOpen)
                GestureDetector(
                  onTap: () {
                    if (_showAttributes) {
                      setState(() => _showAttributes = false);
                    }
                  },
                  child: Container(
                    color: const Color(0xFFF4F4F4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!_isJobCompleted) ...[
                          // Ribbon & Quick Chat temporarily disabled:
                          // if (_isHired && !_isTyping) ...[
                          //   ActionChipsSection(
                          //     isJobSeeker: _isJobSeeker,
                          //     onSendMessage: (text) => _sendMessage(text),
                          //     onSendLocation: _handleLocation,
                          //     onScheduleTiming: _showScheduleDialog,
                          //   ),
                          //   const SizedBox(height: AppSpacing.md),
                          // ] else if (!hasMessages && !_isHired) ...[
                          //   QuickChatSection(
                          //     isJobSeeker: _isJobSeeker,
                          //     onSendMessage: (text) => _sendMessage(text),
                          //   ),
                          //   const SizedBox(height: AppSpacing.md),
                          // ],
                        ],

                        ChatInputField(
                          controller: _textController,
                          onSendMessage: (text) => _sendMessage(text),
                          onToggleAttachments: () => setState(
                            () => _showAttributes = !_showAttributes,
                          ),
                          onCameraTap: _handleCamera,
                          isTyping: _isTyping,
                          showAttachments: _showAttributes,
                          onTap: () {
                            if (_showAttributes) {
                              setState(() => _showAttributes = false);
                            }
                          },
                        ),

                        SafeArea(
                          top: false,
                          child: SizedBox(
                            height: MediaQuery.of(context).viewInsets.bottom > 0
                                ? 0
                                : 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (_isSendingMedia)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Material(
                color: Colors.black54,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Sending $_sendingMediaCurrent of $_sendingMediaTotal',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _isSystemMessage(MessageType type) {
    return type == MessageType.hired ||
        type == MessageType.verificationSuccess ||
        type == MessageType.happyCode ||
        type == MessageType.jobCompleted ||
        type == MessageType.smart;
  }
  /// Returns a presence subtitle widget, or null when presence is unknown
  /// (so the caller can omit the row entirely via whereType[Widget]).  
  Widget? _buildPresenceSubtitle(BuildContext context, PresenceState presence) {
    final l10n = AppLocalizations.of(context)!;
    switch (presence) {
      case PresenceOnline():
        return Text(
          l10n.chatPeerOnline,
          style: TextStyle(
            fontFamily: AppTypography.bodyFontFamily,
            color: AppColors.success,
            fontSize: 12,
            fontWeight: FontWeight.w300,
            height: 1.4,
            letterSpacing: 12 * 0.05,
          ),
        );
      case PresenceLastSeen(:final at):
        final now = DateTime.now();
        final diff = now.difference(at);
        final String timeStr;
        if (diff.inMinutes < 1) {
          timeStr = 'just now';
        } else if (diff.inHours < 1) {
          final m = diff.inMinutes;
          timeStr = '$m min ago';
        } else if (diff.inHours < 24) {
          final h = diff.inHours;
          timeStr = '$h hr ago';
        } else {
          final d = diff.inDays;
          timeStr = '$d day${d == 1 ? '' : 's'} ago';
        }
        return Text(
          l10n.chatPeerLastSeen(timeStr),
          style: TextStyle(
            fontFamily: AppTypography.bodyFontFamily,
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w300,
            height: 1.4,
            letterSpacing: 12 * 0.05,
          ),
        );
      case PresenceUnknown():
        // Show nothing — do not hardcode "Offline" or "Online".
        return null;
    }
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final mediaToken = ref.watch(mediaTokenProvider);
    switch (msg.type) {
      case MessageType.text:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: msg.isMe ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(msg.isMe ? 16 : 4),
              bottomRight: Radius.circular(msg.isMe ? 4 : 16),
            ),
            boxShadow: [
              if (!msg.isMe)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Text(
            msg.text ?? '',
            style: TextStyle(
              color: msg.isMe ? Colors.white : AppColors.textPrimary,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        );
      case MessageType.image:
        return ImageMessageBubble(
          message: msg,
          onTap: () => _openMediaPreview(msg),
          onRetry:
              msg.isMe &&
                  (msg.data?['sendFailed'] == true ||
                      msg.data?['uploadFailed'] == true)
              ? (msg.data?['sendFailed'] == true
                    ? () => _retrySendMediaMessage(msg)
                    : () => _retryUploadMediaMessage(
                        msg.data!['uploadKey'] as String,
                      ))
              : null,
          mediaToken: mediaToken,
        );
      case MessageType.video:
        _preloadHlsForMessage(msg);
        return VideoMessageBubble(
          message: msg,
          onTap: () => _openMediaPreview(msg),
          onRetry:
              msg.isMe &&
                  (msg.data?['sendFailed'] == true ||
                      msg.data?['uploadFailed'] == true)
              ? (msg.data?['sendFailed'] == true
                    ? () => _retrySendMediaMessage(msg)
                    : () => _retryUploadMediaMessage(
                        msg.data!['uploadKey'] as String,
                      ))
              : null,
          mediaToken: mediaToken,
        );
      case MessageType.videoShare:
        _preloadHlsForMessage(msg);
        return VideoShareMessageBubble(
          message: msg,
          conversationId: _effectiveConversationId,
        );
      case MessageType.location:
        return LocationMessageBubble(
          message: msg,
          mediaToken: mediaToken,
          onTap: () async {
            final data = msg.data;
            final geo = data?['geo'] as String? ?? data?['path'] as String?;
            final parsed = _parseGeoUrl(geo);
            final lat = (data?['lat'] as num?)?.toDouble() ?? parsed.lat;
            final lon = (data?['lon'] as num?)?.toDouble() ?? parsed.lng;
            if (lat == null || lon == null) return;
            final title =
                (data?['name'] as String?) ??
                parsed.label ??
                (data?['address'] as String?) ??
                'Location';
            await _openLocationInExternalApps(lat: lat, lon: lon, label: title);
          },
        );
      case MessageType.file:
        return FileMessageBubble(
          message: msg,
          onTap: () => _openFile(msg),
          onRetry:
              msg.isMe &&
                  (msg.data?['sendFailed'] == true ||
                      msg.data?['uploadFailed'] == true)
              ? (msg.data?['sendFailed'] == true
                    ? () => _retrySendMediaMessage(msg)
                    : () => _retryUploadMediaMessage(
                        msg.data!['uploadKey'] as String,
                      ))
              : null,
        );
      case MessageType.schedule:
        return ScheduleMessageBubble(
          message: msg,
          onConfirm: () => ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Confirmed!'))),
          onChangeTime: _showScheduleDialog,
        );
      case MessageType.hired:
        return HiredBubble(employerName: _peerDisplayName);
      case MessageType.verificationSuccess:
        return VerificationSuccessBubble(engineerName: _peerDisplayName);
      case MessageType.happyCode:
        return HappyCodeBubble(message: msg);
      case MessageType.jobCompleted:
        return const JobCompletedBubble();
      case MessageType.smart:
        return SmartMessageBubble(
           message: msg,
           onActionPressed: (actionId) => _handleSmartMessageAction(msg, actionId),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
