import 'dart:ui';

import 'package:share_plus/share_plus.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:url_launcher/url_launcher.dart';

class RestaurantExternalActions {
  const RestaurantExternalActions();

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
    Rect? sharePositionOrigin,
  }) {
    final address = restaurant.address.trim();
    final mapsUrl = restaurant.googleMapsUrl.trim();
    final text = [
      restaurant.name.trim(),
      if (address.isNotEmpty) address,
      if (mapsUrl.isNotEmpty) mapsUrl,
    ].join('\n');

    return SharePlus.instance.share(
      ShareParams(
        subject: restaurant.name.trim(),
        text: text,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }
}
