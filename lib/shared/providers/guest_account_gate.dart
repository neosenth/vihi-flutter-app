import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../core/services/guest_funnel_service.dart';
import '../../core/storage/auth_storage.dart';
import 'auth_state_provider.dart';

/// The deferred-login wall. Call this at the boundary where a guest tries to do
/// something that needs an account (the first being **add-to-cart**, gated
/// BEFORE the slot picker so we never expose the availability grid to a guest).
///
/// Returns `true` when the caller may proceed (the user already has an account),
/// and `false` when the wall fired — in which case it has already persisted
/// [resumeRoute] as a single-consume "come back here after login" target and
/// routed to the login entry. Callers MUST stop on `false`.
///
/// Resume is best-effort and self-contained: after the user authenticates and
/// lands on Home, the shell consumes the stored route once (see the shell's
/// pending-resume gate) and navigates back to finish what they started.
Future<bool> requireAccount(
  WidgetRef ref,
  BuildContext context, {
  required String resumeRoute,
}) async {
  final status = ref.read(authStateProvider).asData?.value.status;
  if (status == AuthStatus.authenticated) return true;

  // The deferred-login wall fired — a key funnel stage (intent to transact).
  ref.read(guestFunnelProvider).trackStageOnce(
    GuestFunnelEvents.hitWall,
    properties: {'resume': resumeRoute},
  );

  // Guest (or somehow unauthenticated): stash where to resume, then send them to
  // the login flow. Persist first so a slow navigation can't race the wall.
  // Push (not go) so backing out of the wall returns the guest to exactly where
  // they were browsing; on successful login the authenticated redirect clears
  // the pushed /phone and the pending-resume gate still drives the resume.
  await ref.read(authStorageProvider).setPendingResumeRoute(resumeRoute);
  if (context.mounted) context.push(AppRoutes.phone);
  return false;
}
