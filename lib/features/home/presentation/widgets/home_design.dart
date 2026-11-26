import 'package:flutter/material.dart';
import 'package:thuraya/features/choose_restaurant/presentation/choose_restaurant_arabic_labels.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

abstract final class HomeDesign {
  static const mapCanvas = Color(0xFFF8F6F1);
  static const selection = Color(0xFFECEEF9);
  static const controlBorder = Color(0xFF918A86);
  static const awardSurface = Color(0xFFFBF5E4);
  static const ratingAccent = Color(0xFF795A18);
  static const shadow = Color(0x1A26201D);
  static const controlRadius = 16.0;
  static const searchRadius = 18.0;
  static const cardRadius = 20.0;
  static const sheetRadius = 24.0;
  static const target = 48.0;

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
