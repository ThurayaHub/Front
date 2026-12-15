import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Map<String, dynamic> style;
  late Map<String, Map<String, dynamic>> layers;

  setUpAll(() async {
    final source = await File(
      'assets/map/thuraya_map_style.json',
    ).readAsString();
    style = Map<String, dynamic>.from(jsonDecode(source) as Map);
    layers = {
      for (final layer in style['layers'] as List<dynamic>)
        (layer as Map<String, dynamic>)['id'] as String: layer,
    };
  });

  test('uses OpenFreeMap resources in a valid local MapLibre style', () {
    expect(style['version'], 8);
    expect(style['sprite'], startsWith('https://tiles.openfreemap.org/'));
    expect(style['glyphs'], startsWith('https://tiles.openfreemap.org/'));

    final sources = style['sources'] as Map<String, dynamic>;
    final openMapTiles = sources['openmaptiles'] as Map<String, dynamic>;
    expect(openMapTiles['type'], 'vector');
    expect(openMapTiles['url'], 'https://tiles.openfreemap.org/planet');
    expect(layers.length, (style['layers'] as List<dynamic>).length);
  });

  test('short map credits link to both required sources', () {
    final credit = style['sources']['openmaptiles']['attribution'] as String;
    expect(credit, contains('href="https://openmaptiles.org/"'));
    expect(credit, contains('href="https://www.openstreetmap.org/copyright"'));
    expect(
      credit.replaceAll(RegExp('<[^>]*>'), ''),
      '© OpenMapTiles · © OpenStreetMap',
    );
  });

  test('provides Arabic font files for native complex-text shaping', () {
    final fontFaces = style['font-faces'] as Map<String, dynamic>;

    for (final fontStack in ['Noto Sans Regular', 'Noto Sans Bold']) {
      final faces = fontFaces[fontStack] as List<dynamic>;
      expect(faces, hasLength(1));

      final arabicFace = faces.single as Map<String, dynamic>;
      expect(arabicFace['url'], startsWith('https://'));
      expect(arabicFace['url'], endsWith('.ttf'));
      expect(
        arabicFace['unicode-range'],
        containsAll(<String>['U+0600-06FF', 'U+0750-077F', 'U+08A0-08FF']),
      );
    }
  });

  test('uses the Thuraya light palette without Bright road colors', () {
    expect(_paint(layers, 'background', 'background-color'), '#F8F6F1');
    expect(_paint(layers, 'highway-minor', 'line-color'), '#FFFDF9');
    expect(_paint(layers, 'highway-primary', 'line-color'), '#EFE6D7');
    expect(_paint(layers, 'highway-motorway', 'line-color'), '#EBDFCB');
    expect(_paint(layers, 'building', 'fill-color'), '#E7E2DA');
    expect(_paint(layers, 'park', 'fill-color'), '#DCE8D9');
    expect(_paint(layers, 'water', 'fill-color'), '#C7E0EA');

    expect(layers['building']!['minzoom'], 15);
    expect(
      layers['highway-name-minor']!['minzoom'],
      greaterThan(layers['highway-name-major']!['minzoom'] as num),
    );
    expect(layers['thuraya-park-name']!['source-layer'], 'park');
    final transportationLayers = layers.values.where(
      (layer) => layer['source-layer'] == 'transportation',
    );
    final encodedRoads = jsonEncode(transportationLayers.toList());
    for (final oldColor in [
      '#e9ac77',
      '#fc8',
      '#fea',
      '#ffdaa6',
      '#fff4c6',
      'rgba(200, 147, 102, 1)',
      'rgba(244, 209, 158, 1)',
      'hsl(28,76%,67%)',
    ]) {
      expect(encodedRoads, isNot(contains(oldColor)));
    }
  });

  test('hides basemap POIs and renders geographic labels Arabic-first', () {
    for (final layerId in ['poi_r20', 'poi_r7', 'poi_r1', 'poi_transit']) {
      final layout = layers[layerId]!['layout'] as Map<String, dynamic>;
      expect(layout['visibility'], 'none');
    }

    final localizedLabels = layers.values.where((layer) {
      if (layer['type'] != 'symbol') return false;
      final layout = layer['layout'];
      if (layout is! Map<String, dynamic>) return false;
      return jsonEncode(layout['text-field']).contains('name:nonlatin');
    });
    expect(localizedLabels, isNotEmpty);

    for (final layer in localizedLabels) {
      final layout = layer['layout'] as Map<String, dynamic>;
      final textField = jsonEncode(layout['text-field']);
      expect(textField, contains('name:ar'));
      expect(textField, isNot(contains('concat')));
    }

    final neighborhoodLayout =
        layers['label_other']!['layout'] as Map<String, dynamic>;
    expect(neighborhoodLayout['text-font'], ['Noto Sans Regular']);
    expect(neighborhoodLayout['text-letter-spacing'], 0);
    expect(neighborhoodLayout['text-transform'], 'none');
    expect(neighborhoodLayout['text-size'], [
      'interpolate',
      ['linear'],
      ['zoom'],
      8,
      12,
      12,
      14,
    ]);
  });
}

Object? _paint(
  Map<String, Map<String, dynamic>> layers,
  String layerId,
  String property,
) {
  final paint = layers[layerId]!['paint'] as Map<String, dynamic>;
  return paint[property];
}
