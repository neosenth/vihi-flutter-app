import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/global_presence_providers.dart';

class PresenceWatchScope extends ConsumerStatefulWidget {
  const PresenceWatchScope({
    super.key,
    required this.userIds,
    required this.child,
  });

  final Iterable<String> userIds;
  final Widget child;

  @override
  ConsumerState<PresenceWatchScope> createState() => _PresenceWatchScopeState();
}

class _PresenceWatchScopeState extends ConsumerState<PresenceWatchScope> {
  late final String _token = 'presence-watch-${identityHashCode(this)}';
  bool _syncScheduled = false;
  bool _disposed = false;

  Set<String> get _normalizedUserIds => widget.userIds
      .map((userId) => userId.trim())
      .where((userId) => userId.isNotEmpty)
      .toSet();

  void _scheduleRegistrationSync() {
    if (_syncScheduled || _disposed) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted || _disposed) return;
      ref
          .read(presenceWatchRegistryProvider.notifier)
          .register(_token, _normalizedUserIds);
    });
  }

  @override
  void initState() {
    super.initState();
    _scheduleRegistrationSync();
  }

  @override
  void didUpdateWidget(covariant PresenceWatchScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleRegistrationSync();
  }

  @override
  void dispose() {
    _disposed = true;
    final notifier = ref.read(presenceWatchRegistryProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifier.unregister(_token);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
