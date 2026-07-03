import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// The top-level at-home beauty service categories. The [id] is the canonical
/// category slug shared with the backend booking-service taxonomy
/// (service_categories.slug: hair / salon / spa / makeup — see migration
/// 000008_beauty_taxonomy) and the AI classifier — keep in sync. Order matches
/// the seeded sort_order shown on Home.
enum ServiceCategory {
  hair('hair', Iconsax.scissor_copy),
  salon('salon', Iconsax.magic_star_copy),
  spa('spa', Iconsax.health_copy),
  makeup('makeup', Iconsax.brush_2_copy);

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
