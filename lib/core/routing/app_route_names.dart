import 'package:thuraya/features/home/services/current_location_service.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';

/// The origin is available only in memory and is never encoded in a URL.
class RestaurantTarget {
  const RestaurantTarget(
    this.restaurantId,
    this.branchId, {
    this.origin,
    this.details,
  });
  final int restaurantId;
  final int branchId;
  final CurrentCoordinates? origin;
  final RestaurantDetailsDto? details;
}

abstract final class AppRouteNames {
  static const String home = '/';
  static const String login = '/login';
  static const String account = '/account';
  static const String profileDetails = '/account/details';
  static const String profileFavorites = '/account/favorites';
  static const String profileReviews = '/account/reviews';
  static const String privacyPolicy = '/privacy-policy';
  static const String termsAndConditions = '/terms-and-conditions';
  static const String trending = '/trending';
  static const String restaurantDetails = '/restaurant-details';
  static const String restaurantReviews = '/restaurant-reviews';
  static const String wheel = '/wheel';
  static const String chooseRestaurant = '/choose-restaurant';

  static String restaurantDetailsFor(int restaurantId, {int? branchId}) => Uri(
    path: restaurantDetails,
    queryParameters: {
      'id': restaurantId.toString(),
      if (branchId != null) 'branchId': branchId.toString(),
    },
  ).toString();
}
