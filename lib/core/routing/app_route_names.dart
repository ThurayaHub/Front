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

  static String restaurantDetailsFor(int restaurantId) => Uri(
    path: restaurantDetails,
    queryParameters: {'id': restaurantId.toString()},
  ).toString();
}
