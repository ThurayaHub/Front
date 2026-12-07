import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';

/// Text styles for one palette. Read them with `context.styles`.
final class AppTextStyles {
  const AppTextStyles(this._colors);

  final AppColors _colors;

  static const String fontFamily = 'Tajawal';

  TextStyle get screenTitle => TextStyle(
    color: _colors.primary,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 36 / 28,
  );

  TextStyle get screenSubtitle => TextStyle(
    color: _colors.textSecondary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  TextStyle get wheelSubtitle => TextStyle(
    color: _colors.textSecondary,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 28 / 18,
  );

  TextStyle get homeSearchHint => TextStyle(
    color: _colors.inputHint,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  TextStyle get homeCardTitle => TextStyle(
    color: _colors.textPrimary,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 22.5 / 18,
  );

  TextStyle get homeDistance => TextStyle(
    color: _colors.inputHint,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  TextStyle get homeCategory => TextStyle(
    color: _colors.textSecondary,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 21 / 14,
  );

  TextStyle get homeRating => TextStyle(
    color: _colors.textSecondary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  TextStyle get homeThurayaRating => TextStyle(
    color: _colors.primary,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 24 / 16,
  );

  TextStyle get detailsTitle => TextStyle(
    color: _colors.textPrimary,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 36 / 28,
  );

  TextStyle get detailsMetadata => TextStyle(
    color: _colors.textSecondary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  TextStyle get cardTitle => TextStyle(
    color: _colors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
  );

  TextStyle get cardMetadata => TextStyle(
    color: _colors.textMuted,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );

  TextStyle get badgeLabel => const TextStyle(
    color: Colors.white,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );

  TextStyle get rating => TextStyle(
    color: _colors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  TextStyle get detailsRating => TextStyle(
    color: _colors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
  );

  TextStyle get detailsAwardTitle => TextStyle(
    color: _colors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  TextStyle get detailsCaption => TextStyle(
    color: _colors.textSecondary,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
  );

  TextStyle get detailsReviewLink => TextStyle(
    color: _colors.textSecondary,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    decoration: TextDecoration.underline,
    decorationColor: _colors.textSecondary,
  );

  TextStyle get detailsActionLabel => TextStyle(
    color: _colors.primary,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );

  TextStyle get detailsBody => TextStyle(
    color: _colors.textSecondary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 26 / 16,
  );

  TextStyle get detailsGalleryLink => TextStyle(
    color: _colors.primary,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );

  TextStyle get reviewName => TextStyle(
    color: _colors.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 24 / 16,
  );

  TextStyle get reviewDate => TextStyle(
    color: _colors.textMuted,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
  );

  TextStyle get navigationLabel => TextStyle(
    color: _colors.textSecondary,
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    height: 14 / 10.5,
  );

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
