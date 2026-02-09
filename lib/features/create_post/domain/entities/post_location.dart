class PostLocation {
  final String placeName;
  final double latitude;
  final double longitude;
  final String? placeId;

  const PostLocation({
    required this.placeName,
    required this.latitude,
    required this.longitude,
    this.placeId,
  });
}

