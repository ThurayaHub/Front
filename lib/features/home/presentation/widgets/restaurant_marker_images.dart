import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_marker_artwork.dart';

/// Shared MapLibre sprites rasterized once per theme, never per POI.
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
  static const digitWidth = 9.0;
  static const digitHeight = 24.0;

  /// The SVG artwork for every sprite name, colored for [colors].
  static Map<String, String> artwork(AppColors colors) => {
    restaurant: RestaurantMarkerArtwork.pin(colors, cafe: false),
    cafe: RestaurantMarkerArtwork.pin(colors, cafe: true),
    restaurantSelected: RestaurantMarkerArtwork.pin(
      colors,
      cafe: false,
      selected: true,
    ),
    cafeSelected: RestaurantMarkerArtwork.pin(
      colors,
      cafe: true,
      selected: true,
    ),
    thurayaStar: RestaurantMarkerArtwork.pin(colors, cafe: false, star: true),
    cafeStar: RestaurantMarkerArtwork.pin(colors, cafe: true, star: true),
    restaurantStarSelected: RestaurantMarkerArtwork.pin(
      colors,
      cafe: false,
      selected: true,
      star: true,
    ),
    cafeStarSelected: RestaurantMarkerArtwork.pin(
      colors,
      cafe: true,
      selected: true,
      star: true,
    ),
    cluster: RestaurantMarkerArtwork.cluster(colors),
    clusterWithStar: RestaurantMarkerArtwork.cluster(colors, star: true),
  };

  static final _images =
      <(double, AppColors), Future<Map<String, Uint8List>>>{};
  static Future<void>? _font;

  static Future<Map<String, Uint8List>> load({
    double digitScale = rasterScale,
    AppColors colors = AppColors.light,
  }) => _images[(digitScale, colors)] ??= _load(digitScale, colors);

  static Future<Map<String, Uint8List>> _load(
    double digitScale,
    AppColors colors,
  ) async {
    final key = (digitScale, colors);
    try {
      final images = <String, Uint8List>{};
      for (final entry in artwork(colors).entries) {
        final picture = await vg.loadPicture(
          SvgStringLoader(entry.value),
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
      await (_font ??= _loadCountFont());
      for (var digit = 0; digit < 10; digit++) {
        final painter = TextPainter(
          text: TextSpan(
            text: '$digit',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans Arabic',
              fontWeight: FontWeight.w600,
              fontSize: countFontSize,
              color: colors.primary,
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
            scale: digitScale,
          );
        } finally {
          painter.dispose();
        }
      }
      final loaded = Map<String, Uint8List>.unmodifiable(images);
      _images[key] = SynchronousFuture(loaded);
      return loaded;
    } catch (_) {
      _images.remove(key);
      rethrow;
    }
  }

  static Future<void> _loadCountFont() async {
    final font = FontLoader('IBM Plex Sans Arabic')
      ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-SemiBold.ttf'));
    try {
      await font.load();
    } catch (_) {
      _font = null;
      rethrow;
    }
  }

  static Future<Uint8List> _png(
    double width,
    double height,
    void Function(Canvas) paint, {
    double scale = rasterScale,
  }) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(scale));
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(
        (width * scale).round(),
        (height * scale).round(),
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
