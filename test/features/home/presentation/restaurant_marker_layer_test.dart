import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_marker_images.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_marker_layer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/maplibre_gl_0');
  late MapLibreMapController controller;
  late List<MethodCall> calls;

  setUp(() async {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
    final platform = MapLibreMethodChannel();
    await platform.initPlatform(0);
    controller = MapLibreMapController(
      maplibrePlatform: platform,
      initialCameraPosition: const CameraPosition(
        target: LatLng(24.71, 46.67),
        zoom: 16,
      ),
      annotationOrder: const [],
      annotationConsumeTapEvents: const [],
    );
  });
  tearDown(() {
    controller.dispose();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'installs native artwork, official award aggregation and tappable pins',
    () async {
      await RestaurantMarkerLayer.install(controller);
      final source =
          calls.singleWhere((c) => c.method == 'style#addSource').arguments
              as Map;
      final sourceProperties = source['properties'] as Map;
      expect(source['sourceId'], RestaurantMarkerLayer.sourceId);
      expect(sourceProperties['cluster'], true);
      expect(sourceProperties['clusterRadius'], 54);
      expect(sourceProperties['clusterMaxZoom'], 14);
      expect(sourceProperties['clusterProperties'], {
        'thurayaStarCount': [
          '+',
          ['get', 'thurayaStarCount'],
        ],
      });
      Map layer(String id) => calls
          .where((c) => c.method == 'symbolLayer#add')
          .map((c) => c.arguments as Map)
          .singleWhere((a) => a['layerId'] == id);
      final cluster = layer(RestaurantMarkerLayer.clusterLayerId);
      expect(cluster['enableInteraction'], true);
      final clusterProperties = cluster['properties'] as Map;
      expect(clusterProperties['icon-anchor'], 'center');
      expect(clusterProperties['icon-image'], [
        'case',
        [
          '>',
          ['get', 'thurayaStarCount'],
          0,
        ],
        RestaurantMarkerImages.clusterWithStar,
        RestaurantMarkerImages.cluster,
      ]);
      expect(
        (layer(RestaurantMarkerLayer.pointLayerId)['properties']
            as Map)['icon-image'],
        ['get', 'markerImage'],
      );
      expect(
        (layer(RestaurantMarkerLayer.selectedLayerId)['properties']
            as Map)['icon-image'],
        ['get', 'selectedMarkerImage'],
      );
      final labels =
          layer('thuraya-restaurant-point-label-layer')['properties'] as Map;
      expect(labels['text-field'], ['get', 'name']);
      expect(labels['text-variable-anchor'], [
        'left',
        'right',
        'top',
        'bottom',
      ]);
      expect(labels['text-allow-overlap'], false);
      final count =
          layer(RestaurantMarkerLayer.clusterCountLayerId)['properties'] as Map;
      expect(count['text-anchor'], 'center');
      expect(count['text-translate'], [-1.0, 2.5]);
      expect(count['text-translate-anchor'], 'viewport');
      expect(count['text-allow-overlap'], true);
      expect(count['text-field'], RestaurantMarkerLayer.clusterCountField);
      expect(count['text-color'], '#000666');
      // Pins and clusters always draw; base-map labels under them move aside.
      for (final id in [
        RestaurantMarkerLayer.clusterLayerId,
        RestaurantMarkerLayer.pointLayerId,
        RestaurantMarkerLayer.selectedLayerId,
      ]) {
        final properties = layer(id)['properties'] as Map;
        expect(properties['icon-allow-overlap'], true, reason: id);
        expect(properties['icon-ignore-placement'], false, reason: id);
      }
      // Venue names are the top layer, so they are placed before the pins
      // and keep their spot beside them.
      final symbolLayers = calls
          .where((c) => c.method == 'symbolLayer#add')
          .map((c) => (c.arguments as Map)['layerId'])
          .toList();
      expect(symbolLayers.last, 'thuraya-restaurant-point-label-layer');
      expect(calls.where((c) => c.method == 'style#addImage').length, 20);
      final hitLayers = calls
          .where((c) => c.method == 'circleLayer#add')
          .map((c) => c.arguments as Map)
          .toList();
      expect(hitLayers, hasLength(2));
      for (final hitLayer in hitLayers) {
        expect((hitLayer['properties'] as Map)['circle-radius'], 24);
      }
      expect(
        RestaurantMarkerLayer.isCluster(
          RestaurantMarkerLayer.clusterHitLayerId,
        ),
        true,
      );
      expect((clusterProperties['icon-size'] as List).first, 'step');
    },
  );

  test(
    'uses exactly the appropriate artwork, retaining awards on selection',
    () {
      for (final type in RestaurantMapPlaceType.values) {
        for (final awarded in [false, true]) {
          for (final selected in [false, true]) {
            final venue = _venue(type: type, star: awarded);
            final expected = switch ((type, awarded, selected)) {
              (RestaurantMapPlaceType.cafe, true, true) =>
                RestaurantMarkerImages.cafeStarSelected,
              (RestaurantMapPlaceType.cafe, true, false) =>
                RestaurantMarkerImages.cafeStar,
              (RestaurantMapPlaceType.cafe, false, true) =>
                RestaurantMarkerImages.cafeSelected,
              (RestaurantMapPlaceType.cafe, false, false) =>
                RestaurantMarkerImages.cafe,
              (_, true, true) => RestaurantMarkerImages.restaurantStarSelected,
              (_, true, false) => RestaurantMarkerImages.thurayaStar,
              (_, false, true) => RestaurantMarkerImages.restaurantSelected,
              (_, false, false) => RestaurantMarkerImages.restaurant,
            };
            expect(
              RestaurantMarkerLayer.markerImage(venue, selected: selected),
              expected,
            );
          }
        }
      }
    },
  );

  test(
    'overlapping branches keep distinct feature IDs and a shared restaurant ID',
    () {
      final siblings = [
        for (final id in [71, 83])
          RestaurantMapMarker.fromJson({
            'id': 42,
            'branchId': id,
            'name': 'Cafe',
            'branchName': 'Branch $id',
            'branchNameArabic': 'الموقع $id',
            'latitude': 24.71,
            'longitude': 46.67,
            'hasThurayaStar': true,
            'placeType': 'cafe',
          }),
      ];
      final features =
          (RestaurantMarkerLayer.featureCollection(siblings, 'ar')['features']
                  as List)
              .cast<Map>();
      expect(features.map((f) => f['id']), [71, 83]);
      for (final feature in features) {
        final props = feature['properties'] as Map;
        expect(props['restaurantId'], 42);
        expect(props['branchId'], feature['id']);
        expect(props['name'], contains('الموقع'));
        expect(props['thurayaStarCount'], 1);
        expect(props['markerImage'], RestaurantMarkerImages.cafeStar);
      }
    },
  );

  test(
    'ratings never grant the official award; localized features retain coordinates',
    () {
      for (final star in [false, true]) {
        final collection = RestaurantMarkerLayer.featureCollection([
          _venue(star: star),
        ], 'ar');
        final feature = (collection['features'] as List).single as Map;
        expect((feature['geometry'] as Map)['coordinates'], [46.67, 24.71]);
        final properties = feature['properties'] as Map;
        expect(properties['name'], 'بيت البرجر');
        expect(properties['thurayaStarCount'], star ? 1 : 0);
        expect(
          properties['markerImage'],
          star
              ? RestaurantMarkerImages.thurayaStar
              : RestaurantMarkerImages.restaurant,
        );
      }
    },
  );

  test(
    'pin anchor stays at coordinates through every density and animation scale',
    () {
      for (final density in [1.0, 2.0, 3.0, 3.5]) {
        for (final scale in [1.0, 1.28, 1.31]) {
          final properties = RestaurantMarkerLayer.pinProperties(
            imagePixelRatio: density,
            scale: scale,
          ).toJson();
          expect(properties['icon-anchor'], 'bottom');
          final offset = (properties['icon-offset'] as List)[1] as num;
          final iconSize = properties['icon-size'] as num;
          final displayHeight = 64 * 3 / density * iconSize;
          expect(-displayHeight * 0.05 + offset * iconSize, closeTo(0, 1e-10));
        }
      }
      expect(
        RestaurantMarkerLayer.selectionDuration,
        const Duration(milliseconds: 180),
      );
      expect(RestaurantMarkerLayer.selectionCurve, Curves.easeOutCubic);
      expect(RestaurantMarkerLayer.selectedScale, 1.16);
    },
  );

  test(
    'selection and animation never rebuild clusters or regenerate images',
    () async {
      await RestaurantMarkerLayer.updateSelected(
        controller,
        _venue(star: true),
        'ar',
      );
      await RestaurantMarkerLayer.updateSelectedScale(controller, 1.28, 3);
      await RestaurantMarkerLayer.updateSelected(controller, null, 'ar');
      expect(
        calls
            .where((c) => c.method == 'source#setGeoJson')
            .map((c) => (c.arguments as Map)['sourceId']),
        [
          RestaurantMarkerLayer.selectedSourceId,
          RestaurantMarkerLayer.selectedSourceId,
        ],
      );
      expect(calls.any((c) => c.method == 'style#addImage'), false);
      final scaleCall = calls.singleWhere(
        (c) => c.method == 'layer#setProperties',
      );
      expect((scaleCall.arguments as Map)['properties'], {'icon-size': 1.28});
      final filters = calls
          .where((c) => c.method == 'style#setFilter')
          .toList();
      expect(filters, hasLength(2));
      expect(jsonDecode((filters.first.arguments as Map)['filter'] as String), [
        'all',
        [
          '!',
          ['has', 'point_count'],
        ],
        [
          '!=',
          ['get', 'branchId'],
          9,
        ],
      ]);
      expect(jsonDecode((filters.last.arguments as Map)['filter'] as String), [
        '!',
        ['has', 'point_count'],
      ]);
    },
  );

  test(
    'cluster count displays exact dynamic digits including 100+ and large counts',
    () {
      for (final count in [2, 19, 100, 128, 999, 1000, 10001, 4294967295]) {
        final digits =
            _evaluate(RestaurantMarkerLayer.clusterCountField, count) as String;
        expect(digits, '$count');
      }
    },
  );

  test('native count size stays constant across display densities', () async {
    for (final density in [2.0, 2.625, 3.0]) {
      final images = await RestaurantMarkerImages.load(digitScale: density);
      expect(
        await RestaurantMarkerImages.load(digitScale: density),
        same(images),
      );
      final codec = await ui.instantiateImageCodec(
        images['${RestaurantMarkerImages.digitPrefix}6']!,
      );
      final frame = await codec.getNextFrame();
      expect(frame.image.width / density, closeTo(9, .2));
      expect(frame.image.height / density, closeTo(24, .2));
      frame.image.dispose();
      codec.dispose();
    }
  });

  test(
    'caches ten distinct transparent 192px artwork sprites and ten digits',
    () async {
      final first = await RestaurantMarkerImages.load();
      final second = await RestaurantMarkerImages.load();
      expect(identical(first, second), true);
      final names = RestaurantMarkerImages.artwork(AppColors.light).keys;
      expect(first.keys, containsAll(names));
      expect(first.length, 20);
      final artworkHashes = <String>{};
      for (final entry in first.entries) {
        final codec = await ui.instantiateImageCodec(entry.value);
        final frame = await codec.getNextFrame();
        expect(
          frame.image.width,
          entry.key.startsWith(RestaurantMarkerImages.digitPrefix) ? 27 : 192,
        );
        expect(
          frame.image.height,
          entry.key.startsWith(RestaurantMarkerImages.digitPrefix) ? 72 : 192,
        );
        final rgba = (await frame.image.toByteData())!;
        expect(rgba.getUint8(3), 0);
        expect(rgba.buffer.asUint8List().where((v) => v != 0), isNotEmpty);
        if (names.contains(entry.key)) {
          artworkHashes.add(base64Encode(entry.value));
        }
        frame.image.dispose();
        codec.dispose();
      }
      expect(artworkHashes, hasLength(10));
    },
  );

  test('each theme gets its own artwork, colored from its palette', () async {
    final light = await RestaurantMarkerImages.load();
    final dark = await RestaurantMarkerImages.load(colors: AppColors.dark);
    expect(
      await RestaurantMarkerImages.load(colors: AppColors.dark),
      same(dark),
    );
    for (final name in RestaurantMarkerImages.artwork(AppColors.light).keys) {
      expect(dark[name], isNot(light[name]), reason: name);
    }

    String svg(AppColors colors, String name) =>
        RestaurantMarkerImages.artwork(colors)[name]!;
    // Selected pins use the theme's primary color.
    expect(
      svg(AppColors.light, RestaurantMarkerImages.cafeSelected),
      contains('fill="#000666"'),
    );
    expect(
      svg(AppColors.dark, RestaurantMarkerImages.cafeSelected),
      contains('fill="#b9bcff"'),
    );
    // Dark pins: a tinted fill with a light rim, so they stand above roads.
    expect(
      svg(AppColors.dark, RestaurantMarkerImages.restaurant),
      allOf(contains('fill="#303459"'), contains('stroke="#c3c5d6"')),
    );
    expect(
      svg(AppColors.light, RestaurantMarkerImages.restaurant),
      allOf(contains('fill="#ffffff"'), contains('stroke="#857e79"')),
    );
    // Restaurants and cafés share one pin color and differ by glyph.
    for (final colors in [AppColors.light, AppColors.dark]) {
      final restaurant = svg(colors, RestaurantMarkerImages.restaurant);
      final cafe = svg(colors, RestaurantMarkerImages.cafe);
      expect(restaurant, isNot(cafe));
      expect(
        restaurant.replaceAll(RegExp(r'<path d="M24\.8[^"]*"'), ''),
        cafe.replaceAll(RegExp(r'<path d="M24\.8[^"]*"'), ''),
      );
    }
    // The award badge is solid gold, only on Star artwork.
    for (final colors in [AppColors.light, AppColors.dark]) {
      final gold =
          '#${(colors.secondary.toARGB32() & 0xFFFFFF).toRadixString(16)}';
      for (final name in RestaurantMarkerImages.artwork(colors).keys) {
        final star = name.contains('star');
        expect(svg(colors, name).contains('fill="$gold"'), star, reason: name);
      }
    }
  });
}

RestaurantMapMarker _venue({
  RestaurantMapPlaceType type = RestaurantMapPlaceType.restaurant,
  bool star = false,
}) => RestaurantMapMarker(
  id: 9,
  name: 'Burger House',
  nameArabic: 'بيت البرجر',
  latitude: 24.71,
  longitude: 46.67,
  placeType: type,
  hasThurayaStar: star,
  userRatingAverage: 5,
  thurayaRatingAverage: 5,
);

// Evaluates only the count expression's operators to check digit order and
// boundary cases independently of MapLibre's platform channel mock.
Object _evaluate(Object value, int count) {
  if (value is! List) return value;
  Object eval(int index) => _evaluate(value[index] as Object, count);
  switch (value.first) {
    case 'get':
      return count;
    case 'to-string':
      return '${eval(1)}';
    case 'length':
      return (eval(1) as String).length;
    case '==':
      return eval(1) == eval(2);
    case 'case':
      for (var i = 1; i < value.length - 1; i += 2) {
        if (_evaluate(value[i] as Object, count) == true) {
          return _evaluate(value[i + 1] as Object, count);
        }
      }
      return _evaluate(value.last as Object, count);
    case 'slice':
      return (eval(1) as String).substring(eval(2) as int, eval(3) as int);
    case 'concat':
      return '${eval(1)}${eval(2)}';
    case 'image':
      return (eval(1) as String).replaceFirst(
        RestaurantMarkerImages.digitPrefix,
        '',
      );
    case 'format':
      return [
        for (var i = 1; i < value.length; i += 2)
          _evaluate(value[i] as Object, count),
      ].join();
    default:
      throw StateError('Unexpected expression $value');
  }
}
