enum PostLocationSource { lastKnown, currentFix, manualPick, existingVideo }

enum PostLocationQuality { preferred, goodEnough, broad, stale, unknown }

class PostLocation {
  final String placeName;
  final double latitude;
  final double longitude;
  final String? placeId;
  final String? fullAddress;
  final String? localityLabel;
  final double? accuracyMeters;
  final DateTime? capturedAt;
  final PostLocationSource source;
  final PostLocationQuality quality;

  const PostLocation({
    required this.placeName,
    required this.latitude,
    required this.longitude,
    this.placeId,
    this.fullAddress,
    this.localityLabel,
    this.accuracyMeters,
    this.capturedAt,
    this.source = PostLocationSource.currentFix,
    this.quality = PostLocationQuality.unknown,
  });

  bool get isPreferred => quality == PostLocationQuality.preferred;

  bool get isGoodEnough =>
      quality == PostLocationQuality.preferred ||
      quality == PostLocationQuality.goodEnough;

  bool get requiresConfirmation =>
      quality == PostLocationQuality.broad ||
      quality == PostLocationQuality.stale;

  String get displayLabel {
    final locality = localityLabel?.trim() ?? '';
    if (locality.isNotEmpty) return locality;
    final full = fullAddress?.trim() ?? '';
    if (full.isNotEmpty) return full;
    return placeName.trim();
  }

  PostLocation copyWith({
    String? placeName,
    double? latitude,
    double? longitude,
    String? placeId,
    String? fullAddress,
    String? localityLabel,
    double? accuracyMeters,
    DateTime? capturedAt,
    PostLocationSource? source,
    PostLocationQuality? quality,
  }) {
    return PostLocation(
      placeName: placeName ?? this.placeName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      placeId: placeId ?? this.placeId,
      fullAddress: fullAddress ?? this.fullAddress,
      localityLabel: localityLabel ?? this.localityLabel,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      capturedAt: capturedAt ?? this.capturedAt,
      source: source ?? this.source,
      quality: quality ?? this.quality,
    );
  }
}
