import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'confirm_hiring_screen.dart';

import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/chat_message.dart';
import '../widgets/chat_action_sections.dart';
import '../widgets/chat_banner.dart';
import '../widgets/chat_input_widgets.dart';
import '../widgets/dialogs/cancel_job_bottom_sheet.dart';
import '../widgets/dialogs/happy_code_dialog.dart';
import '../widgets/dialogs/hire_dialog.dart';
import '../widgets/dialogs/job_details_dialog.dart';
import '../widgets/dialogs/job_offer_dialog.dart';

import '../widgets/dialogs/rating_dialog.dart';
import '../widgets/dialogs/report_block_dialogs.dart';
import '../widgets/dialogs/schedule_dialog.dart';
import '../widgets/dialogs/verification_dialog.dart';
import '../widgets/message_bubbles/connection_request_bubble.dart';
import '../widgets/message_bubbles/document_message_bubble.dart';
import '../widgets/message_bubbles/image_message_bubble.dart';
import '../widgets/message_bubbles/location_message_bubble.dart';
import '../widgets/message_bubbles/misc_message_bubbles.dart';
import '../widgets/message_bubbles/schedule_message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final String? userName;
  final String? userAvatar;

  const ChatScreen({super.key, this.userName, this.userAvatar});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  late String _engineerName;
  bool _showAttributes = false;
  bool _isTyping = false;
  bool _isHired = false;
  bool _jobInProgress = false;
  bool _isJobSeeker = false;
  bool _isConnectionAccepted = false;
  bool _isJobCompleted = false;

  @override
  void initState() {
    super.initState();
    _engineerName = widget.userName ?? 'Moreca';
    _isJobSeeker = _engineerName == 'Shweta' || _engineerName == 'Lorenzo';

    if (_engineerName == 'Shweta') {
      _messages.add(
        ChatMessage(
          text: 'Hey!',
          isMe: false,
          time: DateTime.now().subtract(const Duration(minutes: 5)),
          type: MessageType.text,
        ),
      );
    } else if (_engineerName == 'Lorenzo') {
      _messages.addAll([
        ChatMessage(
          text: 'My sink is broken.',
          isMe: false,
          time: DateTime.now().subtract(const Duration(minutes: 10)),
          type: MessageType.text,
        ),
        ChatMessage(
          text: 'Ok, I understood.',
          isMe: true,
          time: DateTime.now().subtract(const Duration(minutes: 5)),
          type: MessageType.text,
        ),
      ]);
      _isConnectionAccepted = true;
    }

    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {
      _isTyping = _textController.text.trim().isNotEmpty;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(
    String text, {
    MessageType type = MessageType.text,
    Map<String, dynamic>? data,
  }) {
    if (text.trim().isEmpty && data == null) return;

    final isFirstMessageSent = !_messages.any((m) => m.isMe);

    setState(() {
      _messages.add(
        ChatMessage(
          text: text,
          isMe: true,
          time: DateTime.now(),
          type: type,
          data: data,
        ),
      );
      _textController.clear();
      _isTyping = false;
      _showAttributes = false;
    });

    _scrollToBottom();

    // Show Accept Offer Dialog if first message sent by Job Seeker
    if (isFirstMessageSent && _isJobSeeker) {
      _showAcceptOfferDialog();
    }

    // Mock replies for demo
    if (text.toLowerCase().contains('fix') ||
        text.toLowerCase().contains('sink')) {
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

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleMedia() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _sendMessage(
        'Image',
        type: MessageType.image,
        data: {'path': image.path},
      );
    }
  }

  Future<void> _handleCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      _sendMessage(
        'Camera Image',
        type: MessageType.image,
        data: {'path': image.path},
      );
    }
  }

  Future<void> _handleLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        _sendMessage(
          'My current location',
          type: MessageType.location,
          data: {
            'lat': position.latitude,
            'lon': position.longitude,
            'address': 'Current Location',
            'mapUrl': 'https://tile.openstreetmap.org/15/16373/10896.png',
          },
        );
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  Future<void> _handleDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      PlatformFile file = result.files.first;
      _sendMessage(
        file.name,
        type: MessageType.document,
        data: {
          'name': file.name,
          'size': '${(file.size / 1024).toStringAsFixed(1)} KB',
        },
      );
    }
  }

  void _showJobDetailsDialog() {
    showDialog(
      context: context,
      builder: (context) => JobDetailsDialog(
        isJobCompleted: _isJobCompleted,
        jobInProgress: _jobInProgress,
        isHired: _isHired,
        isJobSeeker: _isJobSeeker,
        onCancelJob: _showCancelJobBottomSheet,
        onReject: () => Navigator.pop(context),
        onStart: () {
          if (_isJobSeeker) {
            setState(() => _jobInProgress = true);
          } else if (_isHired) {
            _showVerificationDialog();
          }
        },
        onHire: _showHireDialog,
        onMarkAsDone: _showHappyCodeDialog,
      ),
    );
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

  void _showHireDialog() {
    showDialog(
      context: context,
      builder: (context) => HireDialog(
        engineerName: _engineerName,
        onHiringConfirmed: (confirmed) {
          if (confirmed) {
            setState(() {
              _isHired = true;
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
      ),
    );
  }

  void _showHappyCodeDialog() {
    showDialog(
      context: context,
      builder: (context) => HappyCodeDialog(
        onSuccess: () {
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
          _showRatingDialog();
        },
      ),
    );
  }

  void _showRatingDialog() {
    showDialog(
      context: context,
      builder: (context) => RatingDialog(
        engineerName: _engineerName,
        onSubmit: (rating, review) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Thank you for your feedback!')),
          );
        },
      ),
    );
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

          // Show the premium Hiring Animation screen
          final confirmed = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ConfirmHiringScreen(
                engineerName: _engineerName,
                isJobSeeker: true,
              ),
            ),
          );

          if (confirmed == true && mounted) {
            setState(() {
              _isConnectionAccepted = true;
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

  void _showCancelJobBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CancelJobBottomSheet(
        onCancelJob: (reason) {
          setState(() => _isHired = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Job cancelled successfully'),
              backgroundColor: Colors.red,
            ),
          );
        },
      ),
    );
  }

  void _showReportDialog() {
    showDialog(
      context: context,
      builder: (context) => ReportDialog(
        onReport: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User reported successfully')),
          );
        },
      ),
    );
  }

  void _showBlockDialog() {
    showDialog(
      context: context,
      builder: (context) => BlockDialog(
        onBlock: () {
          context.pop(); // Go back from chat
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('User blocked')));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMessages = _messages.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.iconPrimary),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.divider,
              radius: 18,
              child: Text(
                _engineerName.isNotEmpty ? _engineerName[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _engineerName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Online',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.iconPrimary),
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
                    Icon(Iconsax.flag, color: AppColors.textPrimary, size: 20),
                    SizedBox(width: 8),
                    Text('Report'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(Iconsax.forbidden_2, color: AppColors.error, size: 20),
                    SizedBox(width: 8),
                    Text('Block', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (hasMessages)
            ChatBanner(
              isJobCompleted: _isJobCompleted,
              jobInProgress: _jobInProgress,
              isHired: _isHired,
              onViewDetails: _showJobDetailsDialog,
            ),

          Expanded(
            child: Container(
              color: AppColors.backgroundSecondary,
              child: !hasMessages
                  ? const Center(
                      child: Text(
                        'Start a conversation',
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final bool isSystemMessage = _isSystemMessage(msg.type);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: isSystemMessage
                                ? CrossAxisAlignment.center
                                : msg.isMe
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: isSystemMessage
                                    ? MainAxisAlignment.center
                                    : msg.isMe
                                    ? MainAxisAlignment.end
                                    : MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!msg.isMe && !isSystemMessage) ...[
                                    CircleAvatar(
                                      backgroundColor: AppColors.divider,
                                      radius: 16,
                                      child: Text(
                                        _engineerName.isNotEmpty
                                            ? _engineerName[0].toUpperCase()
                                            : '?',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Flexible(child: _buildMessageBubble(msg)),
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
                                    DateFormat('h:mm a').format(msg.time),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),

          // Action Sections & Input
          Container(
            color: AppColors.backgroundSecondary,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_isConnectionAccepted && hasMessages)
                  ConnectionRequestBubble(
                    onAllow: () => setState(() => _isConnectionAccepted = true),
                    onBlock: _showBlockDialog,
                  ),

                if ((_isConnectionAccepted && !_isJobCompleted) ||
                    !hasMessages) ...[
                  if (_showAttributes)
                    AttachmentMenu(
                      onMediaTap: _handleMedia,
                      onCameraTap: _handleCamera,
                      onLocationTap: _handleLocation,
                      onDocumentTap: _handleDocument,
                    ),

                  const SizedBox(height: AppSpacing.md),

                  if (!hasMessages)
                    QuickChatSection(
                      isJobSeeker: _isJobSeeker,
                      onSendMessage: (text) => _sendMessage(text),
                    )
                  else if (!_isTyping)
                    ActionChipsSection(
                      isJobSeeker: _isJobSeeker,
                      onSendMessage: (text) => _sendMessage(text),
                      onSendLocation: _handleLocation,
                      onScheduleTiming: _showScheduleDialog,
                    ),

                  const SizedBox(height: AppSpacing.md),
                ],

                if (_isConnectionAccepted || !hasMessages)
                  ChatInputField(
                    controller: _textController,
                    onSendMessage: (text) => _sendMessage(text),
                    onToggleAttachments: () =>
                        setState(() => _showAttributes = !_showAttributes),
                    onCameraTap: _handleCamera,
                    isTyping: _isTyping,
                    showAttachments: _showAttributes,
                  ),

                SizedBox(
                  height: MediaQuery.of(context).viewInsets.bottom > 0 ? 0 : 20,
                ),
              ],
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
        type == MessageType.jobCompleted;
  }

  Widget _buildMessageBubble(ChatMessage msg) {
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
        return ImageMessageBubble(message: msg);
      case MessageType.location:
        return LocationMessageBubble(
          message: msg,
          onTap: () async {
            final lat = msg.data?['lat'];
            final lon = msg.data?['lon'];
            if (lat != null && lon != null) {
              final url =
                  'https://www.google.com/maps/search/?api=1&query=$lat,$lon';
              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url));
              }
            }
          },
        );
      case MessageType.document:
        return DocumentMessageBubble(message: msg);
      case MessageType.schedule:
        return ScheduleMessageBubble(
          message: msg,
          onConfirm: () => ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Confirmed!'))),
          onChangeTime: _showScheduleDialog,
        );
      case MessageType.hired:
        return HiredBubble(employerName: _engineerName);
      case MessageType.verificationSuccess:
        return VerificationSuccessBubble(engineerName: _engineerName);
      case MessageType.happyCode:
        return HappyCodeBubble(message: msg);
      case MessageType.jobCompleted:
        return const JobCompletedBubble();
      default:
        return const SizedBox.shrink();
    }
  }
}
