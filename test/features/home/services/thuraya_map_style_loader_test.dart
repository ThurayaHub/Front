import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/features/home/services/thuraya_map_style_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    test(
      '${platform.name} loader uses MapLibre native PBF shaping for Arabic',
      () async {
        final prepared = await ThurayaMapStyleLoader.loadForCurrentPlatform(
          styleAsset: 'assets/map/thuraya_map_style.json',
          platform: platform,
        );
        final style = jsonDecode(prepared) as Map<String, dynamic>;

        expect(style, isNot(contains('font-faces')));
        expect(style['glyphs'], contains('tiles.openfreemap.org/fonts/'));
      },
    );
  }

  test(
    'English map labels prefer English and retain the provider resources',
    () async {
      final prepared = await ThurayaMapStyleLoader.loadForCurrentPlatform(
        styleAsset: 'assets/map/thuraya_map_style.json',
        languageCode: 'en',
        platform: TargetPlatform.android,
      );
      final style = jsonDecode(prepared) as Map<String, dynamic>;
      final layers = (style['layers'] as List).cast<Map<String, dynamic>>();
      for (final id in [
        'highway-name-major',
        'label_other',
        'thuraya-park-name',
      ]) {
        final layer = layers.singleWhere((item) => item['id'] == id);
        final labels = layer['layout']['text-field'] as List;
        expect(labels[1], ['get', 'name:en']);
        expect(labels.last, ['get', 'name:ar']);
      }
      expect(style['glyphs'], contains('tiles.openfreemap.org/fonts/'));
      expect(style['sources'], contains('openmaptiles'));
    },
  );

  test('the dark map recolors every area, road and label', () async {
    final prepared = await ThurayaMapStyleLoader.loadForCurrentPlatform(
      styleAsset: 'assets/map/thuraya_map_style.json',
      platform: TargetPlatform.android,
      dark: true,
    );
    final layers = (jsonDecode(prepared)['layers'] as List).cast<Map>();
    double luminance(Object? hex) => Color(
      0xFF000000 | int.parse((hex! as String).substring(1), radix: 16),
    ).computeLuminance();

    for (final layer in layers) {
      final paint = layer['paint'] as Map? ?? const {};
      for (final MapEntry(:key, :value) in paint.entries) {
        if (!(key as String).endsWith('-color')) continue;
        expect(
          luminance(value),
          key == 'text-color' ? greaterThan(.35) : lessThan(.2),
          reason: '${layer['id']} $key',
        );
      }
    }
  });

  test('PBF preparation changes no style content except font-faces', () {
    const source =
        '{'
        '"version":8,'
        '"glyphs":"https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf",'
        '"font-faces":{"Noto Sans Regular":[{"url":"font.ttf"}]},'
        '"layers":[]'
        '}';

    final prepared = ThurayaMapStyleLoader.useNativePbfGlyphs(source);
    final style = jsonDecode(prepared) as Map<String, dynamic>;

    expect(style, isNot(contains('font-faces')));
    expect(style['version'], 8);
    expect(style['glyphs'], contains('tiles.openfreemap.org/fonts/'));
    expect(style['layers'], isEmpty);
  });
}
