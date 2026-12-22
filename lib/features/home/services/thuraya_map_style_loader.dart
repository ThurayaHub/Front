import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Prepares the MapLibre style for the renderer used by the current platform.
///
/// MapLibre Native 6.28's OpenType `font-faces` path shapes Arabic glyphs but
/// lays them out in left-to-right order. On iOS and Android, keep the whole
/// label on the PBF glyph path, where MapLibre applies Arabic shaping and the
/// Unicode bidi algorithm together. The web retains the original style in
/// Arabic and the light theme.
class ThurayaMapStyleLoader {
  const ThurayaMapStyleLoader._();

  static final _prepared = <(String, bool, String, bool), String>{};

  static Future<String> loadForCurrentPlatform({
    required String styleAsset,
    TargetPlatform? platform,
    String languageCode = 'ar',
    bool dark = false,
  }) {
    final resolvedPlatform = platform ?? defaultTargetPlatform;
    final usePbf =
        !kIsWeb &&
        (resolvedPlatform == TargetPlatform.iOS ||
            resolvedPlatform == TargetPlatform.android);
    if (!usePbf && languageCode != 'en' && !dark) {
      return SynchronousFuture(styleAsset);
    }

    final key = (styleAsset, usePbf, languageCode, dark);
    final cached = _prepared[key];
    if (cached != null) return SynchronousFuture(cached);
    return _prepare(
      styleAsset,
      usePbf,
      languageCode,
      dark,
    ).then((style) => _prepared[key] = style);
  }

  static Future<String> _prepare(
    String styleAsset,
    bool usePbf,
    String languageCode,
    bool dark,
  ) async {
    final style = _decode(await rootBundle.loadString(styleAsset));
    if (usePbf) style.remove('font-faces');
    if (languageCode == 'en') {
      for (final layer in (style['layers'] as List).whereType<Map>()) {
        final layout = layer['layout'];
        if (layout is! Map) continue;
        final textField = layout['text-field'];
        if (textField is List &&
            textField.any(
              (value) => value is List && value.contains('name:ar'),
            )) {
          layout['text-field'] = const [
            'coalesce',
            ['get', 'name:en'],
            ['get', 'name_en'],
            ['get', 'name:latin'],
            ['get', 'name'],
            ['get', 'name:ar'],
          ];
        }
      }
    }
    if (dark) {
      // GL JS renders the credits outside Flutter. Follow the selected map
      // theme even when it differs from the browser's color scheme.
      if (kIsWeb) {
        final source = style['sources']['openmaptiles'];
        source['attribution'] =
            '<span class="thuraya-dark">${source['attribution']}</span>';
      }
      for (final layer in (style['layers'] as List).whereType<Map>()) {
        _darken(layer);
      }
    }
    return jsonEncode(style);
  }

  static void _darken(Map<dynamic, dynamic> layer) {
    final paint = layer['paint'];
    if (paint is! Map) return;
    final id = layer['id'] as String;
    final colors = {
      'background-color': '#0D1021',
      'fill-color': _darkShape(id),
      'fill-outline-color': '#262C4C',
      'line-color': _darkShape(id),
      'text-color': _darkLabel(id),
      'text-halo-color': '#0B0E1F',
    };
    for (final MapEntry(:key, :value) in colors.entries) {
      if (paint.containsKey(key)) paint[key] = value;
    }
  }

  // The first match wins, so specific layer names come before general ones.
  static String _darkShape(String id) => switch (id) {
    _ when id.contains(RegExp('park|wood|grass|cemetery')) => '#14302F',
    _ when id.startsWith('land') => '#0F1328',
    _ when id.startsWith('water') => '#143049',
    _ when id.startsWith('building') => '#1B203B',
    _ when id.contains('casing') => '#0B0E1F',
    _ when id.contains(RegExp('rail|cablecar|boundary|ferry')) => '#6A709C',
    _ when id.contains(RegExp('motorway|trunk|primary')) => '#444B78',
    _ when id.contains(RegExp('secondary|link')) => '#333960',
    _ => '#262C4C',
  };

  static String _darkLabel(String id) => switch (id) {
    _ when id.startsWith('water') => '#8DB5CE',
    _ when id.contains('park') => '#93BCA3',
    _ when id.startsWith('label_') => '#D3D6E8',
    _ => '#A9AEC9',
  };

  @visibleForTesting
  static String useNativePbfGlyphs(String styleJson) {
    return jsonEncode(_decode(styleJson)..remove('font-faces'));
  }

  static Map<String, dynamic> _decode(String styleJson) {
    final style = jsonDecode(styleJson);
    if (style is! Map<String, dynamic>) {
      throw const FormatException('The MapLibre style root must be an object.');
    }

    return style;
  }
}
