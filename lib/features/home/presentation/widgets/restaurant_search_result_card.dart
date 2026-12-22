import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/home_venue_metadata.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

/// A list row: square photo with the Star on its corner, name, one facts
/// line and one rating line, styled like the map's peek sheet.
class RestaurantSearchResultCard extends StatelessWidget {
  const RestaurantSearchResultCard({
    super.key,
    required this.restaurant,
    required this.onTap,
    this.distance,
    this.query = '',
  });

  /// Photo size on a normal phone; narrow rows use [compactPhotoSize].
  static const double photoSize = 88;
  static const double compactPhotoSize = 72;

  final RestaurantMapMarker restaurant;
  final VoidCallback onTap;
  final String query;
  final String? distance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final language = Localizations.localeOf(context).languageCode;
    final name = restaurant.localizedName(language);
    final neighborhood = restaurant.localizedNeighborhood(language);
    final branch = restaurant.branch?.label(language).trim() ?? '';
    // "حي الربيع" adds nothing when the name already ends in "· الربيع".
    final showNeighborhood =
        neighborhood.isNotEmpty &&
        !name.contains(neighborhood) &&
        (branch.isEmpty || !neighborhood.contains(branch));
    final facts = homeVenueFacts(
      l10n,
      category: restaurant.primaryCategoryName,
      placeType: restaurant.placeType,
      priceLevelId: restaurant.priceLevelId,
      priceLevelName: restaurant.priceLevelName,
      extras: [if (showNeighborhood) neighborhood, ?distance],
    );
    final thuraya =
        restaurant.thurayaCategoryRatings?.average ??
        (restaurant.adminRatingCount > 0
            ? restaurant.adminRatingAverage?.clamp(0, 5).toDouble()
            : null);
    final community = restaurant.reviewCount > 0
        ? restaurant.userRatingAverage?.clamp(0, 5).toDouble()
        : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: colors.panelBorder),
      ),
      child: Material(
        key: ValueKey('restaurant-result-${restaurant.markerId}'),
        type: MaterialType.transparency,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.maxWidth < 300
                    ? compactPhotoSize
                    : photoSize;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: AppRadius.smAll,
                      child: SizedBox.square(
                        dimension: size,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            HomeVenuePhoto(
                              source: restaurant.mainPhotoUrl,
                              placeholderIcon: HomeDesign.placeIcon(
                                restaurant.placeType,
                              ),
                              cacheWidth:
                                  (size *
                                          MediaQuery.devicePixelRatioOf(
                                            context,
                                          ))
                                      .round(),
                              webHtmlElementStrategy:
                                  WebHtmlElementStrategy.fallback,
                            ),
                            if (restaurant.hasThurayaStar)
                              PositionedDirectional(
                                top: AppSpacing.xxs + 2,
                                start: AppSpacing.xxs + 2,
                                child: HomeStarChip(
                                  key: ValueKey(
                                    'restaurant-result-thuraya-star-${restaurant.markerId}',
                                  ),
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _MatchedName(name, query: query),
                          if (facts.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              facts,
                              key: ValueKey(
                                'restaurant-result-facts-${restaurant.markerId}',
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.styles.supporting.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                          if (thuraya != null || community != null) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            // Spaced apart, not joined by a dot, because the
                            // two ratings may wrap onto two lines.
                            Wrap(
                              spacing: AppSpacing.md,
                              runSpacing: AppSpacing.xxs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (community != null)
                                  HomeVenueRating(
                                    rating: community,
                                    isThuraya: false,
                                    count: restaurant.reviewCount,
                                    starColor: colors.ratingAccent,
                                  ),
                                if (thuraya != null)
                                  HomeVenueRating(
                                    rating: thuraya,
                                    isThuraya: true,
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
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
    final style = context.styles.titleCompact.copyWith(
      color: context.colors.textPrimary,
    );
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
