import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Prepares the MapLibre style for the renderer used by the current platform.
///
/// MapLibre Native 6.28's OpenType `font-faces` path shapes Arabic glyphs but
/// lays them out in left-to-right order. On iOS, keep the whole label on the
/// PBF glyph path, where MapLibre applies Arabic shaping and the Unicode bidi
/// algorithm together. Other platforms retain the original style unchanged.
class ThurayaMapStyleLoader {
  const ThurayaMapStyleLoader._();

  static final _prepared = <(String, bool, String), String>{};

  static Future<String> loadForCurrentPlatform({
    required String styleAsset,
    TargetPlatform? platform,
    String languageCode = 'ar',
  }) {
    final resolvedPlatform = platform ?? defaultTargetPlatform;
    final usePbf = !kIsWeb && resolvedPlatform == TargetPlatform.iOS;
    if (!usePbf && languageCode != 'en') return SynchronousFuture(styleAsset);

    final key = (styleAsset, usePbf, languageCode);
    final cached = _prepared[key];
    if (cached != null) return SynchronousFuture(cached);
    return _prepare(
      styleAsset,
      usePbf,
      languageCode,
    ).then((style) => _prepared[key] = style);
  }

  static Future<String> _prepare(
    String styleAsset,
    bool usePbf,
    String languageCode,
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
    return jsonEncode(style);
  }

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
