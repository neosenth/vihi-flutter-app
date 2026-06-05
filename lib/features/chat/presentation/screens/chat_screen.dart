import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/chat_route_args.dart';
import '../../../../l10n/app_localizations.dart';

import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi/features/chat/domain/media_export_tracker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart' show RequestType;
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/services/image_compression_service.dart';
import '../../../video_editor/data/video_compression_service.dart';
import '../../../video_editor/data/video_thumbnail_service.dart';

import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../domain/entities/chat_media_item.dart';
import '../../domain/entities/chat_message.dart';
import '../../../quotes/data/quotes_cache.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../media/chat_file_sniffer.dart';
import '../widgets/chat_input_widgets.dart';
import '../widgets/chat_safety_bottom_sheets.dart';
import 'media_preview_screen.dart';
import '../widgets/gig_ribbon.dart';
import '../widgets/dialogs/gig_offer_dialog.dart';
import '../widgets/dialogs/workflow_details_dialog.dart';
import '../widgets/dialogs/schedule_dialog.dart';

import '../../../../shared/widgets/media_picker/camera_capture_result.dart';
import '../../../../shared/widgets/media_picker/media_picker_bottom_sheet.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../../../shared/widgets/media_picker/media_picker_config.dart';
import '../../../../shared/widgets/media_picker/media_picker_result.dart';
import '../widgets/message_bubbles/file_message_bubble.dart';
import '../providers/chat_gig_ribbon_provider.dart';
import '../providers/chat_outbox_provider.dart';
import '../providers/chat_peer_resolver.dart';
import '../providers/chat_providers.dart';
import '../providers/chat_session_notifier.dart';
import '../providers/accepted_chat_safety_primer_provider.dart';
import '../providers/in_app_chat_notification_provider.dart';
import '../providers/inbox_state_notifier.dart';
import '../providers/presence_store.dart';
import '../review_auto_prompt.dart';
import '../../domain/presence_state.dart';
import '../widgets/message_bubbles/image_message_bubble.dart';
import '../widgets/message_bubbles/location_message_bubble.dart';
import '../widgets/message_bubbles/profile_share_message_bubble.dart';
import '../widgets/smart_message_renderer.dart';
import '../widgets/workflow_surface_presentation.dart';
import '../widgets/accepted_chat_safety_primer_sheet.dart';
import '../widgets/message_bubbles/schedule_message_bubble.dart';
import '../widgets/message_bubbles/video_message_bubble.dart';
import '../widgets/message_bubbles/video_share_message_bubble.dart';
import '../../data/repositories/chat_repository.dart';
import '../../../gig/data/repositories/gig_repository.dart';
import '../../../gig/presentation/providers/gig_providers.dart';
import '../../../presence/presentation/providers/global_presence_providers.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';
import '../../../profile/presentation/providers/user_gig_done_videos_list_provider.dart';
import '../../../profile/presentation/providers/user_gig_posted_videos_list_provider.dart';
import '../../../reviews/data/repositories/reviews_repository.dart';
import '../../../reviews/domain/entities/review_models.dart';
import '../../../reviews/presentation/providers/reviews_providers.dart';
import '../../../reviews/presentation/widgets/review_composer_dialog.dart';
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

class _ChatMessagesSkeleton extends StatelessWidget {
  const _ChatMessagesSkeleton();

  static const List<double> _widthFactors = <double>[
    0.44,
    0.68,
    0.56,
    0.74,
    0.50,
    0.62,
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxBubbleWidth = (screenWidth * 0.72).clamp(190.0, 340.0);

    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minHeight = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : 0.0;
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: List<Widget>.generate(_widthFactors.length, (
                    index,
                  ) {
                    final isMine = index.isOdd;
                    final width = maxBubbleWidth * _widthFactors[index];
                    final height = index == 1 || index == 3 ? 58.0 : 42.0;
                    return Align(
                      alignment: isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: width,
                        height: height,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isMine
                              ? AppColors.primary.withValues(alpha: 0.16)
                              : Colors.white.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(isMine ? 16 : 4),
                            topRight: const Radius.circular(16),
                            bottomLeft: const Radius.circular(16),
                            bottomRight: Radius.circular(isMine ? 4 : 16),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
      ItemPositionsListener.create();

  late final String _sessionKey;

  List<ChatMessage> get _msg =>
      ref.read(chatSessionNotifierProvider(_sessionKey)).messages;

  ChatSessionNotifier get _chatSn =>
      ref.read(chatSessionNotifierProvider(_sessionKey).notifier);

  String get _viewerUserId =>
      ref.read(authStateProvider).value?.user?.id.trim() ?? '';

  /// Cached for use in stream callback and dispose (ref is unsafe after unmount).
  ChatMessagesCacheNotifier? _cacheNotifier;
  CurrentOpenChatNotifier? _openChatNotifier;
  final Object _openChatOwnerToken = Object();

  // Unread divider + viewport-based read marking
  Timer? _markReadDebounce;
  int _latestSeenUnreadIndex = -1;
  String? _latestSeenUnreadMessageId;
  int _lastMarkedUpToIndex = -1;
  bool _markReadInFlight = false;

  bool _userScrolledManually = false;
  int _pendingNewMessagesCount = 0;

  /// While > 0, [UserScrollNotification] does not set [_userScrolledManually] (programmatic scroll).
  int _programmaticScrollSuppressionDepth = 0;
  int _manualScrollEpoch = 0;
  bool _listInitialized = false;
  int _initialItemIndex = 0;
  double _initialAlignment = 1.0;
  String? _revealedMetaMessageKey;
  int? _metaTapPointer;
  Offset? _metaTapStartPosition;
  final Map<String, DateTime> _pendingEntranceMessageKeys =
      <String, DateTime>{};
  final Set<String> _autoRevealedUnreadMessageIds = <String>{};
  bool _acceptedChatSafetyPrimerShowing = false;
  final Set<String> _acceptedChatSafetyPrimerCheckedKeys = <String>{};

  static const int _kHeaderItems = 1; // top loading/spacer row
  static const int _kFooterItems =
      1; // trailing anchor so auto-scroll targets list end, not message top
  static const int _kAutoScrollSettleAttempts = 3;
  static const Duration _kAutoScrollSettleDelay = Duration(milliseconds: 90);
  static const Duration _kAutoScrollSettleDuration = Duration(milliseconds: 90);
  static const double _kMessageMetaTapSlop = 12.0;
  static const Duration _kMessageMetaAnimationDuration = Duration(
    milliseconds: 190,
  );
  static const Duration _kMessageEntranceAnimationDuration = Duration(
    milliseconds: 280,
  );
  static const Duration _kMessageEntranceAnimationWindow = Duration(seconds: 4);
  Map<String, String> _latestLoadedWorkflowMessageIds =
      const <String, String>{};

  int? _firstUnreadIndex() => _firstUnreadIndexFor(_msg);

  int? _firstUnreadIndexFor(List<ChatMessage> messages) {
    for (int i = 0; i < messages.length; i++) {
      final m = messages[i];
      if (m.isMe) continue;
      final id = m.id;
      if (id == null || id.isEmpty) continue;
      if (_autoRevealedUnreadMessageIds.contains(id)) continue;
      if (!m.readByMe) return i;
    }
    return null;
  }

  int _totalListItemCount() => _totalListItemCountFor(_msg);

  int _totalListItemCountFor(List<ChatMessage> messages) {
    final dividerIdx = _firstUnreadIndexFor(messages);
    return _kHeaderItems +
        messages.length +
        (dividerIdx != null ? 1 : 0) +
        _kFooterItems;
  }

  int _virtualIndexForMessageIndex(int messageIndex) =>
      _virtualIndexForMessageIndexIn(_msg, messageIndex);

  int _virtualIndexForMessageIndexIn(
    List<ChatMessage> messages,
    int messageIndex,
  ) {
    final dividerIdx = _firstUnreadIndexFor(messages);
    final shift = (dividerIdx != null && messageIndex >= dividerIdx) ? 1 : 0;
    return _kHeaderItems + messageIndex + shift;
  }

  int? _messageIndexForVirtualIndex(int virtualIndex) {
    if (virtualIndex >= _totalListItemCount() - _kFooterItems) return null;
    final idx = virtualIndex - _kHeaderItems;
    if (idx < 0) return null;
    final dividerIdx = _firstUnreadIndex();
    if (dividerIdx == null) {
      if (idx >= _msg.length) return null;
      return idx;
    }
    if (idx == dividerIdx) return null; // divider row
    final msgIdx = idx > dividerIdx ? idx - 1 : idx;
    if (msgIdx < 0 || msgIdx >= _msg.length) return null;
    return msgIdx;
  }

  bool _isAtBottom({List<ChatMessage>? messages}) {
    if (!_itemScrollController.isAttached) return true;
    final visibleMessages = messages ?? _msg;
    if (visibleMessages.isEmpty) return true;
    final total = _totalListItemCountFor(visibleMessages);
    if (total <= 0) return true;
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return true;
    final footerIndex = total - 1;
    final lastMessageIndex = visibleMessages.isEmpty
        ? null
        : _virtualIndexForMessageIndexIn(
            visibleMessages,
            visibleMessages.length - 1,
          );
    for (final p in positions) {
      if (p.index == footerIndex &&
          p.itemLeadingEdge <= 1.08 &&
          p.itemTrailingEdge >= 0.92) {
        return true;
      }
      if (lastMessageIndex != null &&
          p.index == lastMessageIndex &&
          p.itemLeadingEdge < 1.0 &&
          p.itemTrailingEdge >= 0.86 &&
          p.itemTrailingEdge <= 1.18) {
        return true;
      }
    }
    return false;
  }

  void _ensureInitialListPosition() {
    if (_listInitialized) return;
    if (_msg.isEmpty) {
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
      _initialItemIndex = _totalListItemCount() - 1; // footer anchor
      _initialAlignment = 1.0;
    }
    _listInitialized = true;
  }

  /// When set (e.g. from "Share to ViHi chat"), send one VIDEO_SHARE once conversation is ready.
  String? _pendingShareContentId;
  String? _pendingShareProfileUserId;

  /// Display name, userId, and avatar of the other participant — set in build() via ref.watch.
  /// All methods that need the peer details access these instead of calling ref.read.
  String _peerDisplayName = '';
  String _peerUserId = '';
  String? _peerAvatarUrl;

  String get _peerTitleName {
    final trimmed = _peerDisplayName.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    return 'User';
  }

  String get _peerFirstName => workflowPeerFirstName(_peerDisplayName);

  bool _showAttributes = false;
  bool _isTyping = false;
  final bool _isGigSeeker = false;
  bool _isPickerOpen = false;
  UserBlockStatus? _blockStatus;
  String _blockStatusPeerId = '';
  bool _isRefreshingBlockStatus = false;

  /// Index for gig ribbon carousel when multiple items.
  int _ribbonIndex = 0;

  /// True while one or more media uploads are in progress.
  bool _isSendingMedia = false;
  int _sendingMediaCurrent = 0;
  int _sendingMediaTotal = 0;
  final Set<String> _preloadedContentIds = <String>{};
  final Set<String> _autoShownReviewWorkflowKeys = <String>{};
  bool _autoReviewPromptArmed = false;
  bool _isRatingDialogOpen = false;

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
    final sharedId = (msg.data?['content_share_id'] as String?)?.trim() ?? '';
    if (sharedId.isEmpty || _preloadedContentIds.contains(sharedId)) return;
    _preloadedContentIds.add(sharedId);
    unawaited(
      ref.read(videoPlaybackPreloadServiceProvider).preloadByVideoIds([
        sharedId,
      ], max: 1),
    );
  }

  /// Effective conversation id: from widget args (inbox) or resolved (profile/deep link).
  String? get _effectiveConversationId => ref
      .read(chatSessionNotifierProvider(_sessionKey))
      .effectiveConversationId;

  bool get _blockedByMe => _blockStatus?.requesterBlockedTarget ?? false;
  bool get _blockedByPeer => _blockStatus?.targetBlockedRequester ?? false;
  bool get _isConversationBlocked => _blockStatus?.blocked ?? false;

  void _setCurrentOpenChat({String? conversationId, String? otherUserId}) {
    final CurrentOpenChatNotifier notifier =
        _openChatNotifier ?? ref.read(currentOpenChatNotifierProvider.notifier);
    _openChatNotifier = notifier;
    notifier.setOpenChat(
      conversationId: conversationId,
      otherUserId: otherUserId,
      ownerToken: _openChatOwnerToken,
    );
  }

  void _clearCurrentOpenChatIfOwnedNow() {
    final CurrentOpenChatNotifier notifier =
        _openChatNotifier ?? ref.read(currentOpenChatNotifierProvider.notifier);
    _openChatNotifier = notifier;
    notifier.clearIfOpenedBy(_openChatOwnerToken);
  }

  void _scheduleClearCurrentOpenChatIfOwned() {
    final notifier = _openChatNotifier;
    if (notifier == null) return;
    unawaited(
      Future<void>(() {
        notifier.clearIfOpenedBy(_openChatOwnerToken);
      }),
    );
  }

  @override
  void initState() {
    super.initState();
    _sessionKey = chatSessionFamilyKey(widget.args);
    final shareId = widget.args.shareContentId?.trim();
    _pendingShareContentId = shareId != null && shareId.isNotEmpty
        ? shareId
        : null;
    final profileShareUserId = widget.args.shareProfileUserId?.trim();
    _pendingShareProfileUserId =
        profileShareUserId != null && profileShareUserId.isNotEmpty
        ? profileShareUserId
        : null;
    _textController.addListener(_onTextChanged);
    _itemPositionsListener.itemPositions.addListener(_handleViewportChange);

    // Defer provider updates to avoid "modify provider during build" (run after first frame).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _setCurrentOpenChat(
        conversationId: widget.args.conversationId,
        otherUserId: widget.args.otherUserId,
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
      unawaited(_chatSn.ensureFreshSessionOnOpen());
    });

    if (widget.args.conversationId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _flushPendingShareContent();
        _flushPendingShareProfile();
      });
    }
  }

  void _flushPendingShareContent() {
    final contentId = _pendingShareContentId;
    if (contentId == null || contentId.isEmpty) return;
    final otherUserId = widget.args.otherUserId?.trim() ?? '';
    if (_effectiveConversationId == null && otherUserId.isEmpty) return;
    _pendingShareContentId = null;
    unawaited(
      _sendMessage(
        '',
        type: MessageType.contentShare,
        contentShareId: contentId,
      ),
    );
  }

  void _flushPendingShareProfile() {
    final userId = _pendingShareProfileUserId;
    if (userId == null || userId.isEmpty) return;
    final otherUserId = widget.args.otherUserId?.trim() ?? '';
    if (_effectiveConversationId == null && otherUserId.isEmpty) return;
    _pendingShareProfileUserId = null;
    unawaited(
      _sendMessage(
        '',
        type: MessageType.profileShare,
        profileShareUserId: userId,
      ),
    );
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
    _scheduleClearCurrentOpenChatIfOwned();
    _itemPositionsListener.itemPositions.removeListener(_handleViewportChange);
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
    if (!mounted) return;
    final cid = _effectiveConversationId;
    final msgId = _latestSeenUnreadMessageId;
    final upToIndex = _latestSeenUnreadIndex;
    if (cid == null || msgId == null || msgId.isEmpty) return;
    if (upToIndex <= _lastMarkedUpToIndex) return;
    if (_markReadInFlight) return;

    _markReadInFlight = true;
    final markResult = await ref
        .read(chatRepositoryProvider)
        .markAsRead(conversationId: cid, messageId: msgId);
    _markReadInFlight = false;

    if (!markResult.isSuccess || !mounted) return;
    if (!_chatSn.applyReadUpToIndex(upToIndex)) return;
    setState(() => _lastMarkedUpToIndex = upToIndex);
    ref
        .read(inboxStateNotifierProvider.notifier)
        .reconcileUnreadAfterMarkRead(cid);
  }

  /// [ScrollablePositionedList] may not be attached in the same frame as [setState]; retry briefly.
  void _scheduleScrollToBottom({
    bool animated = true,
    int attempt = 0,
    int? manualScrollEpoch,
    int settleAttempts = _kAutoScrollSettleAttempts,
    Duration settleDelay = _kAutoScrollSettleDelay,
    Duration? initialDuration,
    Duration settleDuration = _kAutoScrollSettleDuration,
    Curve curve = Curves.easeOutCubic,
  }) {
    final capturedManualScrollEpoch = manualScrollEpoch ?? _manualScrollEpoch;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_manualScrollEpoch != capturedManualScrollEpoch) return;
      if (_msg.isEmpty) return;
      if (_itemScrollController.isAttached) {
        _scrollToBottom(
          animated: animated,
          duration: attempt == 0
              ? (initialDuration ?? _kMessageEntranceAnimationDuration)
              : settleDuration,
          curve: curve,
        );
        if (attempt < settleAttempts) {
          Future<void>.delayed(settleDelay, () {
            if (!mounted) return;
            if (_manualScrollEpoch != capturedManualScrollEpoch) return;
            _scheduleScrollToBottom(
              animated: animated,
              attempt: attempt + 1,
              manualScrollEpoch: capturedManualScrollEpoch,
              settleAttempts: settleAttempts,
              settleDelay: settleDelay,
              initialDuration: initialDuration,
              settleDuration: settleDuration,
              curve: curve,
            );
          });
        }
        return;
      }
      if (attempt >= settleAttempts) return;
      _scheduleScrollToBottom(
        animated: animated,
        attempt: attempt + 1,
        manualScrollEpoch: capturedManualScrollEpoch,
        settleAttempts: settleAttempts,
        settleDelay: settleDelay,
        initialDuration: initialDuration,
        settleDuration: settleDuration,
        curve: curve,
      );
    });
  }

  void _scheduleAppendAutoScrollToBottom() {
    _scheduleScrollToBottom(
      initialDuration: const Duration(milliseconds: 220),
      settleAttempts: 1,
      settleDelay:
          _kMessageEntranceAnimationDuration + const Duration(milliseconds: 24),
      settleDuration: const Duration(milliseconds: 120),
    );
  }

  void _clearPendingNewMessages({bool resetManualScroll = false}) {
    if (_pendingNewMessagesCount == 0 &&
        (!resetManualScroll || !_userScrolledManually)) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _pendingNewMessagesCount = 0;
      if (resetManualScroll) {
        _userScrolledManually = false;
      }
    });
  }

  void _incrementPendingNewMessages(int count) {
    if (count <= 0 || !mounted) return;
    setState(() {
      _pendingNewMessagesCount += count;
    });
  }

  void _jumpToBottomFromPill() {
    if (!mounted) return;
    setState(() {
      _pendingNewMessagesCount = 0;
      _userScrolledManually = false;
    });
    _scheduleScrollToBottom();
  }

  static chatpb.MessageType _toProtoMessageType(MessageType t) {
    switch (t) {
      case MessageType.image:
        return chatpb.MessageType.MESSAGE_TYPE_IMAGE;
      case MessageType.video:
        return chatpb.MessageType.MESSAGE_TYPE_VIDEO;
      case MessageType.contentShare:
        return chatpb.MessageType.MESSAGE_TYPE_CONTENT_SHARE;
      case MessageType.profileShare:
        return chatpb.MessageType.MESSAGE_TYPE_PROFILE_SHARE;
      case MessageType.file:
        return chatpb.MessageType.MESSAGE_TYPE_DOCUMENT;
      case MessageType.location:
        return chatpb.MessageType.MESSAGE_TYPE_LOCATION;
      default:
        return chatpb.MessageType.MESSAGE_TYPE_TEXT;
    }
  }

  // ignore: unused_element
  bool _isBlockedConversationError(String? message) {
    final normalized = message?.toLowerCase().trim() ?? '';
    return normalized.contains('conversation is blocked') ||
        normalized.contains('blocked user relationship') ||
        normalized.contains('permission denied');
  }

  bool _isBlockRestrictedByWorkflowError(String? message) {
    final normalized = message?.toLowerCase().trim() ?? '';
    return normalized.contains(
          'cannot block while an active hired gig exists',
        ) ||
        normalized.contains('active hired gig') ||
        normalized.contains('failed_precondition');
  }

  bool _isAlreadyReportedError(String? message) {
    final normalized = message?.toLowerCase().trim() ?? '';
    return normalized.contains('already reported');
  }

  void _maybeRefreshBlockStatusForPeer() {
    final peerId = _peerUserId.trim();
    if (peerId.isEmpty || peerId == _blockStatusPeerId) return;
    _blockStatusPeerId = peerId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _peerUserId.trim() != peerId) return;
      setState(() {
        _blockStatus = null;
      });
      unawaited(_refreshBlockStatus(showFailureMessage: false));
    });
  }

  Future<void> _refreshBlockStatus({bool showFailureMessage = false}) async {
    final peerId = _peerUserId.trim();
    if (peerId.isEmpty || _viewerUserId.isEmpty || _isRefreshingBlockStatus) {
      return;
    }

    setState(() {
      _isRefreshingBlockStatus = true;
    });

    final result = await ref
        .read(profileRepositoryProvider)
        .getBlockStatus(peerId);

    if (!mounted || _peerUserId.trim() != peerId) return;

    setState(() {
      _isRefreshingBlockStatus = false;
      if (result.isSuccess) {
        _blockStatus = result.data;
        if (_isConversationBlocked) {
          _showAttributes = false;
        }
      }
    });

    if (!result.isSuccess && showFailureMessage && mounted) {
      AppSnackbar.show(
        context,
        message: result.error ?? context.l10n.chatSafetyStatusError,
      );
    }
  }

  Future<void> _applyBlockedByMeState() async {
    if (!mounted) return;
    setState(() {
      _showAttributes = false;
      _blockStatus = UserBlockStatus(
        blocked: true,
        requesterBlockedTarget: true,
        targetBlockedRequester: _blockedByPeer,
      );
    });
    ref.read(inboxStateNotifierProvider.notifier).refresh();
    await _refreshBlockStatus();
  }

  Future<void> _applyUnblockedState() async {
    if (!mounted) return;
    setState(() {
      _blockStatus = UserBlockStatus(
        blocked: _blockedByPeer,
        requesterBlockedTarget: false,
        targetBlockedRequester: _blockedByPeer,
      );
    });
    ref.read(inboxStateNotifierProvider.notifier).refresh();
    await _refreshBlockStatus();
  }

  String _blockWorkflowRestrictionMessage(AppLocalizations l10n) {
    return l10n.chatBlockRestrictedByWorkflow;
  }

  Future<void> _showChatSafetyActions() async {
    final selection = await ChatSafetyActionSheet.show(
      context,
      allowReport: true,
      allowBlock: !_blockedByMe,
    );
    if (!mounted || selection == null) return;

    switch (selection) {
      case ChatSafetyMenuAction.report:
        await _showChatReportSheet();
        return;
      case ChatSafetyMenuAction.block:
        await _showChatBlockSheet();
        return;
    }
  }

  Future<void> _showChatBlockSheet() async {
    final peerId = _peerUserId.trim();
    if (peerId.isEmpty) {
      AppSnackbar.show(context, message: context.l10n.chatSafetyActionError);
      return;
    }

    final decision = await ChatBlockBottomSheet.show(
      context,
      username: _peerTitleName,
    );
    if (!mounted || decision == null) return;

    if (decision.alsoReport) {
      await _showChatReportSheet(initialAlsoBlock: true);
      return;
    }

    final result = await ref.read(profileRepositoryProvider).blockUser(peerId);
    if (!mounted) return;

    if (result.isSuccess) {
      await _applyBlockedByMeState();
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: context.l10n.chatBlockSuccess(_peerFirstName),
      );
      return;
    }

    AppSnackbar.show(
      context,
      message: _isBlockRestrictedByWorkflowError(result.error)
          ? _blockWorkflowRestrictionMessage(context.l10n)
          : (result.error ?? context.l10n.errorGeneric),
    );
  }

  Future<void> _showChatReportSheet({bool initialAlsoBlock = false}) {
    final l10n = context.l10n;
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    return ChatReportBottomSheet.show(
      context,
      username: _peerFirstName,
      initialAlsoBlock: initialAlsoBlock,
      onSubmit: (reason, details, alsoBlock) async {
        final repo = ref.read(profileRepositoryProvider);
        final peerId = _peerUserId.trim();
        if (peerId.isEmpty) {
          return ChatReportSubmitOutcome.failure(l10n.chatSafetyActionError);
        }

        final reportResult = await repo.reportUser(
          peerId,
          reason: reason,
          details: details,
        );
        final reportSucceeded =
            reportResult.isSuccess ||
            _isAlreadyReportedError(reportResult.error);

        ProfileResult<dynamic>? blockResult;
        if (alsoBlock) {
          blockResult = await repo.blockUser(peerId);
        }

        final blockSucceeded = blockResult?.isSuccess ?? false;
        final blockError = blockResult?.error;
        final reportError = reportResult.error;

        if (blockSucceeded) {
          await _applyBlockedByMeState();
          if (!mounted) {
            return const ChatReportSubmitOutcome.failure(null);
          }
        }

        if (reportSucceeded) {
          return ChatReportSubmitOutcome.success(
            postCloseMessage: blockResult != null && !blockSucceeded
                ? (_isBlockRestrictedByWorkflowError(blockError)
                      ? _blockWorkflowRestrictionMessage(l10n)
                      : (blockError ?? l10n.errorGeneric))
                : null,
          );
        }

        if (blockSucceeded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            AppSnackbar.show(
              context,
              message: reportError ?? l10n.errorGeneric,
            );
          });
          rootNavigator.pop();
          return const ChatReportSubmitOutcome.failure(null);
        }

        return ChatReportSubmitOutcome.failure(
          reportError ?? l10n.errorGeneric,
        );
      },
    );
  }

  Future<void> _confirmDeleteChat() async {
    final confirmed = await ChatConfirmationBottomSheet.show(
      context,
      title: context.l10n.chatDeleteChatTitle,
      message: context.l10n.chatDeleteChatMessage,
      confirmLabel: context.l10n.chatDeleteChat,
      confirmColor: AppColors.error,
    );
    if (!mounted || confirmed != true) return;

    final conversationId =
        _effectiveConversationId ?? widget.args.conversationId;
    if (conversationId == null || conversationId.isEmpty) {
      _clearCurrentOpenChatIfOwnedNow();
      context.pop();
      return;
    }

    final result = await ref
        .read(chatRepositoryProvider)
        .deleteConversation(conversationId);
    if (!mounted) return;

    if (result.isSuccess) {
      ref.read(inboxStateNotifierProvider.notifier).refresh();
      _clearCurrentOpenChatIfOwnedNow();
      AppSnackbar.show(context, message: context.l10n.chatDeleteChatSuccess);
      context.pop();
      return;
    }

    AppSnackbar.show(
      context,
      message: result.error ?? context.l10n.errorGeneric,
    );
  }

  Future<void> _confirmUnblock() async {
    final peerId = _peerUserId.trim();
    if (peerId.isEmpty) {
      AppSnackbar.show(context, message: context.l10n.chatSafetyActionError);
      return;
    }

    final confirmed = await ChatConfirmationBottomSheet.show(
      context,
      title: context.l10n.chatUnblockTitle(_peerTitleName),
      message: context.l10n.chatUnblockMessage,
      confirmLabel: context.l10n.unblock,
      confirmColor: AppColors.success,
    );
    if (!mounted || confirmed != true) return;

    final result = await ref
        .read(profileRepositoryProvider)
        .unblockUser(peerId);
    if (!mounted) return;

    if (result.isSuccess) {
      await _applyUnblockedState();
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: context.l10n.chatUnblockSuccess(_peerFirstName),
      );
      return;
    }

    AppSnackbar.show(
      context,
      message: result.error ?? context.l10n.errorGeneric,
    );
  }

  Future<void> _sendMessage(
    String text, {
    MessageType type = MessageType.text,
    Map<String, dynamic>? data,
    String? mediaUrl,
    String? mediaThumbnailUrl,
    String? contentShareId,
    String? profileShareUserId,
  }) async {
    if (_isConversationBlocked) {
      AppSnackbar.show(
        context,
        message: _blockedByPeer
            ? context.l10n.chatBlockedByPeerMessage
            : context.l10n.chatBlockedByYouMessage,
      );
      return;
    }

    final isContentShare = type == MessageType.contentShare;
    final isProfileShare = type == MessageType.profileShare;
    if (!isContentShare &&
        !isProfileShare &&
        text.trim().isEmpty &&
        data == null &&
        mediaUrl == null) {
      return;
    }
    if (isContentShare && (contentShareId == null || contentShareId.isEmpty)) {
      return;
    }
    if (isProfileShare &&
        (profileShareUserId == null || profileShareUserId.isEmpty)) {
      return;
    }

    final isFirstMessageSent = !_msg.any((m) => m.isMe);
    final conversationId = _effectiveConversationId;
    final otherUserId = widget.args.otherUserId?.trim();
    final normalizedMediaUrl = _normalizeMediaUrl(mediaUrl);
    final normalizedThumbUrl = _normalizeMediaUrl(mediaThumbnailUrl);
    final payload = isContentShare
        ? <String, dynamic>{'content_share_id': contentShareId}
        : isProfileShare
        ? <String, dynamic>{'profile_share_user_id': profileShareUserId}
        : <String, dynamic>{...?data};
    final thumbnailValue = payload['thumbnail'];
    final localThumbnailPath =
        thumbnailValue is String &&
            thumbnailValue.isNotEmpty &&
            !thumbnailValue.startsWith('http://') &&
            !thumbnailValue.startsWith('https://')
        ? thumbnailValue
        : null;
    if (normalizedMediaUrl != null && normalizedMediaUrl.isNotEmpty) {
      payload['geo'] = normalizedMediaUrl;
    }
    if (normalizedThumbUrl != null &&
        normalizedThumbUrl.isNotEmpty &&
        localThumbnailPath == null) {
      payload['thumbnail'] = normalizedThumbUrl;
    }

    setState(() {
      _textController.clear();
      _isTyping = false;
      _showAttributes = false;
    });

    final outbox = ref.read(chatOutboxServiceProvider);
    if (outbox == null) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      }
      return;
    }

    await outbox.queueMessage(
      type: type,
      conversationId: conversationId,
      otherUserId: otherUserId,
      content: text,
      payload: payload.isEmpty ? null : payload,
      localThumbnailPath: localThumbnailPath,
    );

    if (!mounted) return;
    _scheduleAppendAutoScrollToBottom();

    if (conversationId == null && isFirstMessageSent && _isGigSeeker) {
      _showAcceptOfferDialog();
    }
  }

  /// [animated] false: jump to bottom immediately (use when opening chat so list doesn't scroll from top).
  void _scrollToBottom({
    bool animated = true,
    Duration duration = const Duration(milliseconds: 250),
    Curve curve = Curves.easeOutCubic,
  }) {
    if (!_itemScrollController.isAttached) return;
    if (_msg.isEmpty) return;
    final targetIndex = _totalListItemCount() - 1;
    if (targetIndex < 0) return;
    void releaseSuppression() {
      if (!mounted) return;
      if (_programmaticScrollSuppressionDepth > 0) {
        _programmaticScrollSuppressionDepth--;
      }
    }

    if (animated) {
      _programmaticScrollSuppressionDepth++;
      unawaited(
        _itemScrollController
            .scrollTo(
              index: targetIndex,
              duration: duration,
              curve: curve,
              alignment: 1.0,
            )
            .whenComplete(releaseSuppression),
      );
    } else {
      // jumpTo can emit [UserScrollNotification] in the same frame; avoid marking as manual.
      _programmaticScrollSuppressionDepth++;
      _itemScrollController.jumpTo(index: targetIndex, alignment: 1.0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        releaseSuppression();
      });
    }
  }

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
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.failedToOpenFileWithError('$e'))),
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
      if (mounted) {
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
    if (!mounted) return;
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.failedToOpenGalleryWithError('$e')),
          ),
        );
      }
      return;
    }

    for (int i = 0; i < assets.length; i++) {
      if (!mounted) break;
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
      _scheduleAppendAutoScrollToBottom();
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
      if (!mounted) return;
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
              'uploadError': context.l10n.chatUploadStartFailed,
              'uploadFilename': uploadFilename,
              'uploadContentType': effectiveContentType,
            },
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.chatUploadStartFailed),
            action: SnackBarAction(
              label: context.l10n.retry,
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
          if (!mounted) return;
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
      if (!mounted) return;
      final idx = _msg.indexWhere((m) => m.data?['uploadKey'] == uploadKey);
      if (idx < 0) return;
      if (result.error == null && result.mediaUrl != null) {
        final normalizedMediaUrl =
            _normalizeMediaUrl(result.mediaUrl!) ?? result.mediaUrl!;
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
        String? normalizedThumbUrl = _normalizeMediaUrl(uploadedThumbUrl);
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
                messageType: _toProtoMessageType(effectiveMessageType),
                mediaUrl: normalizedMediaUrl,
                mediaThumbnailUrl: normalizedThumbUrl,
                mediaMetadata: mediaMetadata,
              )
              .then((sendResult) {
                if (!mounted) return;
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        sendResult.error ?? context.l10n.messageSendFailed,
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
        final errorReason = result.error ?? context.l10n.uploadFailed;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.uploadFailedWithError(errorReason)),
              action: SnackBarAction(
                label: context.l10n.retry,
                onPressed: () => _retryUploadMediaMessage(uploadKey),
              ),
            ),
          );
        }
      }
      _scheduleScrollToBottom();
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
    if (result == null || !mounted) return;

    final files = result.files;
    if (files.isEmpty) return;

    final captions = result.captions;
    final videoThumbnails = result.videoThumbnails;

    for (int i = 0; i < files.length; i++) {
      final file = files[i];
      if (!mounted) break;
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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.unsupportedMediaType)),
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
      _scheduleAppendAutoScrollToBottom();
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

    await _sendMessage(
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
    if (!mounted) return;
    final picked = await context.push<SharedLocationPickerResult>(
      AppRoutes.chatLocationPicker,
    );
    if (!mounted || picked == null) return;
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
      if (!mounted) return;
      final previewResult = await context.push(
        AppRoutes.mediaPreview,
        extra: {
          'files': previewableMedia,
          'isDocument': true,
          'source': MediaPreviewSource.document,
          'mediaFlow': MediaFlow.chat,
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
              SnackBar(
                content: Text(
                  context.l10n.unsupportedFileTypeWithName(file.name),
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
        _scheduleAppendAutoScrollToBottom();
      }
      if (mounted) setState(() => _isSendingMedia = false);
    }
  }

  chatpb.ConversationWorkflowView? _workflowViewFor(
    String workflowInstanceId,
  ) => _chatSn.workflowViewFor(workflowInstanceId);

  bool _isWorkflowActionLocked(String workflowInstanceId) {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty) return false;
    return ref
        .read(workflowActionLocksProvider(_sessionKey))
        .contains(workflowId);
  }

  Map<String, String> _computeLatestLoadedWorkflowMessageIds(
    Iterable<ChatMessage> messages,
  ) {
    final latest = <String, String>{};
    for (final message in messages) {
      if (message.type != MessageType.workflowEvent) continue;
      final workflowId = message.workflowInstanceId?.trim() ?? '';
      final messageId = message.id?.trim() ?? '';
      if (workflowId.isEmpty || messageId.isEmpty) continue;
      latest[workflowId] = messageId;
    }
    return latest;
  }

  bool _isLatestLoadedWorkflowCard(ChatMessage message) {
    if (message.type != MessageType.workflowEvent) return false;
    final workflowId = message.workflowInstanceId?.trim() ?? '';
    final messageId = message.id?.trim() ?? '';
    if (workflowId.isEmpty || messageId.isEmpty) return false;
    return _latestLoadedWorkflowMessageIds[workflowId] == messageId;
  }

  void _setWorkflowActionLocked(String workflowInstanceId, bool locked) {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty) return;
    _chatSn.setWorkflowActionLocked(workflowId, locked);
  }

  gigv1.WorkflowRibbonItem _fallbackRibbonItemFromCard(
    gigv1.WorkflowCard card,
  ) {
    final actions = card.actions.toList(growable: false);
    final primaryAction = actions.isNotEmpty ? actions.first : null;
    final secondaryActions = actions.length > 1
        ? actions.sublist(1)
        : const <gigv1.WorkflowAction>[];
    return gigv1.WorkflowRibbonItem(
      workflowInstanceId: card.workflowInstanceId,
      gigId: card.gigId,
      quoteId: card.quoteId,
      conversationId: card.conversationId,
      viewerRole: card.viewerRole,
      workflowState: card.workflowState,
      version: card.version,
      title: card.gigTitle.isNotEmpty ? card.gigTitle : card.title,
      description: card.body,
      truncatedDescription: card.body,
      stateLabel: card.stateLabel,
      price: card.price,
      currency: card.currency,
      mediaUrl: card.mediaUrl,
      contentId: card.contentId,
      primaryAction: primaryAction,
      secondaryActions: secondaryActions,
      requiresAttention: card.requiresAttention,
      isTerminal: card.isTerminal,
    );
  }

  Future<void> _showGigDetailsDialog([
    gigv1.WorkflowRibbonItem? ribbonItem,
  ]) async {
    final item = ribbonItem;
    if (item == null) return;
    final workflowId = item.workflowInstanceId.trim();
    if (workflowId.isEmpty) return;
    unawaited(
      _refreshWorkflowViewFromSnapshot(
        workflowId,
        fallbackGigId: item.gigId,
        invalidateGigProviders: false,
      ),
    );
    await showDialog(
      context: context,
      builder: (_) => WorkflowDetailsDialog(
        sessionKey: _sessionKey,
        workflowInstanceId: workflowId,
        fallbackItem: item,
        peerFirstName: _peerFirstName,
        onActionPressed: (currentItem, action) {
          _handleWorkflowRibbonAction(currentItem, action);
        },
        onOpenGig: item.gigId.trim().isEmpty
            ? null
            : (currentItem) {
                final gigId = currentItem.gigId.trim().isNotEmpty
                    ? currentItem.gigId
                    : item.gigId;
                if (gigId.trim().isNotEmpty) {
                  context.push(AppRoutes.gigDetailWith(gigId));
                }
              },
      ),
    );
  }

  void _showGigDetailsDialogForCard(gigv1.WorkflowCard card) {
    final view = _workflowViewFor(card.workflowInstanceId);
    final item = view?.hasRibbonItem() == true
        ? view!.ribbonItem
        : _fallbackRibbonItemFromCard(card);
    unawaited(_showGigDetailsDialog(item));
  }

  Future<void> _handleWorkflowRibbonAction(
    gigv1.WorkflowRibbonItem item,
    gigv1.WorkflowAction action,
  ) async {
    await _executeWorkflowAction(
      workflowInstanceId: item.workflowInstanceId,
      gigId: item.gigId,
      quoteId: item.quoteId,
      expectedVersion: item.version.toInt(),
      action: action,
    );
  }

  Future<void> _handleWorkflowCardAction(
    gigv1.WorkflowCard card,
    gigv1.WorkflowAction action,
  ) async {
    await _executeWorkflowAction(
      workflowInstanceId: card.workflowInstanceId,
      gigId: card.gigId,
      quoteId: card.quoteId,
      expectedVersion: card.version.toInt(),
      action: action,
    );
  }

  Future<void> _executeWorkflowAction({
    required String workflowInstanceId,
    required String gigId,
    required String quoteId,
    required int expectedVersion,
    required gigv1.WorkflowAction action,
  }) async {
    if (workflowInstanceId.trim().isEmpty || gigId.trim().isEmpty) {
      if (mounted) {
        AppSnackbar.show(context, message: context.l10n.gigContextUnavailable);
      }
      return;
    }
    if (_isWorkflowActionLocked(workflowInstanceId)) {
      return;
    }

    switch (action.actionType) {
      case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW:
        await _showRatingDialog(gigId);
        return;
      case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_OPEN_GIG:
        if (mounted) {
          context.push(AppRoutes.gigDetailWith(gigId));
        }
        return;
      default:
        break;
    }

    if (action.requiresConfirmation) {
      final confirmed = await _confirmWorkflowAction(action);
      if (confirmed != true) return;
    }

    final response = await _submitWorkflowActionRequest(
      workflowInstanceId: workflowInstanceId,
      gigId: gigId,
      quoteId: quoteId,
      expectedVersion: expectedVersion,
      actionType: action.actionType,
    );
    if (!mounted || response == null) return;

    final successMessage = switch (action.actionType) {
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_HIRE =>
        '$_peerFirstName hired',
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REJECT =>
        'Quote rejected',
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REQUEST_START =>
        'Start request sent',
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_APPROVE_START =>
        'Gig started',
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REQUEST_COMPLETION =>
        'Completion requested',
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_COMPLETION =>
        'Gig completed',
      _ => action.label.trim().isEmpty ? 'Gig updated' : action.label,
    };
    AppSnackbar.show(context, message: successMessage);
  }

  Future<bool?> _confirmWorkflowAction(gigv1.WorkflowAction action) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          action.confirmationTitle.trim().isEmpty
              ? action.label
              : action.confirmationTitle,
        ),
        content: Text(
          action.confirmationBody.trim().isEmpty
              ? context.l10n.confirmContinueMessage
              : action.confirmationBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.continueButton),
          ),
        ],
      ),
    );
  }

  Future<void> _applyWorkflowActionSuccess({
    required String workflowInstanceId,
    required gigv1.ExecuteWorkflowActionResponse response,
  }) async {
    final resolvedGigId = response.gig.id.trim().isNotEmpty
        ? response.gig.id
        : (response.snapshot.hasRibbonItem()
              ? response.snapshot.ribbonItem.gigId
              : '');
    final resolvedQuoteId = response.quote.id.trim().isNotEmpty
        ? response.quote.id
        : (response.snapshot.hasRibbonItem()
              ? response.snapshot.ribbonItem.quoteId
              : '');
    if (resolvedGigId.isNotEmpty) {
      await _invalidateWorkflowViews(
        resolvedGigId,
        response.gig.id.trim().isNotEmpty ? response.gig : null,
      );
    }
    _chatSn.mergeWorkflowViewFromSnapshot(
      workflowInstanceId: workflowInstanceId,
      snapshot: response.snapshot,
      conversationId: response.conversationId,
      gigId: resolvedGigId,
      quoteId: resolvedQuoteId,
    );
  }

  Future<void> _refreshWorkflowViewFromSnapshot(
    String workflowInstanceId, {
    String? fallbackGigId,
    bool invalidateGigProviders = true,
  }) async {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty) return;

    final result = await ref
        .read(gigRepositoryProvider)
        .getWorkflowSnapshot(workflowId);
    if (!mounted) return;
    if (!result.isSuccess || result.data == null) {
      await _chatSn.refreshWorkflowViews();
      return;
    }

    final response = result.data!;
    final resolvedGigId = response.gig.id.trim().isNotEmpty
        ? response.gig.id
        : (response.snapshot.hasRibbonItem()
              ? response.snapshot.ribbonItem.gigId
              : (fallbackGigId ?? ''));
    final resolvedQuoteId = response.quote.id.trim().isNotEmpty
        ? response.quote.id
        : (response.snapshot.hasRibbonItem()
              ? response.snapshot.ribbonItem.quoteId
              : '');
    _chatSn.mergeWorkflowViewFromSnapshot(
      workflowInstanceId: workflowId,
      snapshot: response.snapshot,
      conversationId: response.conversationId,
      gigId: resolvedGigId,
      quoteId: resolvedQuoteId,
    );
    if (invalidateGigProviders && resolvedGigId.isNotEmpty) {
      await _invalidateWorkflowViews(
        resolvedGigId,
        response.gig.id.trim().isNotEmpty ? response.gig : null,
      );
    }
  }

  Future<gigv1.ExecuteWorkflowActionResponse?> _submitWorkflowActionRequest({
    required String workflowInstanceId,
    required String gigId,
    required String quoteId,
    required int expectedVersion,
    required gigv1.GigWorkflowActionType actionType,
  }) async {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty || gigId.trim().isEmpty) {
      return null;
    }
    if (_isWorkflowActionLocked(workflowId)) {
      return null;
    }

    _setWorkflowActionLocked(workflowId, true);
    try {
      final result = await ref
          .read(gigRepositoryProvider)
          .executeWorkflowAction(
            workflowInstanceId: workflowId,
            gigId: gigId,
            quoteId: quoteId.trim().isEmpty ? null : quoteId,
            actionType: actionType,
            expectedVersion: expectedVersion,
            reason: '',
            reopenGig: false,
          );
      if (!mounted) return null;

      if (!result.isSuccess || result.data == null) {
        final errorMessage = result.error ?? 'Failed to update gig';
        if (_shouldRefreshWorkflowContext(errorMessage)) {
          await _refreshWorkflowViewFromSnapshot(
            workflowId,
            fallbackGigId: gigId,
          );
        }
        if (mounted) {
          AppSnackbar.show(context, message: errorMessage);
        }
        return null;
      }

      final response = result.data!;
      await _applyWorkflowActionSuccess(
        workflowInstanceId: workflowId,
        response: response,
      );
      final convergence = await _chatSn.waitForWorkflowViewConvergence(
        workflowInstanceId: workflowId,
        previousVersion: expectedVersion,
      );
      if (!mounted) return response;
      if (!convergence.converged) {
        await _refreshWorkflowViewFromSnapshot(
          workflowId,
          fallbackGigId: gigId,
          invalidateGigProviders: false,
        );
      }
      return response;
    } finally {
      if (mounted) {
        _setWorkflowActionLocked(workflowId, false);
      }
    }
  }

  Future<void> _invalidateWorkflowViews(String gigId, [gigv1.Gig? gig]) async {
    await invalidateQuotesCacheForCurrentViewer(ref, gigId: gigId);
    ref.invalidate(gigDetailProvider(gigId));
    ref.invalidate(gigQuotesProvider(gigId));
    ref.invalidate(myQuotesProvider);
    ref.invalidate(quoteQuotaProvider);

    final updatedGig = gig;
    if (updatedGig != null) {
      if (updatedGig.clientId.isNotEmpty) {
        ref.invalidate(userGigPostedVideosListProvider(updatedGig.clientId));
      }
      if (updatedGig.hiredUserId.isNotEmpty) {
        ref.invalidate(userGigDoneVideosListProvider(updatedGig.hiredUserId));
      }
    }
  }

  bool _shouldRefreshWorkflowContext(String errorMessage) {
    final normalized = errorMessage.toLowerCase();
    return normalized.contains('workflow state changed') ||
        normalized.contains('invalid workflow transition') ||
        normalized.contains('not found');
  }

  void _maybeAutoPromptForCompletedReview(
    ChatSessionState previous,
    ChatSessionState next,
  ) {
    if (_isRatingDialogOpen ||
        next.messages.length <= previous.messages.length) {
      return;
    }

    final appendedMessages = next.messages.skip(previous.messages.length);
    for (final message in appendedMessages) {
      final candidate = reviewAutoPromptCandidateForMessage(
        message: message,
        workflowViews: next.workflowViews,
      );
      if (candidate == null ||
          _autoShownReviewWorkflowKeys.contains(candidate.workflowKey)) {
        continue;
      }

      _autoShownReviewWorkflowKeys.add(candidate.workflowKey);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        unawaited(_showRatingDialog(candidate.gigId));
      });
      return;
    }
  }

  void _maybeAutoPromptForUnreadCompletedReview(ChatSessionState session) {
    if (_isRatingDialogOpen) {
      return;
    }

    final candidate = reviewAutoPromptCandidateForUnreadMessages(
      messages: session.messages,
      workflowViews: session.workflowViews,
    );
    if (candidate == null ||
        _autoShownReviewWorkflowKeys.contains(candidate.workflowKey)) {
      return;
    }

    _autoShownReviewWorkflowKeys.add(candidate.workflowKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(_showRatingDialog(candidate.gigId));
    });
  }

  void _maybeShowAcceptedJobSafetyPrimer(ChatSessionState session) {
    if (_acceptedChatSafetyPrimerShowing || !session.workflowViewsLoaded) {
      return;
    }
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }

    chatpb.ConversationWorkflowView? candidate;
    for (final view in session.activeWorkflowViews) {
      if (_isAcceptedJobPrimerEligible(view)) {
        candidate = view;
        break;
      }
    }
    if (candidate == null) return;

    final role = _viewerRoleForSafetyPrimer(candidate);
    if (role == null) return;

    final viewerUserId = _viewerUserId;
    final workflowKey = candidate.workflowInstanceId.trim().isEmpty
        ? candidate.gigId.trim()
        : candidate.workflowInstanceId.trim();
    final checkedKey = '$viewerUserId:${role.value}:$workflowKey';
    if (!_acceptedChatSafetyPrimerCheckedKeys.add(checkedKey)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        _showAcceptedJobSafetyPrimerIfNeeded(
          viewerUserId: viewerUserId,
          role: role,
        ),
      );
    });
  }

  bool _isAcceptedJobPrimerEligible(chatpb.ConversationWorkflowView view) {
    if (!view.hasRibbonItem()) return false;
    return switch (view.ribbonItem.workflowState) {
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE ||
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START ||
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL ||
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS ||
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED => true,
      _ => false,
    };
  }

  gigv1.GigWorkflowViewerRole? _viewerRoleForSafetyPrimer(
    chatpb.ConversationWorkflowView view,
  ) {
    final ribbonRole = view.hasRibbonItem()
        ? view.ribbonItem.viewerRole
        : gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_UNSPECIFIED;
    final detailRole = view.hasDetailCard()
        ? view.detailCard.viewerRole
        : gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_UNSPECIFIED;
    final role =
        ribbonRole !=
            gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_UNSPECIFIED
        ? ribbonRole
        : detailRole;
    return switch (role) {
      gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT ||
      gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO => role,
      _ => null,
    };
  }

  Future<void> _showAcceptedJobSafetyPrimerIfNeeded({
    required String viewerUserId,
    required gigv1.GigWorkflowViewerRole role,
  }) async {
    if (_acceptedChatSafetyPrimerShowing || !mounted) return;

    final store = ref.read(acceptedChatSafetyPrimerStoreProvider);
    final bool hasSeen;
    try {
      hasSeen = await store.hasSeen(viewerUserId: viewerUserId, role: role);
    } catch (_) {
      return;
    }
    if (!mounted || hasSeen) return;

    _acceptedChatSafetyPrimerShowing = true;
    try {
      await showAcceptedChatSafetyPrimerSheet(
        context,
        isClient:
            role == gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
      );
      try {
        await store.markSeen(viewerUserId: viewerUserId, role: role);
      } catch (_) {
        // Best-effort local education should never disrupt an active chat.
      }
    } finally {
      _acceptedChatSafetyPrimerShowing = false;
    }
  }

  Future<void> _showRatingDialog([String? gigId]) async {
    if (_isRatingDialogOpen) {
      return;
    }
    _isRatingDialogOpen = true;
    try {
      final jid = gigId ?? widget.args.gigId;
      if (jid == null || jid.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.noGigContextForRating)),
          );
        }
        return;
      }

      final existingReviewResult = await ref
          .read(reviewsRepositoryProvider)
          .getMyReviewForGig(jid);
      if (!mounted) {
        return;
      }
      final existingReview = existingReviewResult.isSuccess
          ? existingReviewResult.data
          : null;
      if (!existingReviewResult.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existingReviewResult.error ??
                  'Could not load your previous review. You can still submit a new one.',
            ),
          ),
        );
      }
      final submittedReview = await showDialog<Review>(
        context: context,
        builder: (context) => ReviewComposerDialog(
          engineerName: _peerTitleName,
          gigId: jid,
          ratedUserId: existingReview?.ratedUserId.trim().isNotEmpty == true
              ? existingReview!.ratedUserId
              : _peerUserId,
          existingReview: existingReview,
        ),
      );
      if (submittedReview == null || !mounted) {
        return;
      }

      final ratedUserId = submittedReview.ratedUserId.trim().isNotEmpty
          ? submittedReview.ratedUserId.trim()
          : _peerUserId.trim();
      await invalidateReviewData(ref, ratedUserId: ratedUserId, gigId: jid);
      await _invalidateWorkflowViews(jid);
      await _chatSn.refreshWorkflowViews();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingReview == null
                ? 'Thanks for your feedback!'
                : 'Review updated successfully',
          ),
        ),
      );
    } finally {
      _isRatingDialogOpen = false;
    }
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
      builder: (context) => GigOfferDialog(
        gigTitle: 'Sink Repair Gig',
        budget: '₹1000',
        onAccept: () async {
          Navigator.pop(context); // Close offer dialog

          final confirmed = await context.push<bool>(
            AppRoutes.confirmHiring,
            extra: {'engineerName': _peerFirstName, 'isGigSeeker': true},
          );

          if (confirmed == true && mounted) {
            _scheduleScrollToBottom();
          }
        },
        onDecline: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _loadOlderMessages() async {
    final session = ref.read(chatSessionNotifierProvider(_sessionKey));
    final cid = session.effectiveConversationId;
    if (cid == null || session.isLoadingOlder || !session.hasMoreOlder) return;

    String? anchorMessageId;
    double anchorAlignment = 0.0;
    final positionsBefore = _itemPositionsListener.itemPositions.value.toList();
    if (positionsBefore.isNotEmpty) {
      positionsBefore.sort((a, b) => a.index.compareTo(b.index));
      for (final p in positionsBefore) {
        if (p.index < _kHeaderItems) continue;
        final msgIdx = _messageIndexForVirtualIndex(p.index);
        if (msgIdx == null) continue;
        final id = _msg[msgIdx].id;
        if (id == null || id.isEmpty) continue;
        anchorMessageId = id;
        anchorAlignment = p.itemLeadingEdge.clamp(0.0, 1.0);
        break;
      }
    }

    await _chatSn.loadOlderMessages();
    if (!mounted) return;
    if (anchorMessageId != null && _itemScrollController.isAttached) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final idx = _msg.indexWhere((m) => m.id == anchorMessageId);
        if (idx < 0) return;
        final virt = _virtualIndexForMessageIndex(idx);
        _itemScrollController.jumpTo(index: virt, alignment: anchorAlignment);
      });
    }
  }

  void _maybeLoadOlderOnScroll() {
    final session = ref.read(chatSessionNotifierProvider(_sessionKey));
    if (!session.hasMoreOlder ||
        session.isLoadingOlder ||
        session.effectiveConversationId == null) {
      return;
    }
    if (!_userScrolledManually) return;
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    final minIndex = positions
        .map((p) => p.index)
        .reduce((a, b) => a < b ? a : b);
    if (minIndex <= 0) {
      _loadOlderMessages();
    }
  }

  void _handleViewportChange() {
    _maybeLoadOlderOnScroll();
    if (_isAtBottom()) {
      _clearPendingNewMessages(resetManualScroll: true);
    }
  }

  String _messageAnimationKey(ChatMessage msg) {
    final dataKey = [
      msg.data?['uploadKey'],
      msg.data?['content_share_id'],
      msg.data?['path'],
      msg.data?['geo'],
      msg.mediaMetadata?['original_filename'],
    ].whereType<String>().join('|');
    return '${msg.time.microsecondsSinceEpoch}_${msg.isMe ? 'me' : 'peer'}_${msg.type.name}_${msg.text ?? ''}_$dataKey';
  }

  String _messageEntranceKey(ChatMessage msg) {
    final data = msg.data;
    final localMessageId = data?['localMessageId'];
    if (localMessageId is String && localMessageId.trim().isNotEmpty) {
      return 'local:${localMessageId.trim()}';
    }
    final uploadKey = data?['uploadKey'];
    if (uploadKey is String && uploadKey.trim().isNotEmpty) {
      return 'upload:${uploadKey.trim()}';
    }
    final id = msg.id?.trim();
    if (id != null && id.isNotEmpty) return 'id:$id';
    return 'fallback:${_messageAnimationKey(msg)}';
  }

  void _queueMessageEntranceAnimations(Iterable<ChatMessage> messages) {
    final now = DateTime.now();
    _prunePendingMessageEntranceAnimations(now);
    for (final message in messages) {
      if (_isSystemMessage(message.type)) continue;
      _pendingEntranceMessageKeys[_messageEntranceKey(message)] = now;
    }
  }

  void _markInboundMessagesAutoRevealed(Iterable<ChatMessage> messages) {
    for (final message in messages) {
      if (message.isMe || message.readByMe) continue;
      final id = message.id?.trim();
      if (id == null || id.isEmpty) continue;
      _autoRevealedUnreadMessageIds.add(id);
    }
  }

  void _pruneAutoRevealedUnreadMessages(List<ChatMessage> messages) {
    if (_autoRevealedUnreadMessageIds.isEmpty) return;
    final activeUnreadIds = <String>{};
    for (final message in messages) {
      if (message.isMe || message.readByMe) continue;
      final id = message.id?.trim();
      if (id != null && id.isNotEmpty) {
        activeUnreadIds.add(id);
      }
    }
    _autoRevealedUnreadMessageIds.removeWhere(
      (id) => !activeUnreadIds.contains(id),
    );
  }

  void _prunePendingMessageEntranceAnimations([DateTime? now]) {
    final reference = now ?? DateTime.now();
    _pendingEntranceMessageKeys.removeWhere(
      (_, queuedAt) =>
          reference.difference(queuedAt).abs() >
          _kMessageEntranceAnimationWindow,
    );
  }

  String _messageMetaKey(ChatMessage msg) {
    final id = msg.id?.trim();
    if (id != null && id.isNotEmpty) return 'id:$id';
    return 'local:${_messageAnimationKey(msg)}';
  }

  int? _lastNonSystemMessageIndex(List<ChatMessage> messages) {
    for (int index = messages.length - 1; index >= 0; index--) {
      if (!_isSystemMessage(messages[index].type)) return index;
    }
    return null;
  }

  bool _shouldShowMessageMeta({
    required ChatMessage message,
    required int messageIndex,
    required int? lastNonSystemMessageIndex,
  }) {
    if (_isSystemMessage(message.type)) return false;
    if (messageIndex == lastNonSystemMessageIndex) return true;
    return _revealedMetaMessageKey == _messageMetaKey(message);
  }

  void _toggleMessageMeta(ChatMessage message) {
    if (_isSystemMessage(message.type)) return;
    final key = _messageMetaKey(message);
    setState(() {
      _revealedMetaMessageKey = _revealedMetaMessageKey == key ? null : key;
    });
  }

  void _beginMessageMetaTap(int pointer, Offset position) {
    _metaTapPointer = pointer;
    _metaTapStartPosition = position;
  }

  void _cancelMessageMetaTap(int pointer) {
    if (_metaTapPointer != pointer) return;
    _metaTapPointer = null;
    _metaTapStartPosition = null;
  }

  void _endMessageMetaTap({
    required int pointer,
    required Offset position,
    required ChatMessage message,
  }) {
    final startPosition = _metaTapStartPosition;
    final isTap =
        _metaTapPointer == pointer &&
        startPosition != null &&
        (position - startPosition).distance <= _kMessageMetaTapSlop;
    _cancelMessageMetaTap(pointer);
    if (isTap) {
      _toggleMessageMeta(message);
    }
  }

  Widget _buildMessageMeta(ChatMessage message, {required bool visible}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: visible ? 1 : 0),
      duration: _kMessageMetaAnimationDuration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final progress = value.clamp(0.0, 1.0);
        return ClipRect(
          child: Align(
            alignment: message.isMe ? Alignment.topRight : Alignment.topLeft,
            heightFactor: progress,
            child: Opacity(opacity: progress, child: child),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.only(
          top: 4,
          left: message.isMe ? 0 : 40,
          right: message.isMe ? 8 : 0,
        ),
        child: Text(
          _messageMetaLabel(message),
          style: TextStyle(fontSize: 10, color: AppColors.textTertiary),
        ),
      ),
    );
  }

  double _messageBubbleMaxWidth(BuildContext context, ChatMessage message) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final listPadding = AppSpacing.md * 2;
    final avatarRail = message.isMe ? 0.0 : 40.0; // 32 avatar + 8 gap
    final availableWidth = (screenWidth - listPadding - avatarRail)
        .clamp(160.0, screenWidth)
        .toDouble();
    final screenFraction = screenWidth >= 720
        ? 0.58
        : screenWidth >= 480
        ? 0.68
        : 0.76;
    final widthCap = screenWidth >= 720 ? 520.0 : 420.0;
    final upperBound = availableWidth < widthCap ? availableWidth : widthCap;
    final preferredMin = screenWidth < 360 ? 200.0 : 240.0;
    final lowerBound = preferredMin > upperBound ? upperBound : preferredMin;
    final target = screenWidth * screenFraction;

    if (target < lowerBound) return lowerBound;
    if (target > upperBound) return upperBound;
    return target;
  }

  bool _shouldAnimateMessageEntrance(ChatMessage msg) {
    final key = _messageEntranceKey(msg);
    final queuedAt = _pendingEntranceMessageKeys[key];
    if (queuedAt == null) return false;
    if (DateTime.now().difference(queuedAt).abs() >
        _kMessageEntranceAnimationWindow) {
      _pendingEntranceMessageKeys.remove(key);
      return false;
    }
    return true;
  }

  void _completeMessageEntranceAnimation(ChatMessage msg) {
    _pendingEntranceMessageKeys.remove(_messageEntranceKey(msg));
  }

  Widget _buildMessageEntranceTransition({
    required ChatMessage message,
    required Widget child,
  }) {
    return TweenAnimationBuilder<double>(
      key: ValueKey<String>('entrance_${_messageEntranceKey(message)}'),
      tween: Tween(begin: 0, end: 1),
      duration: _kMessageEntranceAnimationDuration,
      curve: Curves.easeOutCubic,
      onEnd: () => _completeMessageEntranceAnimation(message),
      child: child,
      builder: (context, value, child) {
        final progress = value.clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(progress);
        final opacity = Curves.easeOut.transform(
          (progress * 1.2).clamp(0.0, 1.0),
        );
        final slide = (message.isMe ? 12.0 : 10.0) * (1 - eased);
        final scale = 0.985 + (0.015 * eased);

        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: eased,
            child: Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, slide),
                child: Transform.scale(
                  scale: scale,
                  alignment: message.isMe
                      ? Alignment.bottomRight
                      : Alignment.bottomLeft,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Resolve peer identity — FutureProvider emits AsyncLoading then AsyncData.
    final resolverKey = ChatPeerResolverKey.fromArgs(widget.args);
    final peerAsync = ref.watch(chatPeerResolverProvider(resolverKey));
    // Update instance vars so methods (_showHireDialog etc.) can access them.
    _peerDisplayName =
        peerAsync.whenOrNull(data: (p) => p.displayName) ??
        widget.args.hintDisplayName ??
        '';
    _peerUserId =
        peerAsync.whenOrNull(data: (p) => p.userId) ??
        widget.args.otherUserId ??
        '';
    _peerAvatarUrl =
        peerAsync.whenOrNull(data: (p) => p.avatarUrl) ??
        widget.args.hintAvatarUrl;
    _maybeRefreshBlockStatusForPeer();

    // Reactive presence state — rebuilds as presence events arrive.
    final presence = _peerUserId.isNotEmpty
        ? ref.watch(presenceForUserProvider(_peerUserId))
        : const PresenceUnknown();
    // Cache notifiers and userId for stream callback and dispose (ref is unsafe after unmount).
    _cacheNotifier ??= ref.read(chatMessagesCacheProvider.notifier);
    _openChatNotifier ??= ref.read(currentOpenChatNotifierProvider.notifier);

    final session = ref.watch(chatSessionNotifierProvider(_sessionKey));
    _latestLoadedWorkflowMessageIds = _computeLatestLoadedWorkflowMessageIds(
      session.messages,
    );
    final activeWorkflowViews = session.activeWorkflowViews;

    ref.listen<ChatSessionState>(chatSessionNotifierProvider(_sessionKey), (
      prev,
      next,
    ) {
      if (!mounted) return;
      final wasAutoReviewPromptArmed = _autoReviewPromptArmed;
      final wasAtBottom = _isAtBottom(messages: prev?.messages);
      var messagesAppendedAtTail = false;
      _pruneAutoRevealedUnreadMessages(next.messages);
      if (prev?.resolvedConversationId == null &&
          next.resolvedConversationId != null) {
        _setCurrentOpenChat(
          conversationId: next.resolvedConversationId,
          otherUserId: widget.args.otherUserId,
        );
        _flushPendingShareContent();
        _flushPendingShareProfile();
      }
      if (prev != null && next.messages.length > prev.messages.length) {
        final isInitialMessagePresentation =
            prev.messages.isEmpty &&
            next.messages.isNotEmpty &&
            !_listInitialized;
        if (isInitialMessagePresentation) {
          messagesAppendedAtTail = false;
          _pendingEntranceMessageKeys.clear();
        } else if (prev.messages.isNotEmpty &&
            next.messages.isNotEmpty &&
            prev.messages.last.id != null &&
            prev.messages.last.id == next.messages.last.id) {
          messagesAppendedAtTail = false;
        } else {
          messagesAppendedAtTail = true;
          final nNew = next.messages.length - prev.messages.length;
          final appendedMessages = next.messages
              .skip(prev.messages.length)
              .toList(growable: false);
          _queueMessageEntranceAnimations(appendedMessages);
          final inboundNewCount = appendedMessages.where((m) => !m.isMe).length;
          if (nNew > 1) {
            if (wasAtBottom) {
              _markInboundMessagesAutoRevealed(appendedMessages);
              _scheduleAppendAutoScrollToBottom();
            } else {
              _incrementPendingNewMessages(inboundNewCount);
            }
          } else {
            final last = next.messages.last;
            if (last.isMe) {
              _scheduleAppendAutoScrollToBottom();
            } else if (wasAtBottom) {
              _markInboundMessagesAutoRevealed([last]);
              _scheduleAppendAutoScrollToBottom();
            } else {
              _incrementPendingNewMessages(1);
            }
          }
        }
      } else if (prev != null &&
          prev.messages.length == next.messages.length &&
          next.messages.isNotEmpty) {
        final pl = prev.messages.last;
        final nl = next.messages.last;
        if (nl.isMe && pl.isMe && pl.id != nl.id) {
          _scheduleScrollToBottom();
        }
      }
      final maxRibbonIndex = next.activeWorkflowViews.isEmpty
          ? 0
          : next.activeWorkflowViews.length - 1;
      if (_ribbonIndex > maxRibbonIndex) {
        setState(() => _ribbonIndex = maxRibbonIndex);
      }
      _maybeShowAcceptedJobSafetyPrimer(next);
      if (prev != null && wasAutoReviewPromptArmed && messagesAppendedAtTail) {
        _maybeAutoPromptForCompletedReview(prev, next);
      }
      if (!wasAutoReviewPromptArmed &&
          next.loadedFromApi &&
          !next.isLoadingMessagesInBackground) {
        _autoReviewPromptArmed = true;
        _maybeAutoPromptForUnreadCompletedReview(next);
      }
    });

    final bool hasMessages = session.messages.isNotEmpty;
    final int listItemCount = hasMessages ? _totalListItemCount() : 0;
    final showResolveError = session.resolveConversationError != null;
    final isInitialMessageLoadPending =
        !hasMessages &&
        !showResolveError &&
        (!session.loadedFromApi || session.resolveConversationInProgress);
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    ref.watch(
      presenceStaticDemandProvider(
        PresenceStaticDemandArgs(
          scopeId: 'chat:$_peerUserId',
          userIds: _peerUserId.isNotEmpty ? [_peerUserId] : const <String>[],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: AppSpacing.topBarTitleSpacing,
        backgroundColor: const Color(0xFFF5F1EB),
        elevation: 0,
        leadingWidth: AppSpacing.topBarSideWidth,
        leading: GestureDetector(
          onTap: () {
            _clearCurrentOpenChatIfOwnedNow();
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
          child: VihiPressable(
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
                          _peerTitleName.isNotEmpty
                              ? _peerTitleName[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _peerTitleName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTypography.topBarTitle.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      _buildPresenceSubtitle(context, presence),
                    ].whereType<Widget>().toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showChatSafetyActions,
            icon: const Icon(
              Icons.more_vert,
              color: Color(0xFF292D32),
              size: 24,
            ),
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
                            session.resolveConversationError!,
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            ref
                                .read(
                                  chatSessionNotifierProvider(
                                    _sessionKey,
                                  ).notifier,
                                )
                                .resolveConversationAndLoadMessages();
                          },
                          child: Text(context.l10n.retry),
                        ),
                      ],
                    ),
                  ),
                ),
              Builder(
                builder: (context) {
                  final items = activeWorkflowViews
                      .where((view) => view.hasRibbonItem())
                      .map((view) => view.ribbonItem)
                      .toList(growable: false);
                  if (items.isEmpty) return const SizedBox.shrink();
                  final ribbonIndex = _ribbonIndex.clamp(0, items.length - 1);
                  return GigRibbon(
                    items: items,
                    currentIndex: ribbonIndex,
                    peerFirstName: _peerFirstName,
                    onIndexChanged: (i) => setState(() => _ribbonIndex = i),
                    onViewDetails: (item) => _showGigDetailsDialog(item),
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
                            ? isInitialMessageLoadPending
                                  ? const _ChatMessagesSkeleton()
                                  : Center(
                                      child: Text(
                                        context.l10n.startConversation,
                                        style: const TextStyle(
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
                                  final lastNonSystemMessageIndex =
                                      _lastNonSystemMessageIndex(_msg);

                                  return NotificationListener<
                                    UserScrollNotification
                                  >(
                                    onNotification: (n) {
                                      // Close keyboard and attachment menu on user scroll (not programmatic).
                                      if (n.direction != ScrollDirection.idle) {
                                        if (_programmaticScrollSuppressionDepth >
                                            0) {
                                          return false;
                                        }
                                        _manualScrollEpoch++;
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
                                          if (session.hasMoreOlder) {
                                            return session.isLoadingOlder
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
                                        if (index == listItemCount - 1) {
                                          return const SizedBox(height: 1);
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
                                              children: [
                                                const Expanded(
                                                  child: Divider(thickness: 1),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                      ),
                                                  child: Text(
                                                    context.l10n.unreadMessages,
                                                    style: const TextStyle(
                                                      color: AppColors
                                                          .textTertiary,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                const Expanded(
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
                                            messageIndex >= _msg.length) {
                                          return const SizedBox.shrink();
                                        }

                                        final msg = _msg[messageIndex];
                                        final bool isSystemMessage =
                                            _isSystemMessage(msg.type);
                                        final bool showMeta =
                                            _shouldShowMessageMeta(
                                              message: msg,
                                              messageIndex: messageIndex,
                                              lastNonSystemMessageIndex:
                                                  lastNonSystemMessageIndex,
                                            );
                                        final bool canToggleMeta =
                                            !isSystemMessage &&
                                            messageIndex !=
                                                lastNonSystemMessageIndex;
                                        final messageBubble =
                                            _buildMessageBubble(msg);
                                        final constrainedBubble =
                                            isSystemMessage
                                            ? messageBubble
                                            : Align(
                                                alignment: msg.isMe
                                                    ? Alignment.centerRight
                                                    : Alignment.centerLeft,
                                                widthFactor: 1,
                                                child: ConstrainedBox(
                                                  constraints: BoxConstraints(
                                                    maxWidth:
                                                        _messageBubbleMaxWidth(
                                                          context,
                                                          msg,
                                                        ),
                                                  ),
                                                  child: Listener(
                                                    behavior: HitTestBehavior
                                                        .translucent,
                                                    onPointerDown: canToggleMeta
                                                        ? (event) =>
                                                              _beginMessageMetaTap(
                                                                event.pointer,
                                                                event.position,
                                                              )
                                                        : null,
                                                    onPointerCancel:
                                                        canToggleMeta
                                                        ? (event) =>
                                                              _cancelMessageMetaTap(
                                                                event.pointer,
                                                              )
                                                        : null,
                                                    onPointerUp: canToggleMeta
                                                        ? (event) =>
                                                              _endMessageMetaTap(
                                                                pointer: event
                                                                    .pointer,
                                                                position: event
                                                                    .position,
                                                                message: msg,
                                                              )
                                                        : null,
                                                    child: messageBubble,
                                                  ),
                                                ),
                                              );
                                        final bubble = AnimatedPadding(
                                          duration:
                                              _kMessageMetaAnimationDuration,
                                          curve: Curves.easeOutCubic,
                                          padding: EdgeInsets.only(
                                            bottom: showMeta ? 18 : 10,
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
                                                    _peerAvatarUrl != null &&
                                                            _peerAvatarUrl!
                                                                .isNotEmpty
                                                        ? CircleAvatar(
                                                            radius: 16,
                                                            backgroundImage:
                                                                VihiImage.provider(
                                                                  _peerAvatarUrl!,
                                                                ),
                                                          )
                                                        : CircleAvatar(
                                                            backgroundColor:
                                                                AppColors
                                                                    .divider,
                                                            radius: 16,
                                                            child: Text(
                                                              _peerFirstName
                                                                      .isNotEmpty
                                                                  ? _peerFirstName[0]
                                                                        .toUpperCase()
                                                                  : '?',
                                                              style: TextStyle(
                                                                fontSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: AppColors
                                                                    .textPrimary,
                                                              ),
                                                            ),
                                                          ),
                                                    const SizedBox(width: 8),
                                                  ],
                                                  Flexible(
                                                    fit: FlexFit.loose,
                                                    child: constrainedBubble,
                                                  ),
                                                ],
                                              ),
                                              if (!isSystemMessage)
                                                _buildMessageMeta(
                                                  msg,
                                                  visible: showMeta,
                                                ),
                                            ],
                                          ),
                                        );

                                        final shouldAnimateEntrance =
                                            _shouldAnimateMessageEntrance(msg);
                                        final animatedBubble =
                                            shouldAnimateEntrance
                                            ? _buildMessageEntranceTransition(
                                                message: msg,
                                                child: bubble,
                                              )
                                            : bubble;

                                        final trackingMessageId = msg.id
                                            ?.trim();
                                        if (!msg.isMe &&
                                            trackingMessageId != null &&
                                            trackingMessageId.isNotEmpty) {
                                          return VisibilityDetector(
                                            key: ValueKey<String>(
                                              'msg_$trackingMessageId',
                                            ),
                                            onVisibilityChanged: (info) {
                                              if (!mounted) return;
                                              if (info.visibleFraction < 0.6) {
                                                return;
                                              }
                                              _preloadHlsForMessage(msg);
                                              if (!msg.readByMe) {
                                                _onUnreadMessageVisible(
                                                  messageIndex,
                                                  msg,
                                                );
                                              }
                                            },
                                            child: animatedBubble,
                                          );
                                        }

                                        return animatedBubble;
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    // Overlapping Attachment Menu
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              ...previousChildren,
                              ...?currentChild == null ? null : [currentChild],
                            ],
                          );
                        },
                        transitionBuilder: (child, animation) {
                          final curved = CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          );
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.16),
                              end: Offset.zero,
                            ).animate(curved),
                            child: FadeTransition(
                              opacity: curved,
                              child: ScaleTransition(
                                scale: Tween<double>(
                                  begin: 0.97,
                                  end: 1,
                                ).animate(curved),
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: _showAttributes && !_isConversationBlocked
                            ? AttachmentMenu(
                                onGalleryTap: _handleGallery,
                                onCameraTap: _handleCamera,
                                onLocationTap: _handleLocation,
                                onFileTap: _handleFile,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    if (_pendingNewMessagesCount > 0 && !_showAttributes)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 16,
                        child: Center(
                          child: VihiPressable(
                            decoration: BoxDecoration(
                              color: const Color(0xFF262A30),
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x24000000),
                                  blurRadius: 18,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(999),
                            onTap: _jumpToBottomFromPill,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _pendingNewMessagesCount == 1
                                      ? '1 new message'
                                      : '$_pendingNewMessagesCount new messages',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.fromLTRB(
                      10,
                      keyboardOpen ? 4 : 8,
                      10,
                      keyboardOpen ? 4 : 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: keyboardOpen ? 0.02 : 0.03,
                          ),
                          blurRadius: keyboardOpen ? 8 : 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      minimum: EdgeInsets.only(bottom: keyboardOpen ? 0 : 1),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Ribbon & Quick Chat temporarily disabled:
                          // if (_isHired && !_isTyping) ...[
                          //   ActionChipsSection(
                          //     isGigSeeker: _isGigSeeker,
                          //     onSendMessage: (text) => _sendMessage(text),
                          //     onSendLocation: _handleLocation,
                          //     onScheduleTiming: _showScheduleDialog,
                          //   ),
                          //   const SizedBox(height: AppSpacing.md),
                          // ] else if (!hasMessages && !_isHired) ...[
                          //   QuickChatSection(
                          //     isGigSeeker: _isGigSeeker,
                          //     onSendMessage: (text) => _sendMessage(text),
                          //   ),
                          //   const SizedBox(height: AppSpacing.md),
                          // ],
                          if (_blockedByPeer)
                            ChatBlockedNotice(
                              title: context.l10n.chatBlockedByPeerTitle,
                              message: context.l10n.chatBlockedByPeerMessage,
                            )
                          else if (_blockedByMe)
                            ChatBlockedActionBar(
                              deleteLabel: context.l10n.chatDeleteChat,
                              unblockLabel: context.l10n.unblock,
                              onDeleteChat: _confirmDeleteChat,
                              onUnblock: _confirmUnblock,
                            )
                          else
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
                        ],
                      ),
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
                        context.l10n.sendingMediaProgress(
                          _sendingMediaCurrent,
                          _sendingMediaTotal,
                        ),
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
    return type == MessageType.workflowEvent;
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
            fontFamily: context.appFontScheme.bodyFontFamily,
            color: AppColors.success,
            fontSize: 12,
            fontWeight: FontWeight.w300,
            height: 1.4,
            letterSpacing: 12 * 0.05,
          ),
        );
      case PresenceLastSeen(:final at):
        return Text(
          l10n.chatPeerLastSeen(
            formatCompactRelativeOrDateForContext(context, at),
          ),
          style: TextStyle(
            fontFamily: context.appFontScheme.bodyFontFamily,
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

  String _messageMetaLabel(ChatMessage message) {
    final timeLabel = DateFormat('h:mm a').format(message.time);
    if (!message.isMe) return timeLabel;

    final data = message.data;
    final status = switch (true) {
      _ when data?['sendFailed'] == true || data?['uploadFailed'] == true =>
        'Failed',
      _ when !message.isPersisted =>
        (data?['uploading'] == true) ? 'Sending...' : 'Sending',
      _ when message.isSeenByPeer(_viewerUserId) => 'Seen',
      _ when message.isDeliveredToPeer(_viewerUserId) => 'Delivered',
      _ => 'Sent',
    };
    return '$timeLabel · $status';
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    switch (msg.type) {
      case MessageType.text:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: msg.isMe ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(msg.isMe ? 16 : 4),
              topRight: const Radius.circular(16),
              bottomLeft: const Radius.circular(16),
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
              ? () => _retryQueuedMessage(msg)
              : null,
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
              ? () => _retryQueuedMessage(msg)
              : null,
        );
      case MessageType.contentShare:
        _preloadHlsForMessage(msg);
        return VideoShareMessageBubble(
          message: msg,
          conversationId: _effectiveConversationId,
        );
      case MessageType.profileShare:
        return ProfileShareMessageBubble(message: msg);
      case MessageType.location:
        return LocationMessageBubble(
          message: msg,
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
              ? () => _retryQueuedMessage(msg)
              : null,
        );
      case MessageType.schedule:
        return ScheduleMessageBubble(
          message: msg,
          onConfirm: () => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.confirmed))),
          onChangeTime: _showScheduleDialog,
        );
      case MessageType.workflowEvent:
        return SmartMessageRenderer(
          message: msg,
          activeView: msg.workflowInstanceId == null
              ? null
              : _workflowViewFor(msg.workflowInstanceId!),
          isLatestWorkflowCard: _isLatestLoadedWorkflowCard(msg),
          actionsLocked:
              msg.workflowInstanceId != null &&
              _isWorkflowActionLocked(msg.workflowInstanceId!),
          peerFirstName: _peerFirstName,
          onWorkflowActionPressed: (card, action) {
            _handleWorkflowCardAction(card, action);
          },
          onGigTitlePressed: _showGigDetailsDialogForCard,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
