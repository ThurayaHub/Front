import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_elevation.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/restaurant_image.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

/// The facts line shared by the map preview and the list rows:
/// cuisine · [extras] · price, joined with a middle dot.
///
/// A missing or "Other" cuisine falls back to café or restaurant from the
/// place type, so the line never just says "Other".
String homeVenueFacts(
  AppLocalizations l10n, {
  required String? category,
  required RestaurantMapPlaceType? placeType,
  required int? priceLevelId,
  String? priceLevelName,
  List<String> extras = const [],
}) {
  final name = category?.trim() ?? '';
  final priceName = priceLevelName?.trim() ?? '';
  final priceId = priceLevelId;
  final price = priceId != null && priceId >= 1 && priceId <= 4
      ? List.filled(priceId, r'$').join()
      : priceName.isEmpty
      ? ''
      : HomeDesign.priceSymbol(priceName);
  final cuisine = name.isEmpty || name.toLowerCase() == 'other'
      ? switch (placeType) {
          RestaurantMapPlaceType.cafe => l10n.homeCategoryCafe,
          null => name.isEmpty ? '' : l10n.homeCategoryOther,
          _ => l10n.homeRestaurantType,
        }
      : HomeDesign.categoryLabel(l10n, name);
  return [
    if (cuisine.isNotEmpty) cuisine,
    for (final extra in extras)
      if (extra.trim().isNotEmpty) extra.trim(),
    // Keep the dollar signs left-to-right inside Arabic text.
    if (price.isNotEmpty) '\u2066$price\u2069',
  ].join(' · ');
}

/// The Thuraya Star on a photo corner, apart from the ratings.
///
/// The chip sits on a photo, not the page, so it stays white in both themes
/// and the gold-rimmed Star always reads.
class HomeStarChip extends StatelessWidget {
  const HomeStarChip({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.light.surfaceRaised,
      shape: BoxShape.circle,
      boxShadow: AppElevation.floating(context.colors),
    ),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: ThurayaStarBadge(
        hasThurayaStar: true,
        size: size,
        variant: ThurayaStarBadgeVariant.iconOnly,
      ),
    ),
  );
}

class HomeVenuePhoto extends StatelessWidget {
  const HomeVenuePhoto({
    super.key,
    required this.source,
    this.imageKey,
    this.fallbackKey,
    this.cacheWidth,
    this.placeholderIcon = Icons.restaurant_menu_rounded,
    this.webHtmlElementStrategy = WebHtmlElementStrategy.never,
  });

  final String? source;
  final Key? imageKey;
  final Key? fallbackKey;
  final int? cacheWidth;
  final IconData placeholderIcon;
  final WebHtmlElementStrategy webHtmlElementStrategy;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RestaurantImage(
      source: source,
      imageKey: imageKey,
      cacheWidth: cacheWidth,
      webHtmlElementStrategy: webHtmlElementStrategy,
      fallback: ColoredBox(
        key: fallbackKey,
        color: context.colors.panel,
        child: Center(
          child: Icon(
            placeholderIcon,
            color: context.colors.textSecondary,
            size: 28,
          ),
        ),
      ),
    ),
  );
}

class HomeVenueRating extends StatelessWidget {
  const HomeVenueRating({
    super.key,
    required this.rating,
    required this.isThuraya,
    this.count,
    this.semanticLabel,
    this.starColor,
  });

  final double rating;

  /// The community star's color; secondary text by default.
  final Color? starColor;
  final bool isThuraya;
  final int? count;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = rating.toStringAsFixed(1);
    final label =
        semanticLabel ??
        (isThuraya ? l10n.thurayaRatingLabel : l10n.communityRating);
    return Semantics(
      label: count == null ? '$label $value' : '$label $value ($count)',
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpacing.xxs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (isThuraya)
            Text(
              label,
              style: context.styles.cardMetadata.copyWith(
                color: context.colors.textSecondary,
              ),
            )
          else
            Icon(
              Icons.star_rounded,
              size: 15,
              color: starColor ?? context.colors.textSecondary,
            ),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: context.styles.rating,
          ),
          if (count != null)
            Text(
              '($count)',
              textDirection: TextDirection.ltr,
              style: context.styles.cardMetadata.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
