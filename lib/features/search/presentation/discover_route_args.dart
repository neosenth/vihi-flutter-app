import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

import '../domain/entities/discover_home_data.dart';

class DiscoverSearchOverlayArgs {
  const DiscoverSearchOverlayArgs({
    this.initialQuery = '',
    this.initialTab = DiscoverTab.videos,
    this.submitOnOpen = false,
  });

  final String initialQuery;
  final DiscoverTab initialTab;
  final bool submitOnOpen;
}

class DiscoverSectionRouteArgs {
  const DiscoverSectionRouteArgs({
    required this.sectionType,
    required this.title,
  });

  final feedv1.DiscoverSectionType sectionType;
  final String title;
}
