import 'dart:async';

import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vihi_api/interaction/v1/interaction.connect.client.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

import '../network/api_client.dart';
import '../storage/auth_storage.dart';

/// Canonical guest-funnel stage names. Stages are emitted at most once per app
/// session via [GuestFunnelService.trackStageOnce]; the admin console aggregates
/// them into the browse → signup funnel.
class GuestFunnelEvents {
  static const enter = 'guest_enter';
  static const viewCatalog = 'guest_view_catalog';
  static const viewTake = 'guest_view_take';
  static const hitWall = 'guest_hit_wall';
  static const signup = 'guest_signup';
}

/// Fire-and-forget guest-funnel telemetry. Sends anonymous, device-keyed funnel
/// events to interaction-service (public `TrackFunnelEvent`) and, at signup,
/// stitches the device to the new account (authed `LinkGuestDevice`).
///
/// Three guarantees keep this safe to call from anywhere in the UI:
///  - it NEVER throws (analytics must not break a user flow);
///  - it NEVER blocks (callers use the sync [trackStageOnce]/[track] which spawn
///    a detached future);
///  - it respects a collection gate (off in debug, mirroring [TelemetryService]).
class GuestFunnelService {
  GuestFunnelService(this._ref);

  final Ref _ref;
  static const _uuid = Uuid();

  String? _deviceId;
  String? _sessionId;
  final Set<String> _emittedStages = <String>{};

  // Collection gate. Debug builds don't emit (matches the Firebase telemetry
  // gate). A first-party install-id funnel needs no iOS ATT prompt — ATT is only
  // for cross-app IDFA tracking, which this does not do.
  bool get _enabled => !kDebugMode;

  /// Emit a funnel stage at most once per app session (idempotent per name).
  void trackStageOnce(String eventName, {Map<String, String>? properties}) {
    if (!_enabled || !_emittedStages.add(eventName)) return;
    unawaited(_send(eventName, properties));
  }

  /// Emit a funnel event unconditionally (use for non-stage signals).
  void track(String eventName, {Map<String, String>? properties}) {
    if (!_enabled) return;
    unawaited(_send(eventName, properties));
  }

  /// Stitch the (now authenticated) caller to their guest device at signup, then
  /// emit the terminal conversion stage. Awaitable so callers can sequence it
  /// after the auth token is in place, but it still never throws.
  Future<void> trackConversion() async {
    if (!_enabled) return;
    try {
      final deviceId = await _ensureDeviceId();
      final transport = _ref.read(transportProvider);
      await InteractionServiceClient(transport)
          .linkGuestDevice(iv1.LinkGuestDeviceRequest(deviceId: deviceId));
    } catch (_) {
      // Best-effort: a missed stitch only undercounts conversions.
    }
    trackStageOnce(GuestFunnelEvents.signup);
  }

  Future<void> _send(String eventName, Map<String, String>? properties) async {
    try {
      final deviceId = await _ensureDeviceId();
      final transport = _ref.read(transportProvider);
      await InteractionServiceClient(transport).trackFunnelEvent(
        iv1.TrackFunnelEventRequest(
          deviceId: deviceId,
          eventName: eventName,
          sessionId: _ensureSessionId(),
          properties: properties ?? const <String, String>{},
          occurredAt:
              fixnum.Int64(DateTime.now().millisecondsSinceEpoch),
        ),
      );
    } catch (_) {
      // Swallow — telemetry must never surface as a user-facing failure.
    }
  }

  /// Install device id, get-or-created. It is otherwise only minted on auth
  /// paths, so a pure guest may have none yet — ensure it here.
  Future<String> _ensureDeviceId() async {
    final cached = _deviceId;
    if (cached != null && cached.isNotEmpty) return cached;

    final storage = _ref.read(authStorageProvider);
    var id = await storage.getInstallDeviceId();
    if (id == null || id.isEmpty) {
      id = _uuid.v4();
      await storage.setInstallDeviceId(id);
    }
    _deviceId = id;
    return id;
  }

  String _ensureSessionId() => _sessionId ??= _uuid.v4();
}

final guestFunnelProvider = Provider<GuestFunnelService>(
  (ref) => GuestFunnelService(ref),
);
