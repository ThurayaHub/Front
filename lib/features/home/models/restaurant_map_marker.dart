import 'package:thuraya/features/restaurant_details/models/branch.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';

class RestaurantMapMarker {
  const RestaurantMapMarker({
    this.branch,
    required this.id,
    required this.name,
    this.nameArabic,
    required this.latitude,
    required this.longitude,
    this.placeType = RestaurantMapPlaceType.restaurant,
    this.priceLevelId,
    this.priceLevelName,
    required this.hasThurayaStar,
    this.adminRatingAverage,
    this.adminRatingCount = 0,
    this.thurayaRatingAverage,
    this.thurayaReviewCount = 0,
    this.thurayaCategoryRatings,
    this.userRatingAverage,
    this.reviewCount = 0,
    this.mainPhotoUrl,
    this.primaryCategoryId,
    this.primaryCategoryName,
    this.neighborhoodId,
    this.neighborhoodNameAr,
    this.neighborhoodNameEn,
    this.address = '',
  });

  final BranchLabel? branch;
  final int id;
  int get markerId => branch?.id ?? id;
  final String name;
  final String? nameArabic;
  final double latitude;
  final double longitude;
  final RestaurantMapPlaceType placeType;
  final int? priceLevelId;
  final String? priceLevelName;
  final bool hasThurayaStar;
  final double? adminRatingAverage;
  final int adminRatingCount;
  final double? thurayaRatingAverage;
  final int thurayaReviewCount;
  final ThurayaCategoryRatingsDto? thurayaCategoryRatings;
  final double? userRatingAverage;
  final int reviewCount;
  final String? mainPhotoUrl;
  final int? primaryCategoryId;
  final String? primaryCategoryName;
  final int? neighborhoodId;
  final String? neighborhoodNameAr;
  final String? neighborhoodNameEn;
  final String address;

  factory RestaurantMapMarker.fromJson(Map<String, dynamic> json) {
    return RestaurantMapMarker(
      branch: BranchLabel.fromSummary(json),
      id: _requiredNumber(json, 'id').toInt(),
      name: _requiredString(json, 'name'),
      nameArabic: json['nameArabic'] as String?,
      latitude: _requiredNumber(json, 'latitude').toDouble(),
      longitude: _requiredNumber(json, 'longitude').toDouble(),
      placeType: RestaurantMapPlaceType.fromJson(json['placeType']),
      priceLevelId: (json['priceLevelId'] as num?)?.toInt(),
      priceLevelName: json['priceLevelName'] as String?,
      hasThurayaStar: json['hasThurayaStar'] == true,
      adminRatingAverage: (json['adminRatingAverage'] as num?)?.toDouble(),
      adminRatingCount: (json['adminRatingCount'] as num?)?.toInt() ?? 0,
      thurayaRatingAverage: (json['thurayaRatingAverage'] as num?)?.toDouble(),
      thurayaReviewCount: (json['thurayaReviewCount'] as num?)?.toInt() ?? 0,
      thurayaCategoryRatings: switch (json['thurayaCategoryRatings']) {
        final Map<String, dynamic> ratings =>
          ThurayaCategoryRatingsDto.fromJson(ratings),
        _ => null,
      },
      userRatingAverage: (json['userRatingAverage'] as num?)?.toDouble(),
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      mainPhotoUrl: json['mainPhotoUrl'] as String?,
      primaryCategoryId: (json['primaryCategoryId'] as num?)?.toInt(),
      primaryCategoryName: json['primaryCategoryName'] as String?,
      neighborhoodId: (json['neighborhoodId'] as num?)?.toInt(),
      neighborhoodNameAr: json['neighborhoodNameAr'] as String?,
      neighborhoodNameEn: json['neighborhoodNameEn'] as String?,
      address: json['address'] as String? ?? '',
    );
  }

  String localizedName(String languageCode) {
    final arabic = nameArabic?.trim();
    final title = languageCode == 'ar' && arabic != null && arabic.isNotEmpty
        ? arabic
        : name.trim();
    return branch?.title(title, languageCode) ?? title;
  }

  String localizedNeighborhood(String languageCode) {
    final primary = languageCode == 'ar'
        ? neighborhoodNameAr
        : neighborhoodNameEn;
    final fallback = languageCode == 'ar'
        ? neighborhoodNameEn
        : neighborhoodNameAr;
    final value = primary?.trim();
    final neighborhood = (value != null && value.isNotEmpty)
        ? value
        : fallback?.trim() ?? '';
    return neighborhood.toLowerCase() ==
            branch?.label(languageCode).toLowerCase()
        ? ''
        : neighborhood;
  }

  static num _requiredNumber(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num) {
      return value;
    }
    throw FormatException('Missing or invalid "$key" in map marker.');
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String) {
      return value;
    }
    throw FormatException('Missing or invalid "$key" in map marker.');
  }
}

enum RestaurantMapPlaceType {
  restaurant,
  cafe;

  factory RestaurantMapPlaceType.fromJson(Object? value) {
    return switch (value) {
      String text when text.trim().toLowerCase() == 'cafe' => cafe,
      _ => restaurant,
    };
  }
}
