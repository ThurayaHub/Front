import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/home_venue_metadata.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class RestaurantSearchResultCard extends StatelessWidget {
  const RestaurantSearchResultCard({
    super.key,
    required this.restaurant,
    required this.onTap,
    this.distance,
    this.query = '',
  });

  final RestaurantMapMarker restaurant;
  final VoidCallback onTap;
  final String query;
  final String? distance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final category = restaurant.primaryCategoryName?.trim();
    final neighborhood = restaurant.localizedNeighborhood(language);
    final priceId = restaurant.priceLevelId;
    final priceName = restaurant.priceLevelName?.trim() ?? '';
    final price = priceId != null && priceId >= 1 && priceId <= 4
        ? List.filled(priceId, r'$').join()
        : priceName.isEmpty
        ? ''
        : HomeDesign.priceSymbol(priceName);
    final thuraya =
        restaurant.thurayaCategoryRatings?.average ??
        (restaurant.adminRatingCount > 0
            ? restaurant.adminRatingAverage?.clamp(0, 5).toDouble()
            : null);
    final community = restaurant.reviewCount > 0
        ? restaurant.userRatingAverage?.clamp(0, 5).toDouble()
        : null;
    final editorial = restaurant.thurayaReviewCount > 0
        ? restaurant.thurayaRatingAverage
        : null;
    final name = restaurant.localizedName(language);
    final venueType = category != null && category.isNotEmpty
        ? HomeDesign.categoryLabel(l10n, category)
        : (restaurant.placeType == RestaurantMapPlaceType.cafe
              ? l10n.homeCategoryCafe
              : l10n.homeRestaurantType);

    return Material(
      key: ValueKey('restaurant-result-${restaurant.markerId}'),
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.maxWidth < 300 ? 72.0 : 88.0;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: size,
                      height: size + 3,
                      child: HomeVenuePhoto(
                        source: restaurant.mainPhotoUrl,
                        placeholderIcon: HomeDesign.placeIcon(
                          restaurant.placeType,
                        ),
                        cacheWidth:
                            (size * MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _MatchedName(name, query: query)),
                            if (restaurant.hasThurayaStar) ...[
                              const SizedBox(width: AppSpacing.xxs),
                              ThurayaStarBadge(
                                key: ValueKey(
                                  'restaurant-result-thuraya-star-${restaurant.markerId}',
                                ),
                                hasThurayaStar: true,
                                size: 21,
                                variant: ThurayaStarBadgeVariant.iconOnly,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(venueType, style: context.styles.homeCategory),
                            if (neighborhood.isNotEmpty &&
                                neighborhood !=
                                    restaurant.branch?.label(language))
                              Text(
                                neighborhood,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.styles.homeCategory,
                              ),
                            if (distance != null)
                              Text(
                                distance!,
                                style: context.styles.homeCategory,
                              ),
                            if (price.isNotEmpty)
                              Text(
                                price,
                                textDirection: TextDirection.ltr,
                                style: context.styles.homeCategory,
                              ),
                          ],
                        ),
                        if (thuraya != null ||
                            community != null ||
                            editorial != null) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xxs,
                            children: [
                              if (community != null)
                                HomeVenueRating(
                                  rating: community,
                                  isThuraya: false,
                                  count: restaurant.reviewCount,
                                ),
                              if (thuraya != null)
                                HomeVenueRating(
                                  rating: thuraya,
                                  isThuraya: true,
                                ),
                              if (thuraya == null && editorial != null)
                                Text(
                                  '${l10n.thurayaRatingLabel} ${editorial.toStringAsFixed(1)} ${l10n.outOfTen}',
                                  style: context.styles.detailsCaption.copyWith(
                                    color: context.colors.primary,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (constraints.maxWidth >= 300)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 4,
                        start: 3,
                      ),
                      child: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        size: 19,
                        color: context.colors.textSecondary,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MatchedName extends StatelessWidget {
  const _MatchedName(this.name, {required this.query});

  final String name;
  final String query;

  static String _fold(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll(RegExp('[ىئ]'), 'ي')
      .replaceAll('ؤ', 'و');

  @override
  Widget build(BuildContext context) {
    final needle = _fold(query.trim());
    final haystack = _fold(name);
    final start = needle.isEmpty || haystack.length != name.length
        ? -1
        : haystack.indexOf(needle);
    final style = context.styles.homeCardTitle.copyWith(height: 1.16);
    if (start < 0) {
      return Text(
        name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: name.substring(0, start)),
          TextSpan(
            text: name.substring(start, start + needle.length),
            style: TextStyle(
              color: context.colors.primary,
              backgroundColor: context.colors.selection,
            ),
          ),
          TextSpan(text: name.substring(start + needle.length)),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
