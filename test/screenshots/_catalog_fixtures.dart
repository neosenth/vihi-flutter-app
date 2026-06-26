// Sample catalog data for backend-free screenshot rendering of the Lumé
// browse flow. NOT used by app code — test fixtures only.
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

bookingv1.ServiceCategory _cat(
  String id,
  String slug,
  String name, {
  String parentId = '',
  String icon = '',
  String tagline = '',
  int sort = 0,
}) {
  return bookingv1.ServiceCategory(
    id: id,
    slug: slug,
    name: name,
    parentId: parentId,
    icon: icon,
    tagline: tagline,
    sortOrder: sort,
    bookingStyle: bookingv1.BookingStyle.BOOKING_STYLE_INSTANT_SLOT,
    active: true,
  );
}

final List<bookingv1.ServiceCategory> sampleCategories = [
  _cat('hair', 'hair', 'Hair', icon: 'scissors', tagline: '120+ pros', sort: 1),
  _cat('salon', 'salon', 'Salon', icon: 'sparkle', tagline: 'Waxing · Facials', sort: 2),
  _cat('spa', 'spa', 'Spa', icon: 'droplet', tagline: 'At-home calm', sort: 3),
  _cat('makeup', 'makeup', 'Makeup', icon: 'brush', tagline: 'Bridal · Party', sort: 4),
];

final bookingv1.ListServicesInCategoryResponse sampleHairServices =
    bookingv1.ListServicesInCategoryResponse(
      category: sampleCategories.first,
      subcategories: [
        _cat('hair-cut', 'hair-cut', 'Cut & Style', parentId: 'hair', sort: 1),
        _cat('hair-blowdry', 'hair-blowdry', 'Blow-dry', parentId: 'hair', sort: 2),
        _cat('hair-botox', 'hair-botox', 'Hair Botox', parentId: 'hair', sort: 3),
        _cat('hair-spa', 'hair-spa', 'Hair Spa', parentId: 'hair', sort: 4),
        _cat('hair-colour', 'hair-colour', 'Colour', parentId: 'hair', sort: 5),
        _cat('hair-curls', 'hair-curls', 'Curls & Waves', parentId: 'hair', sort: 6),
      ],
    );

userv1.PublicUser _pro(String id, String first, String last, String headline) {
  return userv1.PublicUser(
    id: id,
    username: id,
    firstName: first,
    lastName: last,
    isProvider: true,
    providerProfile: userv1.ProviderProfile(
      status: userv1.ProviderStatus.PROVIDER_STATUS_LIVE,
      headline: headline,
      bioLong:
          'A decade of at-home salon care. Calm hands, spotless kit, on time always.',
    ),
  );
}

userv1.ServicePackage _pkg(
  String id,
  String providerId,
  String title,
  int rupees,
  int minutes,
  List<String> perks,
) {
  return userv1.ServicePackage(
    id: id,
    providerId: providerId,
    categoryId: 'hair',
    subcategoryId: 'hair-botox',
    title: title,
    priceMinor: Int64(rupees * 100),
    currency: 'INR',
    durationMinutes: minutes,
    perks: perks,
    active: true,
  );
}

bookingv1.ProServiceOffer _offer(
  userv1.PublicUser pro,
  userv1.ServicePackage pkg,
  double dist,
  double rating,
  int reviews,
  int jobs,
) {
  return bookingv1.ProServiceOffer(
    provider: pro,
    package: pkg,
    distanceKm: dist,
    avgRating: rating,
    totalReviews: reviews,
    completedBookings: jobs,
  );
}

final List<bookingv1.ProServiceOffer> sampleOffers = [
  _offer(
    _pro('rina', 'Rina', 'Kapoor', 'Smoothing specialist'),
    _pkg('p-rina', 'rina', 'Hair Botox', 2499, 90, ['Frizz control', 'Up to 6 weeks']),
    1.2,
    4.95,
    320,
    1240,
  ),
  _offer(
    _pro('mina', 'Mina', 'Iyer', 'At-home salon care'),
    _pkg('p-mina', 'mina', 'Hair Botox', 2699, 95, ['Deep repair', 'Mirror shine']),
    3.1,
    4.91,
    410,
    1530,
  ),
  _offer(
    _pro('tina', 'Tina', 'Sharma', 'Bridal & event hair'),
    _pkg('p-tina', 'tina', 'Hair Botox', 2299, 85, ['Soft finish']),
    2.4,
    4.88,
    210,
    870,
  ),
];

final bookingv1.GetProStorefrontResponse sampleStorefront =
    bookingv1.GetProStorefrontResponse(
      provider: sampleOffers.first.provider,
      packages: [
        _pkg('p-rina', 'rina', 'Hair Botox', 2499, 90, ['Frizz control', 'Up to 6 weeks']),
        _pkg('p-rina-2', 'rina', 'Keratin Smoothing', 4499, 120, ['Mirror shine', 'Repair + gloss']),
        _pkg('p-rina-3', 'rina', 'Colour', 1499, 75, ['Ammonia-free']),
      ],
      ratingSummary: bookingv1.UserRatingSummary(
        userId: 'rina',
        avgRating: 4.95,
        totalRatings: 1240,
        totalReviews: 320,
        completedBookings: 1240,
      ),
      recentReviews: [
        bookingv1.Rating(
          score: 5,
          raterRole: 'client',
          reviewText:
              'Showed up early, kit spotless. My botox lasted weeks longer than the salon!',
          rater: userv1.UserSummary(username: 'Sneha R.'),
        ),
        bookingv1.Rating(
          score: 5,
          raterRole: 'client',
          reviewText: 'So gentle and professional. Already booked her again.',
          rater: userv1.UserSummary(username: 'Divya M.'),
        ),
      ],
    );

LinearGradient _g(Color a, Color b) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [a, b],
);

final List<HomeTake> sampleTakes = [
  HomeTake(
    caption: 'Frizz → glass in 90 mins ✨',
    gradient: _g(const Color(0xFF3B2A22), const Color(0xFF8C6A3C)),
    proName: 'Rina Kapoor',
    duration: '0:24',
  ),
  HomeTake(
    caption: 'Soft glam for the sangeet',
    gradient: _g(const Color(0xFF3A1F2A), const Color(0xFF9C5A6C)),
    proName: 'Tina Sharma',
    duration: '0:31',
  ),
  HomeTake(
    caption: 'The 6-step at-home ritual',
    gradient: _g(const Color(0xFF1F2E2A), const Color(0xFF4F7A66)),
    proName: 'Mina Iyer',
    duration: '0:18',
  ),
];

/// Backend-controlled home banners + config (HERO + PROMO) for the home
/// screenshot. Image URLs are empty so the gradient fallback renders offline.
final bookingv1.ListHomeBannersResponse sampleHomeBanners =
    bookingv1.ListHomeBannersResponse(
      banners: [
        bookingv1.HomeBanner(
          id: 'hero',
          placement: 'HERO',
          badge: 'TRENDING ON TAKES',
          title: 'Watch pros at work,\nthen book the look.',
          ctaLabel: 'Explore Takes',
          ctaDeeplink: 'takes',
          sortOrder: 1,
        ),
        bookingv1.HomeBanner(
          id: 'promo',
          placement: 'PROMO',
          badge: 'MONSOON COMBO',
          title: 'Spa + Botox · save 25%',
          subtitle: 'Two services, one visit.',
          priceHint: 'From ₹2,999',
          ctaDeeplink: 'discover',
          sortOrder: 1,
        ),
      ],
      config: bookingv1.HomeConfig(
        searchHints: ['hair botox', 'bridal', 'facial'],
        defaultCity: 'Bengaluru',
      ),
    );
