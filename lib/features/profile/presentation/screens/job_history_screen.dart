import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/persistent_bottom_nav_bar.dart';

/// Filter for job history list
enum JobHistoryFilter { all, thisMonth, completed }

/// Job urgency for status tag
enum JobUrgency { urgent, regular }

class JobHistoryEntry {
  final String id;
  final String title;
  final String providerName;
  final JobUrgency urgency;
  final String date;
  final double rating;

  JobHistoryEntry({
    required this.id,
    required this.title,
    required this.providerName,
    required this.urgency,
    required this.date,
    required this.rating,
  });
}

class JobHistoryScreen extends StatefulWidget {
  const JobHistoryScreen({super.key});

  @override
  State<JobHistoryScreen> createState() => _JobHistoryScreenState();
}

class _JobHistoryScreenState extends State<JobHistoryScreen> {
  JobHistoryFilter _selectedFilter = JobHistoryFilter.all;

  static const Color _orangeAccent = Color(0xFFF16D34);
  static const Color _topBarBg = Color(0xFFE5DDEB);
  static const Color _textTitle = Color(0xFF1D1B20);
  static const Color _textBody = Color(0xFF49454F);
  static const Color _textMuted = Color(0xFF6C757D);
  static const Color _borderGrey = Color(0xFFAAAAAA);
  static const Color _dividerColor = Color(0xFFE9ECEF);
  static const Color _urgentBg = Color(0xFFFFF3ED);
  static const Color _regularBg = Color(0xFFE8F4FD);
  static const Color _regularText = Color(0xFF2196F3);

  final List<JobHistoryEntry> _jobs = [
    JobHistoryEntry(
      id: '1',
      title: 'Switchboard Repair',
      providerName: 'Rohit Sharma',
      urgency: JobUrgency.urgent,
      date: '15 Dec 2025',
      rating: 4.0,
    ),
    JobHistoryEntry(
      id: '2',
      title: 'AC Wiring Checkup',
      providerName: 'Rohit Sharma',
      urgency: JobUrgency.regular,
      date: '14 Nov 2025',
      rating: 5.0,
    ),
    JobHistoryEntry(
      id: '3',
      title: 'Fan Repairing',
      providerName: 'Rohit Sharma',
      urgency: JobUrgency.urgent,
      date: '10 Nov 2025',
      rating: 3.0,
    ),
    JobHistoryEntry(
      id: '4',
      title: 'Switchboard Check',
      providerName: 'Rohit Sharma',
      urgency: JobUrgency.regular,
      date: '5 Nov 2025',
      rating: 4.5,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: _topBarBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.go(AppRoutes.profile),
        ),
        centerTitle: true,
        title: const Text(
          'Job History',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: _textTitle,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Filter pills
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  _FilterPill(
                    label: 'All',
                    isSelected: _selectedFilter == JobHistoryFilter.all,
                    onTap: () =>
                        setState(() => _selectedFilter = JobHistoryFilter.all),
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'This Month',
                    isSelected:
                        _selectedFilter == JobHistoryFilter.thisMonth,
                    onTap: () => setState(
                        () => _selectedFilter = JobHistoryFilter.thisMonth),
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Completed',
                    isSelected:
                        _selectedFilter == JobHistoryFilter.completed,
                    onTap: () => setState(
                        () => _selectedFilter = JobHistoryFilter.completed),
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                ],
              ),
            ),
            // Job cards list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(
                  left: AppSpacing.pagePaddingHorizontal,
                  right: AppSpacing.pagePaddingHorizontal,
                  bottom: AppSpacing.xl,
                ),
                itemCount: _jobs.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _JobHistoryCard(
                      entry: _jobs[index],
                      orangeAccent: _orangeAccent,
                      textTitle: _textTitle,
                      textBody: _textBody,
                      dividerColor: _dividerColor,
                      urgentBg: _urgentBg,
                      regularBg: _regularBg,
                      regularText: _regularText,
                      onViewDetails: () {
                        // Navigate to job details when implemented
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

class _JobHistoryCard extends StatelessWidget {
  final JobHistoryEntry entry;
  final Color orangeAccent;
  final Color textTitle;
  final Color textBody;
  final Color dividerColor;
  final Color urgentBg;
  final Color regularBg;
  final Color regularText;
  final VoidCallback onViewDetails;

  const _JobHistoryCard({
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
    final isUrgent = entry.urgency == JobUrgency.urgent;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            offset: const Offset(0, 0),
            blurRadius: 5,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: title + provider left, status + date right
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                        color: textTitle,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      entry.providerName,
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
                  const SizedBox(height: 18),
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
          const SizedBox(height: 16),
          Divider(color: dividerColor, thickness: 1, height: 1),
          const SizedBox(height: 12),
          // Bottom row: rating left, View Details right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star,
                    size: 18,
                    color: Colors.amber.shade700,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    entry.rating.toStringAsFixed(1),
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
