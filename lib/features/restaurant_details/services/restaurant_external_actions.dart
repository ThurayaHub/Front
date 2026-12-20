import 'dart:ui';

import 'package:share_plus/share_plus.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:url_launcher/url_launcher.dart';

class RestaurantExternalActions {
  const RestaurantExternalActions();

  static Uri? safeWebUri(String? value) {
    final text = value?.trim();
    if (text == null ||
        text.contains(r'\') ||
        text.codeUnits.any((unit) => unit < 32 || unit == 127)) {
      return null;
    }
    final uri = Uri.tryParse(text);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  Future<bool> openMenu(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  Future<bool> openDirections(RestaurantDetailsDto restaurant) => launchUrl(
    directionsUri(
      mapsUrl: restaurant.googleMapsUrl,
      latitude: restaurant.latitude,
      longitude: restaurant.longitude,
    )!,
    mode: LaunchMode.externalApplication,
  );

  static Uri? directionsUri({
    required String mapsUrl,
    required double latitude,
    required double longitude,
    bool requireUsableLocation = false,
  }) {
    final backendUrl = Uri.tryParse(mapsUrl.trim());
    if (backendUrl != null &&
        (requireUsableLocation
            ? (backendUrl.scheme == 'http' || backendUrl.scheme == 'https') &&
                  backendUrl.host.isNotEmpty
            : backendUrl.hasScheme)) {
      return backendUrl;
    }
    if (requireUsableLocation &&
        (!latitude.isFinite ||
            !longitude.isFinite ||
            latitude.abs() > 90 ||
            longitude.abs() > 180 ||
            (latitude == 0 && longitude == 0))) {
      return null;
    }
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$latitude,$longitude',
    });
  }

  Future<void> shareRestaurant(
    RestaurantDetailsDto restaurant, {
    String language = 'en',
    Rect? sharePositionOrigin,
  }) {
    final address =
        (language == 'ar'
                ? restaurant.branch?.addressArabic ?? restaurant.address
                : restaurant.address)
            .trim();
    final name = restaurant.localizedName(language);
    final branch = restaurant.branch?.label(language);
    final mapsUrl = restaurant.googleMapsUrl.trim();
    final text = [
      name,
      if (branch != null && branch.isNotEmpty) branch,
      if (address.isNotEmpty) address,
      if (mapsUrl.isNotEmpty) mapsUrl,
    ].join('\n');

    return SharePlus.instance.share(
      ShareParams(
        subject: name,
        text: text,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }
}
