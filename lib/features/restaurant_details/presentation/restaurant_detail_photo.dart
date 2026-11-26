import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';

List<RestaurantPhotoDto> orderedRestaurantPhotos(
  List<RestaurantPhotoDto> photos,
) {
  return photos.where((photo) => photo.url.trim().isNotEmpty).toList()
    ..sort((a, b) {
      if (a.isCoverPhoto != b.isCoverPhoto) return a.isCoverPhoto ? -1 : 1;
      final byOrder = a.displayOrder.compareTo(b.displayOrder);
      return byOrder == 0 ? a.id.compareTo(b.id) : byOrder;
    });
}

class RestaurantCoverHero extends StatelessWidget {
  const RestaurantCoverHero({
    super.key,
    required this.restaurantId,
    required this.child,
  });

  final int restaurantId;
  final Widget child;

  @override
  Widget build(BuildContext context) => ThurayaMotion.reduce(context)
      ? child
      : Hero(tag: ('restaurant-cover', restaurantId), child: child);
}
