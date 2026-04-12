import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

/// Local presentation-only metadata overrides for edited content while feed
/// projections catch up.
class ContentPresentationOverride {
  const ContentPresentationOverride({
    this.caption,
    this.gigTitle,
    this.estimatedPrice,
    this.currency,
    this.gigType,
    this.locationName,
    this.urgency,
  });

  final String? caption;
  final String? gigTitle;
  final int? estimatedPrice;
  final String? currency;
  final String? gigType;
  final String? locationName;
  final gigv1.GigUrgency? urgency;

  ContentPresentationOverride copyWith({
    String? caption,
    String? gigTitle,
    int? estimatedPrice,
    String? currency,
    String? gigType,
    String? locationName,
    gigv1.GigUrgency? urgency,
  }) {
    return ContentPresentationOverride(
      caption: caption ?? this.caption,
      gigTitle: gigTitle ?? this.gigTitle,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      currency: currency ?? this.currency,
      gigType: gigType ?? this.gigType,
      locationName: locationName ?? this.locationName,
      urgency: urgency ?? this.urgency,
    );
  }

  ContentPresentationOverride merge(ContentPresentationOverride? other) {
    if (other == null) return this;
    return copyWith(
      caption: other.caption,
      gigTitle: other.gigTitle,
      estimatedPrice: other.estimatedPrice,
      currency: other.currency,
      gigType: other.gigType,
      locationName: other.locationName,
      urgency: other.urgency,
    );
  }
}
