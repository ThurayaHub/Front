class RestaurantDetailsDto {
  const RestaurantDetailsDto({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.description,
    required this.descriptionArabic,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.googleMapsUrl,
    required this.priceLevelId,
    required this.priceLevelName,
    required this.statusId,
    required this.statusName,
    required this.neighborhoodId,
    required this.neighborhoodNameAr,
    required this.neighborhoodNameEn,
    required this.trendRank,
    required this.hasThurayaStar,
    required this.categories,
    required this.photos,
    required this.badges,
    required this.reviewSummary,
    required this.adminRatings,
    required this.thurayaReviewSummary,
    required this.isFavorite,
    this.content,
    this.communityPhotos = const [],
  });

  final int id;
  final String name;
  final String? nameArabic;
  final String? description;
  final String? descriptionArabic;
  final String address;
  final double latitude;
  final double longitude;
  final String googleMapsUrl;
  final int priceLevelId;
  final String? priceLevelName;
  final int statusId;
  final String? statusName;
  final int? neighborhoodId;
  final String? neighborhoodNameAr;
  final String? neighborhoodNameEn;
  final int? trendRank;
  final bool hasThurayaStar;
  final List<RestaurantCategoryDto> categories;
  final List<RestaurantPhotoDto> photos;
  final List<RestaurantBadgeDto> badges;
  final RestaurantReviewSummaryDto reviewSummary;
  final List<AdminRestaurantRatingDto> adminRatings;
  final ThurayaReviewSummaryDto thurayaReviewSummary;
  final bool? isFavorite;
  final RestaurantEditorialDto? content;
  final List<RestaurantMediaDto> communityPhotos;

  factory RestaurantDetailsDto.fromJson(Map<String, dynamic> json) {
    return RestaurantDetailsDto(
      id: _requiredNumber(json, 'id').toInt(),
      name: _requiredString(json, 'name'),
      nameArabic: json['nameArabic'] as String?,
      description: json['description'] as String?,
      descriptionArabic: json['descriptionArabic'] as String?,
      address: _requiredString(json, 'address'),
      latitude: _requiredNumber(json, 'latitude').toDouble(),
      longitude: _requiredNumber(json, 'longitude').toDouble(),
      googleMapsUrl: _requiredString(json, 'googleMapsUrl'),
      priceLevelId: _requiredNumber(json, 'priceLevelId').toInt(),
      priceLevelName: json['priceLevelName'] as String?,
      statusId: _requiredNumber(json, 'statusId').toInt(),
      statusName: json['statusName'] as String?,
      neighborhoodId: (json['neighborhoodId'] as num?)?.toInt(),
      neighborhoodNameAr: json['neighborhoodNameAr'] as String?,
      neighborhoodNameEn: json['neighborhoodNameEn'] as String?,
      trendRank: (json['trendRank'] as num?)?.toInt(),
      hasThurayaStar: json['hasThurayaStar'] == true,
      categories: _mapList(json['categories'], RestaurantCategoryDto.fromJson),
      photos: _mapList(json['photos'], RestaurantPhotoDto.fromJson),
      badges: _mapList(json['badges'], RestaurantBadgeDto.fromJson),
      reviewSummary: RestaurantReviewSummaryDto.fromJson(
        _requiredMap(json, 'reviewSummary'),
      ),
      adminRatings: json['adminRatings'] is List
          ? _mapList(json['adminRatings'], AdminRestaurantRatingDto.fromJson)
          : const [],
      thurayaReviewSummary: ThurayaReviewSummaryDto.fromJson(
        _requiredMap(json, 'thurayaReviewSummary'),
      ),
      isFavorite: json['isFavorite'] as bool?,
      content: json['editorial'] is Map
          ? RestaurantEditorialDto.fromJson(_requiredMap(json, 'editorial'))
          : null,
      communityPhotos: RestaurantMediaDto.listFromJson(json['communityPhotos']),
    );
  }

  String localizedName(String languageCode) {
    return languageCode == 'ar' ? _valueOrFallback(nameArabic, name) : name;
  }

  String localizedDescription(String languageCode) {
    return languageCode == 'ar'
        ? _valueOrFallback(descriptionArabic, description ?? '')
        : (description ?? '');
  }

  String localizedNeighborhood(String languageCode) {
    if (languageCode == 'ar') {
      return _valueOrFallback(neighborhoodNameAr, neighborhoodNameEn ?? '');
    }
    return _valueOrFallback(neighborhoodNameEn, neighborhoodNameAr ?? '');
  }

  static String _valueOrFallback(String? value, String fallback) {
    final trimmedValue = value?.trim();
    return trimmedValue == null || trimmedValue.isEmpty
        ? fallback
        : trimmedValue;
  }
}

class AdminRestaurantRatingDto {
  const AdminRestaurantRatingDto({
    required this.id,
    required this.stars,
    required this.comment,
    required this.createdAtUtc,
    required this.updatedAtUtc,
  });

  final int id;
  final double stars;
  final String? comment;
  final DateTime createdAtUtc;
  final DateTime? updatedAtUtc;

  DateTime get effectiveDate => updatedAtUtc ?? createdAtUtc;

  factory AdminRestaurantRatingDto.fromJson(Map<String, dynamic> json) {
    return AdminRestaurantRatingDto(
      id: _requiredNumber(json, 'id').toInt(),
      stars: _requiredNumber(json, 'stars').toDouble(),
      comment: json['comment'] as String?,
      createdAtUtc: DateTime.parse(_requiredString(json, 'createdAtUtc')),
      updatedAtUtc: json['updatedAtUtc'] is String
          ? DateTime.parse(json['updatedAtUtc'] as String)
          : null,
    );
  }
}

class RestaurantFavoriteDto {
  const RestaurantFavoriteDto({
    required this.restaurantId,
    required this.userId,
    required this.isFavorite,
  });

  final int restaurantId;
  final int userId;
  final bool isFavorite;

  factory RestaurantFavoriteDto.fromJson(Map<String, dynamic> json) {
    return RestaurantFavoriteDto(
      restaurantId: _requiredNumber(json, 'restaurantId').toInt(),
      userId: _requiredNumber(json, 'userId').toInt(),
      isFavorite: _requiredBool(json, 'isFavorite'),
    );
  }
}

class RestaurantCategoryDto {
  const RestaurantCategoryDto({required this.id, required this.name});

  final int id;
  final String name;

  factory RestaurantCategoryDto.fromJson(Map<String, dynamic> json) {
    return RestaurantCategoryDto(
      id: _requiredNumber(json, 'id').toInt(),
      name: _requiredString(json, 'name'),
    );
  }
}

class RestaurantPhotoDto {
  const RestaurantPhotoDto({
    required this.id,
    required this.url,
    required this.caption,
    required this.displayOrder,
    required this.isCoverPhoto,
    this.source,
  });

  final int id;
  final String url;
  final String? caption;
  final int displayOrder;
  final bool isCoverPhoto;
  final String? source;

  factory RestaurantPhotoDto.fromJson(Map<String, dynamic> json) {
    return RestaurantPhotoDto(
      id: _requiredNumber(json, 'id').toInt(),
      url: _requiredString(json, 'url'),
      caption: json['caption'] as String?,
      displayOrder: _requiredNumber(json, 'displayOrder').toInt(),
      isCoverPhoto: json['isCoverPhoto'] == true,
      source: json['source'] as String?,
    );
  }
}

class RestaurantMediaDto {
  const RestaurantMediaDto({required this.url, this.caption, this.source});

  final String url;
  final String? caption;
  final String? source;

  bool get isOfficial => source == 'thuraya';

  factory RestaurantMediaDto.fromJson(Map<String, dynamic> json) =>
      RestaurantMediaDto(
        url: _requiredString(json, 'url'),
        caption: json['caption'] as String?,
        source: json['source'] as String?,
      );

  static List<RestaurantMediaDto> listFromJson(Object? value) =>
      value == null ? const [] : _mapList(value, RestaurantMediaDto.fromJson);
}

class RestaurantEditorialDto {
  const RestaurantEditorialDto({
    this.overview,
    this.overviewArabic,
    this.ratings,
    this.dishes = const [],
    this.menuUrl,
    this.menuPhotos = const [],
  });

  final String? overview;
  final String? overviewArabic;
  final ThurayaCategoryRatingsDto? ratings;
  final List<RestaurantDishDto> dishes;
  final String? menuUrl;
  final List<RestaurantMediaDto> menuPhotos;

  factory RestaurantEditorialDto.fromJson(Map<String, dynamic> json) =>
      RestaurantEditorialDto(
        overview: json['overview'] as String?,
        overviewArabic: json['overviewArabic'] as String?,
        ratings: json['ratings'] is Map
            ? ThurayaCategoryRatingsDto.fromJson(_requiredMap(json, 'ratings'))
            : null,
        dishes: json['dishes'] == null
            ? const []
            : _mapList(json['dishes'], RestaurantDishDto.fromJson),
        menuUrl: json['menuUrl'] as String?,
        menuPhotos: RestaurantMediaDto.listFromJson(json['menuPhotos']),
      );
}

class ThurayaCategoryRatingsDto {
  const ThurayaCategoryRatingsDto({
    required this.taste,
    required this.foodQualityForPrice,
    required this.atmosphere,
    required this.service,
  });

  final double taste;
  final double foodQualityForPrice;
  final double atmosphere;
  final double service;

  /// The overall Thuraya rating out of five. Every category counts equally.
  double get average =>
      (taste + foodQualityForPrice + atmosphere + service) / 4;

  factory ThurayaCategoryRatingsDto.fromJson(Map<String, dynamic> json) =>
      ThurayaCategoryRatingsDto(
        taste: _requiredNumber(json, 'taste').toDouble(),
        foodQualityForPrice: _requiredNumber(
          json,
          'foodQualityForPrice',
        ).toDouble(),
        atmosphere: _requiredNumber(json, 'atmosphere').toDouble(),
        service: _requiredNumber(json, 'service').toDouble(),
      );
}

class RestaurantDishDto {
  const RestaurantDishDto({
    required this.name,
    this.nameArabic,
    this.comment,
    this.commentArabic,
    this.photos = const [],
  });

  final String name;
  final String? nameArabic;
  final String? comment;
  final String? commentArabic;
  final List<RestaurantMediaDto> photos;

  factory RestaurantDishDto.fromJson(Map<String, dynamic> json) =>
      RestaurantDishDto(
        name: _requiredString(json, 'name'),
        nameArabic: json['nameArabic'] as String?,
        comment: json['comment'] as String?,
        commentArabic: json['commentArabic'] as String?,
        photos: RestaurantMediaDto.listFromJson(json['photos']),
      );
}

class RestaurantBadgeDto {
  const RestaurantBadgeDto({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.reason,
  });

  final int id;
  final String name;
  final String? description;
  final String? type;
  final String? reason;

  factory RestaurantBadgeDto.fromJson(Map<String, dynamic> json) {
    return RestaurantBadgeDto(
      id: _requiredNumber(json, 'id').toInt(),
      name: _requiredString(json, 'name'),
      description: json['description'] as String?,
      type: json['type'] as String?,
      reason: json['reason'] as String?,
    );
  }
}

class RestaurantReviewSummaryDto {
  const RestaurantReviewSummaryDto({
    required this.userRatingAverage,
    required this.reviewCount,
    required this.adminRatingAverage,
    required this.adminRatingCount,
  });

  final double? userRatingAverage;
  final int reviewCount;
  final double? adminRatingAverage;
  final int adminRatingCount;

  factory RestaurantReviewSummaryDto.fromJson(Map<String, dynamic> json) {
    return RestaurantReviewSummaryDto(
      userRatingAverage: (json['userRatingAverage'] as num?)?.toDouble(),
      reviewCount: _requiredNumber(json, 'reviewCount').toInt(),
      adminRatingAverage: (json['adminRatingAverage'] as num?)?.toDouble(),
      adminRatingCount: _requiredNumber(json, 'adminRatingCount').toInt(),
    );
  }
}

class ThurayaReviewSummaryDto {
  const ThurayaReviewSummaryDto({
    required this.averageRating,
    required this.totalReviews,
    required this.latestReview,
    required this.history,
  });

  final double? averageRating;
  final int totalReviews;
  final ThurayaReviewDto? latestReview;
  final List<ThurayaReviewDto> history;

  factory ThurayaReviewSummaryDto.fromJson(Map<String, dynamic> json) {
    final latestReview = json['latestReview'];
    return ThurayaReviewSummaryDto(
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      totalReviews: _requiredNumber(json, 'totalReviews').toInt(),
      latestReview: latestReview is Map
          ? ThurayaReviewDto.fromJson(Map<String, dynamic>.from(latestReview))
          : null,
      history: _mapList(json['history'], ThurayaReviewDto.fromJson),
    );
  }
}

class ThurayaReviewDto {
  const ThurayaReviewDto({
    required this.id,
    required this.rating,
    required this.comment,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.createdByAdminUserId,
    required this.hasThurayaStar,
  });

  final int id;
  final double rating;
  final String comment;
  final DateTime createdAtUtc;
  final DateTime? updatedAtUtc;
  final int? createdByAdminUserId;
  final bool? hasThurayaStar;

  factory ThurayaReviewDto.fromJson(Map<String, dynamic> json) {
    return ThurayaReviewDto(
      id: _requiredNumber(json, 'id').toInt(),
      rating: _requiredNumber(json, 'rating').toDouble(),
      comment: _requiredString(json, 'comment'),
      createdAtUtc: DateTime.parse(_requiredString(json, 'createdAtUtc')),
      updatedAtUtc: json['updatedAtUtc'] is String
          ? DateTime.parse(json['updatedAtUtc'] as String)
          : null,
      createdByAdminUserId: (json['createdByAdminUserId'] as num?)?.toInt(),
      hasThurayaStar: json['hasThurayaStar'] as bool?,
    );
  }
}

num _requiredNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) {
    return value;
  }
  throw FormatException('Missing or invalid "$key" in restaurant details.');
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    return value;
  }
  throw FormatException('Missing or invalid "$key" in restaurant details.');
}

bool _requiredBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) {
    return value;
  }
  throw FormatException('Missing or invalid "$key" in restaurant details.');
}

Map<String, dynamic> _requiredMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  throw FormatException('Missing or invalid "$key" in restaurant details.');
}

List<T> _mapList<T>(Object? value, T Function(Map<String, dynamic>) fromJson) {
  if (value is! List) {
    throw const FormatException('Invalid list in restaurant details.');
  }
  return value
      .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
      .toList(growable: false);
}
