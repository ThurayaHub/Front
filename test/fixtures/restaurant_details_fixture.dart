final Map<String, dynamic> successfulRestaurantDetailsResult = {
  'success': true,
  'message': 'Restaurant details retrieved successfully.',
  'data': restaurantDetailsData,
  'errors': <String>[],
  'statusCode': 200,
};

final Map<String, dynamic> restaurantDetailsData = {
  'id': 42,
  'name': 'Riyadh Table',
  'nameArabic': 'مائدة الرياض',
  'description': 'A modern Saudi restaurant.',
  'descriptionArabic': 'مطعم سعودي عصري.',
  'address': 'Riyadh',
  'latitude': 24.7136,
  'longitude': 46.6753,
  'googleMapsUrl': 'https://www.google.com/maps/search/?api=1&query=24,46',
  'priceLevelId': 3,
  'priceLevelName': r'$$$',
  'statusId': 1,
  'statusName': 'Published',
  'neighborhoodId': 5,
  'neighborhoodNameAr': 'العليا',
  'neighborhoodNameEn': 'Al Olaya',
  'trendRank': 2,
  'hasThurayaStar': true,
  'categories': [
    {'id': 9, 'name': 'Saudi'},
  ],
  'photos': [
    {
      'id': 11,
      'url': 'https://example.com/photo.jpg',
      'caption': 'Dining room',
      'displayOrder': 1,
      'isCoverPhoto': true,
    },
  ],
  'badges': [
    {
      'id': 3,
      'name': 'Thuraya Star',
      'description': 'Excellent',
      'type': 'Award',
      'reason': 'Quality',
    },
  ],
  'reviewSummary': {
    'userRatingAverage': 4.5,
    'reviewCount': 8,
    'adminRatingAverage': 4.7,
    'adminRatingCount': 2,
  },
  'adminRatings': [
    {
      'id': 81,
      'stars': 5.0,
      'comment': 'Excellent service and carefully prepared dishes.',
      'createdAtUtc': '2026-08-01T12:00:00Z',
      'updatedAtUtc': '2026-08-02T12:00:00Z',
    },
    {
      'id': 80,
      'stars': 4.4,
      'comment': null,
      'createdAtUtc': '2026-07-20T12:00:00Z',
      'updatedAtUtc': null,
    },
  ],
  'thurayaReviewSummary': {
    'averageRating': 9.5,
    'totalReviews': 1,
    'latestReview': thurayaReviewData,
    'history': [thurayaReviewData],
  },
  'isFavorite': null,
};

/// Averages 3.8, unlike every older score in [restaurantDetailsData].
const Map<String, dynamic> categoryRatingsData = {
  'taste': 4.2,
  'foodQualityForPrice': 3,
  'atmosphere': 4,
  'service': 4,
};

final Map<String, dynamic> thurayaReviewData = {
  'id': 71,
  'rating': 9.5,
  'comment': 'Excellent.',
  'createdAtUtc': '2026-08-01T12:00:00Z',
  'updatedAtUtc': null,
  'createdByAdminUserId': 4,
  'hasThurayaStar': null,
};
