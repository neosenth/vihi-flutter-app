import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// The launch service categories for the celebrations marketplace. The [id] is
/// the canonical category id shared with the backend (service category, AI
/// classifier CANONICAL_CATEGORIES) — keep in sync with vihi-ai-service.
enum ServiceCategory {
  makeup('makeup', Iconsax.brush_2_copy),
  decor('decor', Iconsax.lamp_charge_copy);

  const ServiceCategory(this.id, this.icon);

  final String id;
  final IconData icon;

  static ServiceCategory? fromId(String id) {
    for (final c in ServiceCategory.values) {
      if (c.id == id) return c;
    }
    return null;
  }
}
