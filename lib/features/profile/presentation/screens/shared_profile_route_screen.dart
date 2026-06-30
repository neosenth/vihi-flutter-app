import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../data/repositories/profile_repository.dart';
import 'profile_screen.dart';

class SharedProfileRouteScreen extends ConsumerStatefulWidget {
  const SharedProfileRouteScreen({super.key, required this.username});

  final String username;

  @override
  ConsumerState<SharedProfileRouteScreen> createState() =>
      _SharedProfileRouteScreenState();
}

class _SharedProfileRouteScreenState
    extends ConsumerState<SharedProfileRouteScreen> {
  late final Future<String?> _userIdFuture = _resolveUserId();

  Future<String?> _resolveUserId() async {
    final username = widget.username.trim();
    if (username.isEmpty) {
      return null;
    }
    final result = await ref
        .read(profileRepositoryProvider)
        .getUserByUsername(username);
    if (!result.isSuccess || result.data == null) {
      return null;
    }
    final userId = result.data!.user.id.trim();
    if (userId.isEmpty) {
      return null;
    }
    return userId;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _userIdFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: context.colors.bg,
            body: SafeArea(
              child: Column(
                children: [
                  const VihiSkeletonProfileHeader(),
                  Divider(height: 1, color: context.colors.line),
                  const Expanded(child: VihiSkeletonVideoGrid(itemCount: 9)),
                ],
              ),
            ),
          );
        }
        final userId = snapshot.data?.trim() ?? '';
        if (userId.isEmpty) {
          return Scaffold(
            backgroundColor: context.colors.bg,
            body: Center(
              child: Text(
                context.l10n.profileNotFound,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }
        return ProfileScreen(userId: userId);
      },
    );
  }
}
