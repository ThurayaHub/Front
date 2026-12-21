import 'package:flutter/painting.dart';
import 'package:thuraya/core/theme/app_colors.dart';

/// Map pin and cluster artwork as 64 × 64 SVG, colored for one theme.
///
/// Restaurants and cafés share one pin and differ by glyph only. A Thuraya
/// Star adds a solid gold badge; it never depends on ratings.
abstract final class RestaurantMarkerArtwork {
  static const size = 64;

  static const _pin =
      'M26 23.3h12c6 0 10.4 4.4 10.4 10.4v9.2c0 5.8-4.6 10.4-10.4 10.4h-1.2'
      'l-4.2 6.9a.7.7 0 0 1-1.2 0l-4.2-6.9H26c-5.8 0-10.4-4.6-10.4-10.4v-9.2'
      'c0-6 4.4-10.4 10.4-10.4Z';
  static const _restaurantGlyph =
      'M24.8 31.3v5.1a2.8 2.8 0 0 0 5.6 0v-5.1m-2.8 0v16.2m10.9-16.2'
      'c-2.9 1.4-4.3 4.3-4.3 8v1.6h4.3m0-9.6v16.2';
  static const _cafeGlyph =
      'M24.8 35.9h12v4.6a5.6 5.6 0 0 1-5.6 5.6h-.8a5.6 5.6 0 0 1-5.6-5.6Z'
      'm12 1h1.7a2.5 2.5 0 0 1 0 5h-1.8m-13.3 6.4h15.4M28.2 30.7v2m4-2.5v2.5';
  static const _star =
      'M0-4.9 1.4-1.5 5-1.2 2.3 1.1 3.1 4.5 0 2.7-3.1 4.5-2.3 1.1-5-1.2'
      '-1.4-1.5Z';

  /// Returns the pin artwork for one venue state.
  static String pin(
    AppColors colors, {
    required bool cafe,
    bool selected = false,
    bool star = false,
  }) {
    final palette = _Palette(colors);
    final fill = selected ? palette.selectedFill : palette.fill;
    final outline = selected ? palette.selectedOutline : palette.outline;
    final glyph = selected ? palette.selectedGlyph : palette.glyph;
    return _svg('''
  <path transform="translate(0 1.25)" d="$_pin" fill="${palette.shadow}" fill-opacity="${palette.shadowOpacity}"/>
  <path d="$_pin" fill="$fill" stroke="$outline" stroke-width="${selected ? 1.65 : palette.outlineWidth}" stroke-linejoin="round"/>
  <path d="${cafe ? _cafeGlyph : _restaurantGlyph}" fill="none" stroke="$glyph" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
  ${star ? _badge(palette, 45.5, 23.5) : ''}''');
  }

  /// Returns the cluster background; the count is drawn by a separate layer.
  static String cluster(AppColors colors, {bool star = false}) {
    final palette = _Palette(colors);
    return _svg('''
  <circle cx="32" cy="33.4" r="16.5" fill="${palette.shadow}" fill-opacity="${palette.shadowOpacity}"/>
  <circle cx="32" cy="32" r="16" fill="${palette.fill}" stroke="${star ? palette.starFill : palette.outline}" stroke-width="${star ? 1.8 : palette.clusterOutlineWidth}"/>
  ${star ? _badge(palette, 44, 19.5) : ''}''');
  }

  static String _badge(_Palette palette, double x, double y) =>
      '<circle cx="$x" cy="$y" r="8.5" fill="${palette.starFill}" '
      'stroke="${palette.starRing}" stroke-width="1.5"/>'
      '<path d="$_star" transform="translate($x $y) scale(1.15)" '
      'fill="${palette.starInk}"/>';

  static String _svg(String body) =>
      '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" '
      'viewBox="0 0 $size $size">$body\n</svg>';
}

final class _Palette {
  _Palette(AppColors colors) : dark = identical(colors, AppColors.dark) {
    // On the dark map a tinted fill with a light rim keeps pins above the
    // major roads, which are about as bright as any mid-tone fill.
    fill = _hex(dark ? colors.selection : colors.surfaceRaised);
    outline = _hex(dark ? colors.textSecondary : colors.controlBorder);
    outlineWidth = dark ? 1.4 : 1.15;
    clusterOutlineWidth = dark ? 1.3 : 1.05;
    glyph = _hex(dark ? colors.textPrimary : colors.textSecondary);
    selectedFill = _hex(colors.primary);
    // A ring in the page color keeps the selected pin apart from roads.
    selectedOutline = _hex(dark ? colors.background : colors.surfaceRaised);
    selectedGlyph = _hex(colors.onPrimary);
    starFill = _hex(colors.secondary);
    starRing = _hex(colors.surfaceRaised);
    // Navy on light gold; the dark theme's deep navy on its brighter gold.
    starInk = _hex(dark ? colors.onPrimary : colors.primary);
    shadow = dark ? '#000000' : '#26201D';
    shadowOpacity = dark ? .45 : .14;
  }

  final bool dark;
  late final String fill;
  late final String outline;
  late final double outlineWidth;
  late final double clusterOutlineWidth;
  late final String glyph;
  late final String selectedFill;
  late final String selectedOutline;
  late final String selectedGlyph;
  late final String starFill;
  late final String starRing;
  late final String starInk;
  late final String shadow;
  late final double shadowOpacity;

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}
