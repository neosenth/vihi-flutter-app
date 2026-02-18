import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../../app.dart';
import '../../../job/data/repositories/job_repository.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';

/// Filter for bid history list
enum BidHistoryFilter { all, pending, accepted }

/// Bid urgency for status tag
enum BidUrgency { urgent, regular }

class BidHistoryEntry {
  final String id;
  final String jobId;
  final String jobTitle;
  final String bidderName;
  final BidUrgency urgency;
  final String date;
  final String bidAmount;

  BidHistoryEntry({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.bidderName,
    required this.urgency,
    required this.date,
    required this.bidAmount,
  });
}

class BidHistoryScreen extends ConsumerStatefulWidget {
  const BidHistoryScreen({super.key});

  @override
  ConsumerState<BidHistoryScreen> createState() => _BidHistoryScreenState();
}

class _BidHistoryScreenState extends ConsumerState<BidHistoryScreen> {
  BidHistoryFilter _selectedFilter = BidHistoryFilter.all;
  List<BidHistoryEntry> _bids = [];
  bool _loading = true;
  String? _error;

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

  @override
  void initState() {
    super.initState();
    _loadBids();
  }

  Future<void> _loadBids() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final repo = ref.read(jobRepositoryProvider);
    final statusFilter = _selectedFilter == BidHistoryFilter.pending
        ? 'pending'
        : _selectedFilter == BidHistoryFilter.accepted
            ? 'accepted'
            : null;
    final result = await repo.getMyBids(
      statusFilter: statusFilter,
      page: 1,
      pageSize: 50,
    );
    if (!mounted) return;
    if (result.isSuccess && result.data != null) {
      final response = result.data as jobv1.GetMyBidsResponse;
      final list = response.bids.map(_bidToEntry).toList();
      setState(() {
        _bids = list;
        _loading = false;
        _error = null;
      });
    } else {
      setState(() {
        _bids = [];
        _loading = false;
        _error = result.error ?? 'Failed to load bids';
      });
    }
  }

  static BidHistoryEntry _bidToEntry(jobv1.Bid bid) {
    final createdAtSec = bid.createdAt.toInt();
    final date = createdAtSec > 0
        ? DateTime.fromMillisecondsSinceEpoch(createdAtSec * 1000)
        : DateTime.now();
    final dateStr = DateFormat('d MMM yyyy').format(date);
    final urgency = bid.status == jobv1.BidStatus.BID_STATUS_PENDING
        ? BidUrgency.urgent
        : BidUrgency.regular;
    final bidderName = bid.hasBidder()
        ? (bid.bidder.displayName.isNotEmpty
            ? bid.bidder.displayName
            : bid.bidder.username)
        : '—';
    final currency = bid.currency.isNotEmpty ? bid.currency : 'INR';
    final amount = '$currency ${bid.amount.toInt()}';
    return BidHistoryEntry(
      id: bid.id,
      jobId: bid.jobId,
      jobTitle: 'Job',
      bidderName: bidderName,
      urgency: urgency,
      date: dateStr,
      bidAmount: amount,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy, color: Colors.black),
          onPressed: () => context.push(AppRoutes.settings),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.bidHistory,
          style: const TextStyle(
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
                    onTap: () {
                      setState(() => _selectedFilter = BidHistoryFilter.all);
                      _loadBids();
                    },
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Pending',
                    isSelected: _selectedFilter == BidHistoryFilter.pending,
                    onTap: () {
                      setState(() => _selectedFilter = BidHistoryFilter.pending);
                      _loadBids();
                    },
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Accepted',
                    isSelected: _selectedFilter == BidHistoryFilter.accepted,
                    onTap: () {
                      setState(() => _selectedFilter = BidHistoryFilter.accepted);
                      _loadBids();
                    },
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                ],
              ),
            ),
            // Bid cards list
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: _textBody),
                                ),
                                const SizedBox(height: 16),
                                TextButton(
                                  onPressed: _loadBids,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _bids.isEmpty
                          ? Center(
                              child: Text(
                                'No bids yet.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _textMuted,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(
                                left: AppSpacing.pagePaddingHorizontal,
                                right: AppSpacing.pagePaddingHorizontal,
                                bottom: AppSpacing.xl,
                              ),
                              itemCount: _bids.length,
                              itemBuilder: (context, index) {
                                final entry = _bids[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _BidHistoryCard(
                                    entry: entry,
                                    orangeAccent: _orangeAccent,
                                    textTitle: _textTitle,
                                    textBody: _textBody,
                                    dividerColor: _dividerColor,
                                    urgentBg: _urgentBg,
                                    regularBg: _regularBg,
                                    regularText: _regularText,
                                    onViewDetails: () => context.push(
                                      AppRoutes.jobDetailWith(entry.jobId),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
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
                      Iconsax.arrow_right_copy,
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
