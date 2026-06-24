/// Local presentation-only metadata overrides for edited content while feed
/// projections catch up.
class ContentPresentationOverride {
  const ContentPresentationOverride({this.caption, this.locationName});

  final String? caption;
  final String? locationName;

  ContentPresentationOverride copyWith({String? caption, String? locationName}) {
    return ContentPresentationOverride(
      caption: caption ?? this.caption,
      locationName: locationName ?? this.locationName,
    );
  }

  ContentPresentationOverride merge(ContentPresentationOverride? other) {
    if (other == null) return this;
    return copyWith(
      caption: other.caption,
      locationName: other.locationName,
    );
  }
}
