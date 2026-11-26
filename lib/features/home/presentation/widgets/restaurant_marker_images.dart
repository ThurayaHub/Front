import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Shared MapLibre sprites rasterized from the supplied artwork, never per POI.
abstract final class RestaurantMarkerImages {
  static const restaurant = 'thuraya-restaurant-default';
  static const cafe = 'thuraya-cafe-default';
  static const restaurantSelected = 'thuraya-restaurant-selected';
  static const cafeSelected = 'thuraya-cafe-selected';
  static const thurayaStar = 'thuraya-restaurant-star';
  static const cafeStar = 'thuraya-cafe-star';
  static const restaurantStarSelected = 'thuraya-restaurant-star-selected';
  static const cafeStarSelected = 'thuraya-cafe-star-selected';
  static const cluster = 'thuraya-cluster';
  static const clusterWithStar = 'thuraya-cluster-star';
  static const digitPrefix = 'thuraya-count-';
  static const imageSize = 64.0;
  // 3x keeps the compressed map symbols crisp while they scale.
  static const rasterScale = 3.0;
  static const countFontSize = 15.0;
  static const digitWidth = 10.0;
  static const digitHeight = 24.0;

  static const assets = <String, String>{
    restaurant: 'restaurant_default.svg',
    cafe: 'cafe_default.svg',
    restaurantSelected: 'restaurant_selected.svg',
    cafeSelected: 'cafe_selected.svg',
    thurayaStar: 'restaurant_thuraya_star.svg',
    cafeStar: 'cafe_thuraya_star.svg',
    restaurantStarSelected: 'restaurant_thuraya_star_selected.svg',
    cafeStarSelected: 'cafe_thuraya_star_selected.svg',
    cluster: 'cluster_background.svg',
    clusterWithStar: 'cluster_background_with_star.svg',
  };

  static Future<Map<String, Uint8List>>? _images;
  static Map<String, Uint8List>? _loadedImages;

  static Future<Map<String, Uint8List>> load() {
    final loaded = _loadedImages;
    return loaded == null ? _images ??= _load() : SynchronousFuture(loaded);
  }

  static Future<Map<String, Uint8List>> _load() async {
    try {
      final images = <String, Uint8List>{};
      for (final entry in assets.entries) {
        final picture = await vg.loadPicture(
          SvgAssetLoader('assets/map_markers/${entry.value}'),
          null,
        );
        try {
          images[entry.key] = await _png(imageSize, imageSize, (canvas) {
            canvas.drawPicture(picture.picture);
          });
        } finally {
          picture.picture.dispose();
        }
      }
      // Native inline images lay out any cluster count in the bundled font,
      // including offline and on the iOS PBF path. Only ten sprites are needed.
      final font = FontLoader('IBM Plex Sans Arabic')
        ..addFont(
          rootBundle.load('assets/fonts/IBMPlexSansArabic-SemiBold.ttf'),
        );
      await font.load();
      for (var digit = 0; digit < 10; digit++) {
        final painter = TextPainter(
          text: TextSpan(
            text: '$digit',
            style: const TextStyle(
              fontFamily: 'IBM Plex Sans Arabic',
              fontWeight: FontWeight.w600,
              fontSize: countFontSize,
              color: Color(0xFF454652),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        try {
          images['$digitPrefix$digit'] = await _png(
            digitWidth,
            digitHeight,
            (canvas) => painter.paint(
              canvas,
              Offset(
                (digitWidth - painter.width) / 2,
                (digitHeight - painter.height) / 2,
              ),
            ),
          );
        } finally {
          painter.dispose();
        }
      }
      return _loadedImages = Map.unmodifiable(images);
    } catch (_) {
      _images = null; // Allow a subsequent map to retry a failed asset load.
      rethrow;
    }
  }

  static Future<Uint8List> _png(
    double width,
    double height,
    void Function(Canvas) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(rasterScale));
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(
        (width * rasterScale).round(),
        (height * rasterScale).round(),
      );
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }
}
