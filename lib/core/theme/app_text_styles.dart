import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';

/// Text styles for one palette. Read them with `context.styles`.
///
/// New and redesigned UI uses the role styles below, which follow the type
/// scale in `docs/design-guide.md`. The styles under "Legacy" predate the
/// scale; migrate each screen to a role style when it is redesigned.
final class AppTextStyles {
  const AppTextStyles(this._colors);

  final AppColors _colors;

  static const String fontFamily = 'Tajawal';

  // Roles — the type scale.

  /// Screen titles. 28/36 bold.
  TextStyle get titleScreen => _style(28, 36, FontWeight.w700);

  /// Card, sheet and section titles. 20/28 bold.
  TextStyle get titleCard => _style(20, 28, FontWeight.w700);

  /// Titles in compact rows and preview cards. 16/24 bold.
  TextStyle get titleCompact => _style(16, 24, FontWeight.w700);

  /// Body copy. 16/24 regular.
  TextStyle get body => _style(16, 24, FontWeight.w400);

  /// Emphasised body copy and field values. 16/24 medium.
  TextStyle get bodyStrong => _style(16, 24, FontWeight.w500);

  /// Supporting text, metadata and chip labels. 14/20 regular.
  TextStyle get supporting =>
      _style(14, 20, FontWeight.w400, color: _colors.textSecondary);

  /// Emphasised supporting text. 14/20 medium.
  TextStyle get supportingStrong =>
      _style(14, 20, FontWeight.w500, color: _colors.textSecondary);

  /// Captions, counts and tab labels. 12/16 medium.
  TextStyle get caption =>
      _style(12, 16, FontWeight.w500, color: _colors.textMuted);

  /// Labels inside buttons. 16/24 bold; the button style sets the colour.
  TextStyle get buttonLabel => _style(16, 24, FontWeight.w700);

  TextStyle _style(
    double size,
    double lineHeight,
    FontWeight weight, {
    Color? color,
  }) => TextStyle(
    fontFamily: fontFamily,
    color: color ?? _colors.textPrimary,
    fontSize: size,
    fontWeight: weight,
    height: lineHeight / size,
  );

  // Legacy — keep working, but use the role styles above in new UI.

  /// Legacy: use [titleScreen] (titles are no longer navy).
  TextStyle get screenTitle => TextStyle(
    color: _colors.primary,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 36 / 28,
  );

  /// Legacy: use [body] with `textSecondary`.
  TextStyle get screenSubtitle => TextStyle(
    color: _colors.textSecondary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  /// Legacy, off-scale (18/22.5): use [titleCompact] or [titleCard].
  TextStyle get homeCardTitle => TextStyle(
    color: _colors.textPrimary,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 22.5 / 18,
  );

  /// Legacy, off-scale (14/21): use [supporting].
  TextStyle get homeCategory => TextStyle(
    color: _colors.textSecondary,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 21 / 14,
  );

  /// Legacy: use [titleScreen].
  TextStyle get detailsTitle => TextStyle(
    color: _colors.textPrimary,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 36 / 28,
  );

  /// Legacy: use [body] with `textSecondary`.
  TextStyle get detailsMetadata => TextStyle(
    color: _colors.textSecondary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  /// Legacy: use [titleCard].
  TextStyle get cardTitle => TextStyle(
    color: _colors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
  );

  /// Legacy: use [caption].
  TextStyle get cardMetadata => TextStyle(
    color: _colors.textMuted,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );

  /// Legacy: use [supportingStrong] with `textPrimary`.
  TextStyle get rating => TextStyle(
    color: _colors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  /// Legacy: use [titleCard].
  TextStyle get detailsRating => TextStyle(
    color: _colors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
  );

  /// Legacy: use [supportingStrong] with `textPrimary`.
  TextStyle get detailsAwardTitle => TextStyle(
    color: _colors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  /// Legacy: use [caption] with `textSecondary`.
  TextStyle get detailsCaption => TextStyle(
    color: _colors.textSecondary,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
  );

  /// Legacy, off-scale (16/26): use [body] with `textSecondary`.
  TextStyle get detailsBody => TextStyle(
    color: _colors.textSecondary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 26 / 16,
  );

  /// Legacy: use [titleCompact].
  TextStyle get reviewName => TextStyle(
    color: _colors.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 24 / 16,
  );

  /// Legacy: use [caption].
  TextStyle get reviewDate => TextStyle(
    color: _colors.textMuted,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
  );

  /// Legacy, off-scale (10.5/14): replaced by [caption] in Phase 1.2
  /// (bottom navigation bar).
  TextStyle get navigationLabel => TextStyle(
    color: _colors.textSecondary,
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    height: 14 / 10.5,
  );

  /// Kept as it was so default Material text does not shift app-wide.
  /// Phase 7 maps the role styles onto `TextTheme`.
  TextTheme get textTheme => TextTheme(
    headlineMedium: screenTitle,
    titleLarge: cardTitle,
    bodyLarge: screenSubtitle,
    bodySmall: cardMetadata,
    labelSmall: navigationLabel,
  );
}

extension AppTextStylesContext on BuildContext {
  AppTextStyles get styles => AppTextStyles(colors);
}
