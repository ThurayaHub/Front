import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/theme/app_colors.dart';

void main() {
  double contrast(Color a, Color b) {
    final (x, y) = (a.computeLuminance(), b.computeLuminance());
    return (math.max(x, y) + .05) / (math.min(x, y) + .05);
  }

  void expectReadable(AppColors colors, {required List<Color> texts}) {
    for (final ground in [
      colors.background,
      colors.surface,
      colors.surfaceRaised,
      colors.panel,
    ]) {
      for (final text in texts) {
        expect(contrast(text, ground), greaterThanOrEqualTo(4.5));
      }
      expect(contrast(colors.controlBorder, ground), greaterThanOrEqualTo(3));
    }
    for (final (text, ground) in [
      (colors.onPrimary, colors.primary),
      (colors.onError, colors.error),
      (colors.primary, colors.selection),
      (colors.ratingAccent, colors.awardSurface),
      (colors.ratingAccent, colors.awardFill),
      (colors.textSecondary, colors.awardFill),
      for (final segment in colors.wheelSegments) (colors.primary, segment),
    ]) {
      expect(contrast(text, ground), greaterThanOrEqualTo(4.5));
    }
  }

  test('the light palette keeps text and controls readable', () {
    const colors = AppColors.light;
    // Light gold is a decorative Star colour, never text, so it is not listed.
    expectReadable(
      colors,
      texts: [
        colors.primary,
        colors.textPrimary,
        colors.textSecondary,
        colors.textMuted,
        colors.ratingAccent,
        colors.success,
        colors.error,
      ],
    );
  });

  test('the dark palette keeps text and controls readable', () {
    const colors = AppColors.dark;
    expectReadable(
      colors,
      texts: [
        colors.primary,
        colors.secondary,
        colors.textPrimary,
        colors.textSecondary,
        colors.textMuted,
        colors.ratingAccent,
        colors.success,
        colors.error,
      ],
    );
  });

  test('dark layers step up so cards and sheets read as separate', () {
    const colors = AppColors.dark;
    expect(
      contrast(colors.surface, colors.background),
      greaterThanOrEqualTo(1.15),
    );
    expect(
      contrast(colors.surfaceRaised, colors.surface),
      greaterThanOrEqualTo(1.15),
    );
  });
}
