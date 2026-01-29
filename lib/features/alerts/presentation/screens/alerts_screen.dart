import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/persistent_bottom_nav_bar.dart';

enum AlertType { bid, like, comment }

class AlertItem {
  final String id;
  final AlertType type;
  final String userName;
  final String userAvatar;
  final String timeAgo;
  final String? bidAmount;
  final String? commentText;
  final String? thumbnailImage;
  final bool? isBestMatch;
  bool isAccepted;

  AlertItem({
    required this.id,
    required this.type,
    required this.userName,
    required this.userAvatar,
    required this.timeAgo,
    this.bidAmount,
    this.commentText,
    this.thumbnailImage,
    this.isBestMatch,
    this.isAccepted = false,
  });
}

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Set<String> _acceptedBids = {};
  final Set<String> _deniedBids = {};
  final Set<String> _removedBids = {};
  final Map<String, Timer> _denyTimers = {};

  final List<AlertItem> _allAlerts = [
    AlertItem(
      id: '1',
      type: AlertType.bid,
      userName: 'Moreca',
      userAvatar: '',
      timeAgo: '2 mins ago',
      bidAmount: '\$220',
      thumbnailImage: '',
      isBestMatch: true,
    ),
    AlertItem(
      id: '2',
      type: AlertType.bid,
      userName: 'Vishi',
      userAvatar: '',
      timeAgo: '30 mins ago',
      bidAmount: '\$240',
      thumbnailImage: '',
      isBestMatch: false,
    ),
    AlertItem(
      id: '3',
      type: AlertType.comment,
      userName: 'Sowmik',
      userAvatar: '',
      timeAgo: '35 mins ago',
      commentText: 'Ouch!',
    ),
    AlertItem(
      id: '4',
      type: AlertType.like,
      userName: 'Kyliee',
      userAvatar: '',
      timeAgo: '2 hr ago',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Rebuild when tab changes
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    // Cancel all pending timers
    for (var timer in _denyTimers.values) {
      timer.cancel();
    }
    _denyTimers.clear();
    super.dispose();
  }

  void _handleAcceptBid(String bidId) {
    setState(() {
      _acceptedBids.add(bidId);
    });
  }

  void _handleDenyBid(String bidId) {
    setState(() {
      _deniedBids.add(bidId);
    });
    // Remove after 3 seconds
    final timer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _removedBids.add(bidId);
          _denyTimers.remove(bidId);
        });
      }
    });
    _denyTimers[bidId] = timer;
  }

  void _handleUndoDeny(String bidId) {
    // Cancel the removal timer if it exists
    _denyTimers[bidId]?.cancel();
    _denyTimers.remove(bidId);

    setState(() {
      _deniedBids.remove(bidId);
      _removedBids.remove(bidId);
    });
  }

  List<AlertItem> _getFilteredAlerts(int tabIndex) {
    // Filter out removed bids
    final activeAlerts = _allAlerts
        .where((alert) => !_removedBids.contains(alert.id))
        .toList();

    switch (tabIndex) {
      case 0: // All
        return activeAlerts;
      case 1: // Bids
        return activeAlerts
            .where((alert) => alert.type == AlertType.bid)
            .toList();
      case 2: // Likes
        return activeAlerts
            .where((alert) => alert.type == AlertType.like)
            .toList();
      case 3: // Comments
        return activeAlerts
            .where((alert) => alert.type == AlertType.comment)
            .toList();
      default:
        return activeAlerts;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pushReplacement(AppRoutes.feed),
        ),
        title: Text(
          'Alerts',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      // inside build(), replace the existing body: Column(...) with:

      body: Column(
        children: [
          // thin divider under the AppBar (like your Figma frame)
          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFCED4DA),
          ),
          const SizedBox(height: 8),

          // Figma‑style filter chips: All, Bids, Likes, Comments
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _FilterChipButton(
                  label: 'All',
                  isSelected: _tabController.index == 0,
                  onTap: () => _tabController.animateTo(0),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Bids',
                  isSelected: _tabController.index == 1,
                  onTap: () => _tabController.animateTo(1),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Likes',
                  isSelected: _tabController.index == 2,
                  onTap: () => _tabController.animateTo(2),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Comments',
                  isSelected: _tabController.index == 3,
                  onTap: () => _tabController.animateTo(3),
                  minWidth: 93, // wider like the Figma "Comments" pill
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Tab content (unchanged behaviour)
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: List.generate(4, (index) {
                final alerts = _getFilteredAlerts(index);
                return _buildAlertsList(alerts);
              }),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const PersistentBottomNavBar(
        currentIndex: 3,
      ),
    );
  }

  Widget _buildAlertsList(List<AlertItem> alerts) {
    if (alerts.isEmpty) {
      return Center(
        child: Text(
          'No alerts',
          style: TextStyle(color: Colors.grey[600], fontSize: 16),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final alert = alerts[index];
        final isAccepted = _acceptedBids.contains(alert.id);
        final isDenied = _deniedBids.contains(alert.id);

        switch (alert.type) {
          case AlertType.bid:
            return _BidCard(
              alert: alert,
              isAccepted: isAccepted,
              isDenied: isDenied,
              onAccept: () => _handleAcceptBid(alert.id),
              onDeny: () => _handleDenyBid(alert.id),
              onUndo: () => _handleUndoDeny(alert.id),
            );
          case AlertType.like:
            return _LikeCard(alert: alert);
          case AlertType.comment:
            return _CommentCard(alert: alert);
        }
      },
    );
  }
}

class _BidCard extends StatelessWidget {
  final AlertItem alert;
  final bool isAccepted;
  final bool isDenied;
  final VoidCallback onAccept;
  final VoidCallback onDeny;
  final VoidCallback onUndo;

  const _BidCard({
    required this.alert,
    required this.isAccepted,
    required this.isDenied,
    required this.onAccept,
    required this.onDeny,
    required this.onUndo,
  });

  // Figma node 5162-33969 / Frame1000004732: exact colors and layout
  static const Color _orangeAccent = Color(0xFFF16D34);
  static const Color _textTitle = Color(0xFF1D1B20);
  static const Color _textBody = Color(0xFF49454F);
  static const Color _dividerColor = Color(0xFFE9ECEF);
  static const Color _bestMatchBg = Color(0xFFFFF3ED);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            offset: const Offset(0, 0),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top row: title + bidder left, pill + time right
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bid alert',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                        color: _textTitle,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      alert.userName,
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                        color: _textBody,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (alert.isBestMatch == true)
                    Container(
                      decoration: BoxDecoration(
                        color: _bestMatchBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      child: Text(
                        'Best match',
                        style: TextStyle(
                          fontFamily: 'Nunito Sans',
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                          height: 1.5,
                          color: _orangeAccent,
                        ),
                      ),
                    ),
                  if (alert.isBestMatch == true) const SizedBox(height: 8),
                  Text(
                    alert.timeAgo,
                    style: TextStyle(
                      fontFamily: 'Nunito Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                      color: _textBody,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: _dividerColor, thickness: 1, height: 1),
          const SizedBox(height: 12),
          // Bottom row: BID AMOUNT + amount left, actions right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BID AMOUNT',
                    style: TextStyle(
                      fontFamily: 'Nunito Sans',
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                      color: _textTitle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    alert.bidAmount ?? '—',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                      color: _textBody,
                    ),
                  ),
                ],
              ),
              if (isAccepted)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Accepted',
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 14,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(28),
                      child: InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(28),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          child: Text(
                            'Chat',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else if (isDenied)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cancel, color: Colors.red, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      'Denied',
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 14,
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(28),
                      child: InkWell(
                        onTap: onUndo,
                        borderRadius: BorderRadius.circular(28),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          child: Text(
                            'Undo',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Material(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(28),
                      child: InkWell(
                        onTap: onDeny,
                        borderRadius: BorderRadius.circular(28),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          child: Text(
                            'Deny',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(28),
                      child: InkWell(
                        onTap: onAccept,
                        borderRadius: BorderRadius.circular(28),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          child: Text(
                            'Accept',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LikeCard extends StatelessWidget {
  final AlertItem alert;

  const _LikeCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Like',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${alert.userName} has liked your video.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  alert.timeAgo,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  final AlertItem alert;

  const _CommentCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Comment',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${alert.userName} has commented: "${alert.commentText ?? ""}"',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  alert.timeAgo,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double minWidth;

  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.minWidth = 58,
  });

  @override
  Widget build(BuildContext context) {
    final Color selectedColor = AppColors.primary;
    final Color borderColor =
        isSelected ? selectedColor : const Color(0xFFAAAAAA);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(
          minWidth: minWidth,
          minHeight: 27,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? selectedColor : const Color(0xFF6C757D),
          ),
        ),
      ),
    );
  }
}