import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';

/// Elevation for surfaces that float over the map or photos. Everything else
/// is grouped with whitespace or neutral dividers, not shadows.
abstract final class AppElevation {
  /// A soft two-layer shadow in light mode. Shadows do not read on a dark
  /// background, so dark mode returns none; pair it with [floatingBorder].
  static List<BoxShadow> floating(AppColors colors) =>
      identical(colors, AppColors.dark)
      ? const []
      : [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: colors.shadow.withValues(alpha: colors.shadow.a / 2),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ];

  /// A hairline that separates a floating surface in dark mode, where
  /// [floating] draws no shadow. Null in light mode.
  static BoxBorder? floatingBorder(AppColors colors) =>
      identical(colors, AppColors.dark)
      ? Border.all(color: colors.panelBorder)
      : null;
}
