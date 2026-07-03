import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../app.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../reviews/presentation/providers/reviews_providers.dart';
import '../../data/repositories/provider_account_repository.dart';
import '../providers/pro_mode_providers.dart';

/// Launches turn-by-turn navigation to a job's address in the maps app.
Future<void> launchJobNavigation(double lat, double lng) async {
  final uri = Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
  );
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Pro Today tab — the working pro's home: availability toggle, today's
/// earnings hero, quick stats, the newest paid booking and the next scheduled
/// job. All server-derived (earnings aggregate + jobs list + rating summary).
class ProTodayScreen extends ConsumerWidget {
  const ProTodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final user = ref.watch(currentUserProfileProvider).asData?.value;
    final profile = user?.isProvider == true ? user!.providerProfile : null;
    final firstName = user == null
        ? ''
        : userFirstNameOrUsername(
            firstName: user.firstName,
            lastName: user.lastName,
            username: user.username,
            userId: user.id,
          );
    final earnings = ref.watch(myEarningsProvider).asData?.value;
    final requests = ref
            .watch(
              myJobsProvider(bookingv1.JobListFilter.JOB_LIST_FILTER_REQUESTS),
            )
            .asData
            ?.value ??
        const <bookingv1.Booking>[];
    final scheduled = ref
            .watch(
              myJobsProvider(
                bookingv1.JobListFilter.JOB_LIST_FILTER_SCHEDULED,
              ),
            )
            .asData
            ?.value ??
        const <bookingv1.Booking>[];
    final rating = user == null
        ? null
        : ref.watch(reviewSummaryProvider(user.id)).asData?.value;

    final now = DateTime.now().millisecondsSinceEpoch;
    final upcoming = scheduled
        .where((b) => b.scheduledStart.toInt() >= now)
        .toList()
      ..sort(
        (a, b) => a.scheduledStart.toInt().compareTo(b.scheduledStart.toInt()),
      );
    final next = upcoming.isEmpty ? null : upcoming.first;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: colors.gold,
          backgroundColor: colors.surface,
          onRefresh: () async {
            ref.invalidate(myEarningsProvider);
            ref.invalidate(myJobsProvider);
            await refreshCurrentUserProfile(ref);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
            children: [
              _Header(
                firstName: firstName,
                avatarUrl: user?.avatarUrl ?? '',
              ),
              const SizedBox(height: 18),
              _AvailabilityCard(accepting: profile?.acceptingBookings ?? true),
              const SizedBox(height: 14),
              _EarningsHero(
                earnings: earnings,
                upcomingCount: upcoming.length,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      icon: Icons.star_rounded,
                      value: (rating != null && rating.totalRatings > 0)
                          ? rating.averageRating.toStringAsFixed(1)
                          : l10n.proTodayRatingNew,
                      label: l10n.proTodayRating,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      icon: Icons.calendar_today_rounded,
                      value: '${earnings?.jobsWeek ?? 0}',
                      label: l10n.proTodayThisWeek,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      icon: Icons.check_circle_rounded,
                      value: '${profile?.completedBookingsCount.toInt() ?? 0}',
                      label: l10n.proTodayCompleted,
                    ),
                  ),
                ],
              ),
              if (requests.isNotEmpty) ...[
                const SizedBox(height: 24),
                _SectionHead(
                  title: l10n.proTodayNewBookings,
                  action: l10n.proTodayPendingCount(requests.length),
                  onAction: () =>
                      ref.read(proShellIndexProvider.notifier).set(1),
                ),
                const SizedBox(height: 10),
                _RequestCard(booking: requests.first),
              ],
              const SizedBox(height: 24),
              _SectionHead(title: l10n.proTodayUpNext),
              const SizedBox(height: 10),
              if (next != null)
                _UpNextCard(booking: next)
              else
                _UpNextEmpty(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.firstName, required this.avatarUrl});

  final String firstName;
  final String avatarUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        VihiProAvatar(name: firstName, imageUrl: avatarUrl, size: 46),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.proTodayWelcomeBack,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                  color: colors.muted,
                ),
              ),
              Text(
                firstName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  height: 1.1,
                  color: colors.text,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => context.push(AppRoutes.notifications),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surface2,
              border: Border.all(color: colors.line, width: 1),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 21,
              color: colors.text,
            ),
          ),
        ),
      ],
    );
  }
}

/// The availability toggle card: a gold switch over accepting_bookings with an
/// optimistic flip (reverted + toasted on failure). Soft pause — pausing keeps
/// the storefront visible but blocks new bookings.
class _AvailabilityCard extends ConsumerStatefulWidget {
  const _AvailabilityCard({required this.accepting});

  final bool accepting;

  @override
  ConsumerState<_AvailabilityCard> createState() => _AvailabilityCardState();
}

class _AvailabilityCardState extends ConsumerState<_AvailabilityCard> {
  bool? _pending; // optimistic value while the RPC is in flight

  Future<void> _toggle(bool value) async {
    setState(() => _pending = value);
    final r =
        await ref.read(providerAccountRepositoryProvider).setAvailability(value);
    if (!mounted) return;
    if (!r.isSuccess) {
      setState(() => _pending = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.proTodayAvailabilityFailed)),
      );
      return;
    }
    await refreshCurrentUserProfile(ref);
    if (mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final on = _pending ?? widget.accepting;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? colors.gold : colors.muted,
              boxShadow: on
                  ? [
                      BoxShadow(
                        color: colors.gold.withValues(alpha: 0.55),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  on ? l10n.proTodayAvailableTitle : l10n.proTodayOfflineTitle,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  on ? l10n.proTodayAvailableSub : l10n.proTodayOfflineSub,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontSize: 12,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: on,
            onChanged: _pending != null ? null : _toggle,
            activeTrackColor: colors.gold,
            activeThumbColor: colors.onGold,
          ),
        ],
      ),
    );
  }
}

class _EarningsHero extends StatelessWidget {
  const _EarningsHero({required this.earnings, required this.upcomingCount});

  final bookingv1.GetMyEarningsResponse? earnings;
  final int upcomingCount;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final stats = <(String, String)>[
      ('${earnings?.jobsToday ?? 0}', l10n.proTodayJobsDone),
      ('$upcomingCount', l10n.proTodayUpcomingLabel),
      (vihiFmtMinor(earnings?.weekMinor.toInt() ?? 0), l10n.proTodayThisWeek),
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.gold, colors.gold.withValues(alpha: 0.62)],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.proTodayEarningsToday,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
              color: colors.onGold.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            vihiFmtMinor(earnings?.todayMinor.toInt() ?? 0),
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 38,
              color: colors.onGold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (value, label) in stats)
                Padding(
                  padding: const EdgeInsets.only(right: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: TextStyle(
                          fontFamily: scheme.headingFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: colors.onGold,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 11,
                          color: colors.onGold.withValues(alpha: 0.75),
                        ),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: colors.gold),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontSize: 11,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              color: colors.text,
            ),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                color: colors.gold,
              ),
            ),
          ),
      ],
    );
  }
}

String _jobWhen(bookingv1.Booking b) => b.scheduledStart.toInt() > 0
    ? DateFormat('EEE d MMM · h:mm a').format(
        DateTime.fromMillisecondsSinceEpoch(b.scheduledStart.toInt()),
      )
    : '—';

String _jobClientName(BuildContext context, bookingv1.Booking b) =>
    b.hasClient() && b.client.displayName.isNotEmpty
        ? b.client.displayName
        : context.l10n.proJobsClientFallback;

/// The newest paid booking, gold-outlined per the design (it needs attention).
class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.booking});

  final bookingv1.Booking booking;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final name = _jobClientName(context, booking);
    return GestureDetector(
      onTap: () => context.push(AppRoutes.jobDetailWith(booking.id)),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: colors.gold, width: 1),
        ),
        child: Column(
          children: [
            Row(
              children: [
                VihiProAvatar(
                  name: name,
                  imageUrl: booking.hasClient() ? booking.client.avatarUrl : '',
                  size: 48,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        booking.serviceTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 12.5,
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  vihiFmtMinor(booking.servicePriceMinor.toInt()),
                  style: TextStyle(
                    fontFamily: scheme.headingFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: colors.text,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 14, color: colors.gold),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _jobWhen(booking),
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12.5,
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UpNextCard extends StatelessWidget {
  const _UpNextCard({required this.booking});

  final bookingv1.Booking booking;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final name = _jobClientName(context, booking);
    final when = _jobWhen(booking);
    final timeChip = when.contains('·') ? when.split('·').last.trim() : when;
    final address = [booking.addressLabel, booking.addressLine]
        .where((s) => s.isNotEmpty)
        .join(' — ');
    final hasGeo = booking.addressLat != 0 || booking.addressLng != 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              VihiProAvatar(
                name: name,
                imageUrl: booking.hasClient() ? booking.client.avatarUrl : '',
                size: 48,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      booking.serviceTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontSize: 12.5,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: colors.goldTint,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: Text(
                  timeChip,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    color: colors.gold,
                  ),
                ),
              ),
            ],
          ),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 13),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 15, color: colors.gold),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12.5,
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: VihiPillButton(
                  label: l10n.proTodayChat,
                  variant: VihiPillButtonVariant.ghost,
                  size: VihiPillButtonSize.sm,
                  full: true,
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: booking.hasClient()
                      ? () =>
                          context.push(AppRoutes.chatWithUser(booking.clientId))
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VihiPillButton(
                  label: l10n.proTodayNavigate,
                  size: VihiPillButtonSize.sm,
                  full: true,
                  icon: Icons.near_me_outlined,
                  onPressed: hasGeo
                      ? () => launchJobNavigation(
                            booking.addressLat,
                            booking.addressLng,
                          )
                      : () =>
                          context.push(AppRoutes.jobDetailWith(booking.id)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UpNextEmpty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.event_available_outlined, size: 22, color: colors.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.proTodayUpNextEmpty,
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontSize: 13,
                height: 1.4,
                color: colors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
