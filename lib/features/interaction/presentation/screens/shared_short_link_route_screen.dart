import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../data/repositories/share_link_repository.dart';

class SharedShortLinkRouteScreen extends ConsumerStatefulWidget {
  const SharedShortLinkRouteScreen({super.key, required this.shortCode});

  final String shortCode;

  @override
  ConsumerState<SharedShortLinkRouteScreen> createState() =>
      _SharedShortLinkRouteScreenState();
}

class _SharedShortLinkRouteScreenState
    extends ConsumerState<SharedShortLinkRouteScreen> {
  late final Future<ResolveShortLinkResult?> _resolveFuture = _resolve();
  bool _didNavigate = false;

  Future<ResolveShortLinkResult?> _resolve() {
    return ref
        .read(shareLinkRepositoryProvider)
        .resolveShortLink(widget.shortCode);
  }

  void _navigateToResolvedPath(String appPath) {
    if (_didNavigate || appPath.trim().isEmpty || !mounted) {
      return;
    }
    _didNavigate = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.go(appPath);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ResolveShortLinkResult?>(
      future: _resolveFuture,
      builder: (context, snapshot) {
        final resolved = snapshot.data;
        if (resolved != null) {
          _navigateToResolvedPath(resolved.appPath);
        }

        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: context.colors.bg,
            body: const VihiSkeletonDetailPage(),
          );
        }

        if (resolved == null) {
          return Scaffold(
            backgroundColor: context.colors.bg,
            body: Center(
              child: Text(
                context.l10n.linkNotFound,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: context.colors.bg,
          body: const VihiSkeletonDetailPage(),
        );
      },
    );
  }
}
