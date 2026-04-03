import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../gig/data/repositories/gig_repository.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';

/// Filter for gig history list
enum GigHistoryFilter { all, thisMonth, completed }

/// Gig urgency for status tag
enum GigUrgency { urgent, regular }

class GigHistoryEntry {
  final String id;
  final String title;
  final String providerName;
  final GigUrgency urgency;
  final String date;
  final double rating;

  GigHistoryEntry({
    required this.id,
    required this.title,
    required this.providerName,
    required this.urgency,
    required this.date,
    required this.rating,
  });
}

class GigHistoryScreen extends ConsumerStatefulWidget {
  const GigHistoryScreen({super.key, this.returnTo});

  /// When 'profile', back goes to profile; when 'settings', back goes to settings.
  final String? returnTo;

  @override
  ConsumerState<GigHistoryScreen> createState() => _GigHistoryScreenState();
}

class _GigHistoryScreenState extends ConsumerState<GigHistoryScreen> {
  GigHistoryFilter _selectedFilter = GigHistoryFilter.all;
  List<GigHistoryEntry> _gigs = [];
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

  @override
  void initState() {
    super.initState();
    _loadGigs();
  }

  Future<void> _loadGigs() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final repo = ref.read(gigRepositoryProvider);
    final statusFilter = _selectedFilter == GigHistoryFilter.completed
        ? 'completed'
        : null;
    final result = await repo.listMyPostedGigs(
      statusFilter: statusFilter,
      page: 1,
      pageSize: 50,
    );
    if (!mounted) return;
    if (result.isSuccess && result.data != null) {
      final response = result.data as gigv1.ListMyPostedGigsResponse;
      final all = response.gigs.map(_gigToEntry).toList();
      List<GigHistoryEntry> filtered = all;
      if (_selectedFilter == GigHistoryFilter.thisMonth) {
        final now = DateTime.now();
        final startOfMonth = DateTime(now.year, now.month, 1);
        filtered = all.where((e) {
          final d = _parseDate(e.date);
          return d != null && !d.isBefore(startOfMonth);
        }).toList();
      }
      setState(() {
        _gigs = filtered;
        _loading = false;
        _error = null;
      });
    } else {
      setState(() {
        _gigs = [];
        _loading = false;
        _error = result.error ?? 'Failed to load gigs';
      });
    }
  }

  static GigHistoryEntry _gigToEntry(gigv1.Gig gig) {
    final createdAtSec = gig.createdAt.toInt();
    final date = createdAtSec > 0
        ? DateTime.fromMillisecondsSinceEpoch(createdAtSec * 1000)
        : DateTime.now();
    final dateStr = DateFormat('d MMM yyyy').format(date);
    final urgency = gig.urgency == gigv1.GigUrgency.GIG_URGENCY_URGENT
        ? GigUrgency.urgent
        : GigUrgency.regular;
    final providerName = gig.hiredUserId.isNotEmpty ? 'Hired' : '—';
    return GigHistoryEntry(
      id: gig.id,
      title: gig.title.isNotEmpty ? gig.title : 'Gig',
      providerName: providerName,
      urgency: urgency,
      date: dateStr,
      rating: 0.0,
    );
  }

  static DateTime? _parseDate(String dateStr) {
    try {
      return DateFormat('d MMM yyyy').parse(dateStr);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: Colors.black),
          onPressed: () {
            switch (widget.returnTo) {
              case 'settings':
                context.go(AppRoutes.settings);
                break;
              case 'profile':
                context.go(AppRoutes.profile);
                break;
              default:
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.profile);
                }
            }
          },
        ),
        centerTitle: true,
        title: Text(
          context.l10n.gigHistory,
          style: TextStyle(
            fontSize: 18,
            fontFamily: context.appFontScheme.headingFontFamily,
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
                    label: context.l10n.gigHistoryAll,
                    isSelected: _selectedFilter == GigHistoryFilter.all,
                    onTap: () {
                      setState(() => _selectedFilter = GigHistoryFilter.all);
                      _loadGigs();
                    },
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: context.l10n.gigHistoryThisMonth,
                    isSelected: _selectedFilter == GigHistoryFilter.thisMonth,
                    onTap: () {
                      setState(
                        () => _selectedFilter = GigHistoryFilter.thisMonth,
                      );
                      _loadGigs();
                    },
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: context.l10n.gigHistoryCompleted,
                    isSelected: _selectedFilter == GigHistoryFilter.completed,
                    onTap: () {
                      setState(
                        () => _selectedFilter = GigHistoryFilter.completed,
                      );
                      _loadGigs();
                    },
                    accentColor: _orangeAccent,
                    borderGrey: _borderGrey,
                    textMuted: _textMuted,
                  ),
                ],
              ),
            ),
            // Gig cards list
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
                              style: TextStyle(color: _textBody),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: _loadGigs,
                              child: Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _gigs.isEmpty
                  ? Center(
                      child: Text(
                        context.l10n.gigHistoryEmpty,
                        style: TextStyle(fontSize: 16, color: _textMuted),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.pagePaddingHorizontal,
                        right: AppSpacing.pagePaddingHorizontal,
                        bottom: AppSpacing.xl,
                      ),
                      itemCount: _gigs.length,
                      itemBuilder: (context, index) {
                        final entry = _gigs[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _GigHistoryCard(
                            entry: entry,
                            orangeAccent: _orangeAccent,
                            textTitle: _textTitle,
                            textBody: _textBody,
                            dividerColor: _dividerColor,
                            urgentBg: _urgentBg,
                            regularBg: _regularBg,
                            regularText: _regularText,
                            onViewDetails: () =>
                                context.push(AppRoutes.gigDetailWith(entry.id)),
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
            fontFamily: context.appFontScheme.bodyFontFamily,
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

class _GigHistoryCard extends StatelessWidget {
  final GigHistoryEntry entry;
  final Color orangeAccent;
  final Color textTitle;
  final Color textBody;
  final Color dividerColor;
  final Color urgentBg;
  final Color regularBg;
  final Color regularText;
  final VoidCallback onViewDetails;

  const _GigHistoryCard({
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
    final isUrgent = entry.urgency == GigUrgency.urgent;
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
                        fontFamily: context.appFontScheme.headingFontFamily,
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
                        fontFamily: context.appFontScheme.bodyFontFamily,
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
                        fontFamily: context.appFontScheme.bodyFontFamily,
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
                      fontFamily: context.appFontScheme.bodyFontFamily,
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
                    Iconsax.star_copy,
                    size: 18,
                    color: Colors.amber.shade700,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    entry.rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontFamily: context.appFontScheme.bodyFontFamily,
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
                        fontFamily: context.appFontScheme.bodyFontFamily,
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
