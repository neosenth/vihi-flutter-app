import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

typedef WakeLockPlatformCallback = Future<void> Function();

class AppWakeLockToken {
  AppWakeLockToken._(this._owner, this.reason);

  AppWakeLock? _owner;

  final String reason;

  bool get isReleased => _owner == null;

  Future<void> release() async {
    final owner = _owner;
    if (owner == null) {
      return;
    }
    _owner = null;
    await owner._release(this);
  }

  void _markReleased() {
    _owner = null;
  }
}

class AppWakeLock {
  AppWakeLock({
    WakeLockPlatformCallback? enablePlatformWakeLock,
    WakeLockPlatformCallback? disablePlatformWakeLock,
  }) : _enablePlatformWakeLock = enablePlatformWakeLock ?? WakelockPlus.enable,
       _disablePlatformWakeLock =
           disablePlatformWakeLock ?? WakelockPlus.disable;

  static final AppWakeLock _defaultInstance = AppWakeLock();
  static AppWakeLock? _debugInstance;

  static AppWakeLock get instance => _debugInstance ?? _defaultInstance;

  final WakeLockPlatformCallback _enablePlatformWakeLock;
  final WakeLockPlatformCallback _disablePlatformWakeLock;
  final Set<AppWakeLockToken> _tokens =
      LinkedHashSet<AppWakeLockToken>.identity();

  bool _platformEnabled = false;
  Future<void> _platformOperation = Future<void>.value();

  bool get isHeld => _tokens.isNotEmpty;

  Future<AppWakeLockToken> acquire({String reason = 'app'}) async {
    final token = AppWakeLockToken._(this, reason);
    _tokens.add(token);
    await _syncPlatformWakeLock();
    return token;
  }

  Future<void> _release(AppWakeLockToken token) async {
    _tokens.remove(token);
    await _syncPlatformWakeLock();
  }

  Future<void> _syncPlatformWakeLock() {
    final operation = _platformOperation.catchError((_) {}).then((_) async {
      final shouldEnable = _tokens.isNotEmpty;
      if (_platformEnabled == shouldEnable) {
        return;
      }
      try {
        if (shouldEnable) {
          await _enablePlatformWakeLock();
        } else {
          await _disablePlatformWakeLock();
        }
        _platformEnabled = shouldEnable;
      } catch (_) {}
    });
    _platformOperation = operation;
    return operation;
  }

  @visibleForTesting
  int get debugTokenCount => _tokens.length;

  @visibleForTesting
  bool get debugPlatformEnabled => _platformEnabled;

  @visibleForTesting
  static void debugSetInstance(AppWakeLock? instance) {
    _debugInstance = instance;
  }

  @visibleForTesting
  Future<void> releaseAllForTest() async {
    final tokens = List<AppWakeLockToken>.from(_tokens);
    _tokens.clear();
    for (final token in tokens) {
      token._markReleased();
    }
    await _syncPlatformWakeLock();
  }
}
