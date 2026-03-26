/// Tracks the currently active playback owner for a shared [VideoPlayerPool].
class VideoPlayerPoolOwnerRegistry {
  String? _activeOwnerId;
  bool _isSuspended = false;
  int _epoch = 0;

  String? get activeOwnerId => _activeOwnerId;
  bool get isSuspended => _isSuspended;
  int get epoch => _epoch;

  bool isActiveOwner(String ownerId) {
    return ownerId.isNotEmpty &&
        _activeOwnerId == ownerId &&
        !_isSuspended;
  }

  bool canMutate(String? ownerId) {
    if (ownerId == null) return true;
    return isActiveOwner(ownerId);
  }

  bool acquire(String ownerId) {
    if (ownerId.isEmpty) return false;
    final changed = _activeOwnerId != ownerId || _isSuspended;
    if (changed) {
      _activeOwnerId = ownerId;
      _isSuspended = false;
      _epoch++;
    }
    return changed;
  }

  bool suspend(String ownerId) {
    if (_activeOwnerId != ownerId || _isSuspended) return false;
    _isSuspended = true;
    _epoch++;
    return true;
  }

  bool release(String ownerId) {
    if (_activeOwnerId != ownerId) return false;
    _activeOwnerId = null;
    _isSuspended = false;
    _epoch++;
    return true;
  }

  void reset() {
    _activeOwnerId = null;
    _isSuspended = false;
    _epoch++;
  }
}

/// Prioritizes warmup after the current slot is ready:
/// next item, previous item, then farther neighbors.
List<int> buildWarmupSlotOrder({
  required int currentSlot,
  required Iterable<int> slots,
}) {
  final ordered = slots.toList(growable: false)
    ..sort((a, b) {
      final priorityA = _warmupSlotPriority(currentSlot, a);
      final priorityB = _warmupSlotPriority(currentSlot, b);
      if (priorityA != priorityB) return priorityA.compareTo(priorityB);
      return a.compareTo(b);
    });
  return ordered;
}

int _warmupSlotPriority(int currentSlot, int slot) {
  final delta = slot - currentSlot;
  if (delta == 1) return 0;
  if (delta == -1) return 1;
  if (delta == 2) return 2;
  if (delta == -2) return 3;
  final distance = delta.abs();
  final isBehind = delta < 0;
  return 100 + (distance * 2) + (isBehind ? 1 : 0);
}
