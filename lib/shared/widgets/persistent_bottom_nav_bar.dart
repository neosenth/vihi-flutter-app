import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../features/create_post/presentation/widgets/create_post_dialog.dart';

class PersistentBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const PersistentBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.black),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomNavItem(
                icon: Icons.home,
                isSelected: currentIndex == 0,
                onTap: () => context.go(AppRoutes.feed),
              ),
              _BottomNavItem(
                icon: Icons.search,
                isSelected: currentIndex == 1,
                onTap: () => context.go(AppRoutes.search),
              ),
              // Center add button
              InkWell(
                onTap: () {
                  debugPrint('Add button tapped');
                  CreatePostDialog.show(context);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 56, // Increased width
                  height: 36, // Increased height
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
              _BottomNavItem(
                icon: Icons.notifications,
                isSelected: currentIndex == 3,
                onTap: () => context.go(AppRoutes.alerts),
              ),
              _BottomNavItem(
                icon: Icons.person_outline,
                isSelected: currentIndex == 4,
                onTap: () => context.go(AppRoutes.profileOwn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Icon(
        icon,
        color: isSelected ? AppColors.primary : Colors.white54,
        size: 28,
      ),
    );
  }
}
