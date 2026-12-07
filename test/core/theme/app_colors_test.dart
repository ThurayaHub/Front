import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/theme/app_colors.dart';

void main() {
  double contrast(Color a, Color b) {
    final (x, y) = (a.computeLuminance(), b.computeLuminance());
    return (math.max(x, y) + .05) / (math.min(x, y) + .05);
  }

  test('the dark palette keeps text and controls readable', () {
    const colors = AppColors.dark;
    for (final ground in [colors.background, colors.surface, colors.panel]) {
      for (final text in [
        colors.primary,
        colors.secondary,
        colors.textPrimary,
        colors.textSecondary,
        colors.textMuted,
        colors.inputHint,
        colors.ratingAccent,
        colors.success,
        colors.error,
      ]) {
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
  });
}
