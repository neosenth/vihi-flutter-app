import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/persistent_bottom_nav_bar.dart';

class ProfileScreenViewer extends StatefulWidget {
  const ProfileScreenViewer({super.key});

  @override
  State<ProfileScreenViewer> createState() => _ProfileScreenViewerState();
}

class _ProfileScreenViewerState extends State<ProfileScreenViewer> {
  bool _isFollowing = false;
  int _currentReviewIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top app bar row (back, title, menu)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.of(context).maybePop();
                    },
                  ),
                  Text(
                    'Profile Viewer',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {
                      _showProfileActionsSheet(context);
                    },
                  ),
                ],
              ),
            ),
            // Profile header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: Color(0xFFE0E0E0),
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rahul Singh',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Trusted local electrician, I like fixing problems',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Stats row with vertical dividers (match own profile)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: const [
                        _ProfileStat(
                          value: '24',
                          label: 'Posts',
                        ),
                        _VerticalDividerStat(),
                        _ProfileStat(
                          value: '2.1k',
                          label: 'Followers',
                        ),
                        _VerticalDividerStat(),
                        _ProfileStat(
                          value: '4.5',
                          label: 'Ratings',
                          showStar: true,
                        ),
                        _VerticalDividerStat(),
                        _ProfileStat(
                          value: '20',
                          label: 'Jobs Done',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Follow / Message buttons (match sizing/colors of own profile)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 172,
                        height: 34,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _isFollowing = !_isFollowing;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFE9ECEF),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isFollowing
                                    ? Icons.check
                                    : Icons.person_add_alt_1,
                                size: 18,
                                color: Colors.black,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _isFollowing ? 'Following' : 'Follow',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 172,
                        height: 34,
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFE9ECEF),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.message_outlined,
                                  size: 18, color: Colors.black),
                              SizedBox(width: 6),
                              Text(
                                'Message',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Review cards horizontal list
                  SizedBox(
                    height: 120,
                    child: PageView.builder(
                      controller: PageController(viewportFraction: 0.85),
                      itemCount: _reviews.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentReviewIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final review = _reviews[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _ReviewCard(
                            name: review.name,
                            date: review.date,
                            text: review.text,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Indicator dots between review cards and Videos/Jobs Done section
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _reviews.length,
                (index) => Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _currentReviewIndex
                        ? AppColors.primary
                        : const Color(0xFFE0E0E0),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Tabs and content (Videos / Jobs Done / Saved)
            Expanded(
              child: DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    const TabBar(
                      labelColor: Colors.orange,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.orange,
                      tabs: [
                        Tab(text: 'Videos'),
                        Tab(text: 'Jobs Done'),
                        Tab(text: 'Saved'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _PostsGrid(),
                          Center(
                            child: Text(
                              'Jobs Done',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Center(
                            child: Text(
                              'Saved',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Bottom Navigation Bar
      bottomNavigationBar: const PersistentBottomNavBar(
        currentIndex: 4, // Profile is index 4
      ),
    );
  }

  void _showProfileActionsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (context) {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.3),
                offset: Offset(0, 1),
                blurRadius: 3,
              ),
            ],
            color: Colors.white,
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      color: const Color(0xFF495057),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Report
                  _BottomSheetActionRow(
                    label: 'Report',
                    color: const Color(0xFFDC3545),
                    onTap: () {
                      Navigator.of(context).pop();
                      // TODO: Implement report logic
                    },
                  ),
                  const Divider(
                    color: Color(0xFFE9ECEF),
                    thickness: 1,
                    height: 32,
                  ),
                  // Block
                  _BottomSheetActionRow(
                    label: 'Block',
                    color: const Color(0xFFDC3545),
                    onTap: () {
                      Navigator.of(context).pop();
                      // TODO: Implement block logic
                    },
                  ),
                  const Divider(
                    color: Color(0xFFE9ECEF),
                    thickness: 1,
                    height: 32,
                  ),
                  // Share
                  _BottomSheetActionRow(
                    label: 'Share this profile',
                    color: Colors.black,
                    onTap: () {
                      Navigator.of(context).pop();
                      // TODO: Implement share logic
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BottomSheetActionRow extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BottomSheetActionRow({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Nunito Sans',
            fontSize: 16,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final bool showStar;

  const _ProfileStat({
    required this.value,
    required this.label,
    this.showStar = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            if (showStar) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.star,
                size: 14,
                color: Color(0xFFFFC107),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _VerticalDividerStat extends StatelessWidget {
  const _VerticalDividerStat();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: const Color(0xFFCED4DA),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String name;
  final String date;
  final String text;

  const _ReviewCard({
    required this.name,
    required this.date,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.15),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFE0E0E0),
            child: Icon(
              Icons.person,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Color(0xFF212529),
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.normal,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          date,
                          style: const TextStyle(
                            color: Color(0xFF6C757D),
                            fontFamily: 'Nunito Sans',
                            fontSize: 10,
                            fontWeight: FontWeight.normal,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 17),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        5,
                        (_) => const Icon(
                          Icons.star,
                          size: 16,
                          color: Color(0xFFFFC107),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: const TextStyle(
                    color: Color(0xFF343A40),
                    fontFamily: 'Nunito Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    height: 1.5,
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

class _Review {
  final String name;
  final String date;
  final String text;

  const _Review({
    required this.name,
    required this.date,
    required this.text,
  });
}

const List<_Review> _reviews = [
  _Review(
    name: 'Saksham',
    date: '15 Dec 2025',
    text: 'Arrived on time and fixed the issue quickly. Very professional.',
  ),
  _Review(
    name: 'Ananya',
    date: '02 Jan 2026',
    text: 'Explained everything clearly and made sure everything was safe.',
  ),
  _Review(
    name: 'Mohit',
    date: '20 Jan 2026',
    text: 'Great work, neat and tidy. Highly recommended.',
  ),
];


class _PostPager extends StatelessWidget {
  final int initialIndex;
  final List<String> counts;

  const _PostPager({
    required this.initialIndex,
    required this.counts,
  });

  @override
  Widget build(BuildContext context) {
    final controller = PageController(initialPage: initialIndex);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Posts',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: PageView.builder(
        controller: controller,
        scrollDirection: Axis.vertical,
        itemCount: 9,
        itemBuilder: (context, index) {
          return Center(
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: Colors.grey[800],
                    ),
                    const Center(
                      child: Icon(
                        Icons.play_circle_outline,
                        size: 80,
                        color: Colors.white70,
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              counts[index % counts.length],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PostsGrid extends StatelessWidget {
  final List<String> _dummyCounts = const [
    '1.2K',
    '1.2K',
    '1.2K',
    '1.2K',
    '1.2K',
    '1.2K',
  ];

  const _PostsGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 130 / 201,
      ),
      itemCount: 9,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => _PostPager(
                  initialIndex: index,
                  counts: _dummyCounts,
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: Colors.grey[300],
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.play_circle_fill,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _dummyCounts[index % _dummyCounts.length],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
