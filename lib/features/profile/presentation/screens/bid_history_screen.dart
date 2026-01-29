import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/persistent_bottom_nav_bar.dart';

/// Filter for bid history list
enum BidHistoryFilter { all, pending, accepted }

/// Bid urgency for status tag
enum BidUrgency { urgent, regular }

class BidHistoryEntry {
  final String id;
  final String jobTitle;
  final String bidderName;
  final BidUrgency urgency;
  final String date;
  final String bidAmount;

  BidHistoryEntry({
    required this.id,
    required this.jobTitle,
    required this.bidderName,
    required this.urgency,
    required this.date,
    required this.bidAmount,
  });
}

class BidHistoryScreen extends StatefulWidget {
  const BidHistoryScreen({super.key});

  @override
  State<BidHistoryScreen> createState() => _BidHistoryScreenState();
}

class _BidHistoryScreenState extends State<BidHistoryScreen> {
  BidHistoryFilter _selectedFilter = BidHistoryFilter.all;

  static const Color _orangeAccent = Color(0xFFF16D34);
  static const Color _textTitle = Color(0xFF1D1B20);
  static const Color _textBody = Color(0xFF49454F);
  static const Color _textMuted = Color(0xFF6C757D);
  static const Color _borderGrey = Color(0xFFAAAAAA);
  static const Color _dividerColor = Color(0xFFE9ECEF);
  static const Color _urgentBg = Color(0xFFFFF3ED);
  static const Color _regularBg = Color(0xFFE8F4FD);
  static const Color _regularText = Color(0xFF2196F3);
  static const Color _appBarTitle = Color(0xFF49454F);

  final List<BidHistoryEntry> _bids = [
    BidHistoryEntry(
      id: '1',
      jobTitle: 'AC Unit Repair',
      bidderName: 'Kailash Verma',
      urgency: BidUrgency.urgent,
      date: '15 Dec 2025',
      bidAmount: 'Rs 1000',
    ),
    BidHistoryEntry(
      id: '2',
      jobTitle: 'Re-wiring',
      bidderName: 'Kailash Verma',
      urgency: BidUrgency.urgent,
      date: '14 Nov 2025',
      bidAmount: 'Rs 1250',
    ),
    BidHistoryEntry(
      id: '3',
      jobTitle: 'Inverter Repair',
      bidderName: 'Kailash Verma',
      urgency: BidUrgency.regular,
      date: '10 Nov 2025',
      bidAmount: 'Rs 800',
    ),
    BidHistoryEntry(
      id: '4',
      jobTitle: 'Switchboard Check',
      bidderName: 'Kailash Verma',
      urgency: BidUrgency.regular,
      date: '5 Nov 2025',
      bidAmount: 'Rs 600',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.go(AppRoutes.profile),
        ),
        centerTitle: true,
        title: const Text(
          'Bid History',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            color: _appBarTitle,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Filter pills: All, Pending, Accepted
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  _FilterPill(
                    label: 'All',
                    isSelected: _selectedFilter == BidHistoryFilter.all,
                    onTap: () =>
                        setState(() => _selectedFilter = BidHistoryFilter.all),
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Pending',
                    isSelected: _selectedFilter == BidHistoryFilter.pending,
                    onTap: () => setState(
                        () => _selectedFilter = BidHistoryFilter.pending),
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Accepted',
                    isSelected: _selectedFilter == BidHistoryFilter.accepted,
                    onTap: () => setState(
                        () => _selectedFilter = BidHistoryFilter.accepted),
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                ],
              ),
            ),
            // Bid cards list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(
                  left: AppSpacing.pagePaddingHorizontal,
                  right: AppSpacing.pagePaddingHorizontal,
                  bottom: AppSpacing.xl,
                ),
                itemCount: _bids.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _BidHistoryCard(
                      entry: _bids[index],
                      orangeAccent: _orangeAccent,
                      textTitle: _textTitle,
                      textBody: _textBody,
                      dividerColor: _dividerColor,
                      urgentBg: _urgentBg,
                      regularBg: _regularBg,
                      regularText: _regularText,
                      onViewDetails: () {
                        // Navigate to bid details when implemented
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PersistentBottomNavBar(
        currentIndex: 4, // Profile tab (came from Settings)
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color accentColor;
  final Color borderGrey;
  final Color textMuted;

  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.accentColor,
    required this.borderGrey,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? accentColor : borderGrey,
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Nunito Sans',
            fontSize: 14,
            fontWeight: FontWeight.normal,
            height: 1.5,
            color: isSelected ? accentColor : textMuted,
          ),
        ),
      ),
    );
  }
}

class _BidHistoryCard extends StatelessWidget {
  final BidHistoryEntry entry;
  final Color orangeAccent;
  final Color textTitle;
  final Color textBody;
  final Color dividerColor;
  final Color urgentBg;
  final Color regularBg;
  final Color regularText;
  final VoidCallback onViewDetails;

  const _BidHistoryCard({
    required this.entry,
    required this.orangeAccent,
    required this.textTitle,
    required this.textBody,
    required this.dividerColor,
    required this.urgentBg,
    required this.regularBg,
    required this.regularText,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isUrgent = entry.urgency == BidUrgency.urgent;
    return Container(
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
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: job title + bidder left, urgency pill + date right
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.jobTitle,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                        color: textTitle,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.bidderName,
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                        color: textBody,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isUrgent ? urgentBg : regularBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    child: Text(
                      isUrgent ? 'Urgent' : 'Regular',
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                        color: isUrgent ? orangeAccent : regularText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.date,
                    style: TextStyle(
                      fontFamily: 'Nunito Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                      color: textBody,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: dividerColor, thickness: 1, height: 1),
          const SizedBox(height: 12),
          // Bottom row: BID AMOUNT label + amount left, View Details right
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
                      color: textTitle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.bidAmount,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                      color: textBody,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onViewDetails,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Details',
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                        color: orangeAccent,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 12,
                      color: orangeAccent,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
