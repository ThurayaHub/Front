import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/features/choose_restaurant/presentation/choose_restaurant_arabic_labels.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

abstract final class HomeDesign {
  /// Legacy: use `AppElevation.floating` (adopted in Phase 1.4–1.5).
  static const shadow = Color(0x1A26201D);
  static const controlRadius = AppRadius.md;

  static const searchRadius = AppRadius.md;

  /// Map controls (current location, Map/List) sit this far above the dock,
  /// leaving a row underneath for the map credits.
  static const mapControlsInset = 28.0;
  static const cardRadius = AppRadius.lg;
  static const sheetRadius = AppRadius.xl;
  static const target = AppSizes.minTarget;

  static IconData placeIcon(RestaurantMapPlaceType placeType) =>
      placeType == RestaurantMapPlaceType.cafe
      ? Icons.local_cafe_outlined
      : Icons.restaurant_rounded;

  static String categoryLabel(AppLocalizations l10n, String backendName) {
    final name = backendName.trim();
    return switch (name.toLowerCase()) {
      'chinese' => l10n.homeCategoryChinese,
      'asian' => l10n.homeCategoryAsian,
      'saudi' => l10n.homeCategorySaudi,
      'gulf' => l10n.homeCategoryGulf,
      'american' => l10n.homeCategoryAmerican,
      'italian' => l10n.homeCategoryItalian,
      'indian' => l10n.homeCategoryIndian,
      'japanese' => l10n.homeCategoryJapanese,
      'cafe' => l10n.homeCategoryCafe,
      'other' || '' => l10n.homeCategoryOther,
      _ => name,
    };
  }

  static String priceLabel(AppLocalizations l10n, String backendName) =>
      switch (backendName.trim().toLowerCase()) {
        'cheap' => l10n.homePriceBudget,
        'medium' => l10n.homePriceModerate,
        'expensive' => l10n.homePriceUpscale,
        'very expensive' => l10n.homePricePremium,
        _ => backendName.trim(),
      };

  static String priceSymbol(String backendName) =>
      ChooseRestaurantArabicLabels.priceSymbol(backendName);
}
