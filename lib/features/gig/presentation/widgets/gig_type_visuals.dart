import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../l10n/app_localizations.dart';
import '../../domain/gig_type.dart';

class GigTypeVisualStyle {
  const GigTypeVisualStyle({
    required this.labelKey,
    required this.color,
    required this.icon,
  });

  final String labelKey;
  final Color color;
  final IconData icon;

  String label(AppLocalizations l10n) {
    switch (labelKey) {
      case gigTypeRemoteKey:
        return l10n.remoteLabel;
      case gigTypeHybridKey:
        return l10n.hybrid;
      case gigTypeOnsiteKey:
      default:
        return l10n.onsite;
    }
  }
}

GigTypeVisualStyle? gigTypeVisualStyle(
  gigv1.GigType gigType, {
  bool showFallback = false,
}) {
  switch (gigType) {
    case gigv1.GigType.GIG_TYPE_ONSITE:
      return const GigTypeVisualStyle(
        labelKey: gigTypeOnsiteKey,
        color: Color(0xFF2E7D32),
        icon: Icons.home_repair_service_outlined,
      );
    case gigv1.GigType.GIG_TYPE_REMOTE:
      return const GigTypeVisualStyle(
        labelKey: gigTypeRemoteKey,
        color: Color(0xFF1565C0),
        icon: Icons.language_outlined,
      );
    case gigv1.GigType.GIG_TYPE_HYBRID:
      return const GigTypeVisualStyle(
        labelKey: gigTypeHybridKey,
        color: Color(0xFF7B1FA2),
        icon: Icons.sync_alt_rounded,
      );
    default:
      if (!showFallback) return null;
      return const GigTypeVisualStyle(
        labelKey: gigTypeOnsiteKey,
        color: Color(0xFF2E7D32),
        icon: Icons.home_repair_service_outlined,
      );
  }
}

GigTypeVisualStyle? gigTypeSelectionStyle(
  String? gigTypeKeyValue, {
  bool showFallback = false,
}) {
  return gigTypeVisualStyle(
    gigTypeFromKey(gigTypeKeyValue),
    showFallback: showFallback,
  );
}
