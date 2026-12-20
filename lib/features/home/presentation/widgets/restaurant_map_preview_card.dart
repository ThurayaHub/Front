import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/home_venue_metadata.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/features/restaurant_details/presentation/restaurant_detail_photo.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class RestaurantMapPreviewCard extends StatelessWidget {
  const RestaurantMapPreviewCard({
    super.key,
    required this.restaurant,
    required this.isFavorite,
    required this.isUpdatingFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    required this.onClose,
  });

  static const double maxWidth = 428;

  final RestaurantDetailsDto restaurant;
  final bool? isFavorite;
  final bool isUpdatingFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final title = restaurant.localizedName(language);
    final name = restaurant.branch?.title(title, language) ?? title;
    final description = restaurant.localizedDescription(language).trim();
    final summary = restaurant.reviewSummary;
    final cover = orderedRestaurantPhotos(restaurant.photos).firstOrNull;
    final thuraya =
        restaurant.content?.ratings?.average ??
        _fivePointRating(summary.adminRatingAverage, summary.adminRatingCount);
    final community = _fivePointRating(
      summary.userRatingAverage,
      summary.reviewCount,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: Material(
        color: context.colors.surface,
        elevation: 3,
        shadowColor: HomeDesign.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HomeDesign.cardRadius),
          side: BorderSide(color: context.colors.panelBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('restaurant-preview-card'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 8, 2),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final imageWidth = constraints.maxWidth >= 345 ? 108.0 : 82.0;
                final photo = HomeVenuePhoto(
                  source: cover?.url,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  imageKey: const ValueKey('restaurant-preview-image'),
                  fallbackKey: const ValueKey(
                    'restaurant-preview-image-fallback',
                  ),
                );
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: imageWidth,
                            height: imageWidth * 0.92,
                            child: cover == null
                                ? photo
                                : RestaurantCoverHero(
                                    restaurantId: restaurant.id,
                                    child: photo,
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
                                  Expanded(
                                    child: Text(
                                      name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.styles.homeCardTitle,
                                    ),
                                  ),
                                  if (restaurant.hasThurayaStar) ...[
                                    const SizedBox(width: AppSpacing.xxs),
                                    ThurayaStarBadge(
                                      key: ValueKey(
                                        'restaurant-preview-thuraya-star-${restaurant.id}',
                                      ),
                                      hasThurayaStar: true,
                                      size: 24,
                                      variant: ThurayaStarBadgeVariant.iconOnly,
                                    ),
                                  ],
                                ],
                              ),
                              if (description.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.styles.homeCategory,
                                ),
                              ],
                              if (thuraya != null || community != null) ...[
                                const SizedBox(height: AppSpacing.xxs),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.xxs,
                                  children: [
                                    if (community != null)
                                      HomeVenueRating(
                                        key: const ValueKey(
                                          'restaurant-preview-user-rating',
                                        ),
                                        rating: community,
                                        isThuraya: false,
                                        count: summary.reviewCount,
                                      ),
                                    if (thuraya != null)
                                      HomeVenueRating(
                                        key: const ValueKey(
                                          'restaurant-preview-thuraya-rating',
                                        ),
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
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(start: 2),
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    l10n.homeViewDetails,
                                    style: context.styles.rating.copyWith(
                                      color: context.colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  Directionality.of(context) ==
                                          TextDirection.rtl
                                      ? Icons.arrow_back_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 17,
                                  color: context.colors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('restaurant-preview-favorite'),
                          tooltip: isFavorite == true
                              ? l10n.removeFromFavorites
                              : l10n.addToFavorites,
                          onPressed: isUpdatingFavorite ? null : onFavoriteTap,
                          icon: isUpdatingFavorite
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  isFavorite == true
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: isFavorite == true
                                      ? context.colors.primary
                                      : context.colors.textSecondary,
                                  size: 21,
                                ),
                        ),
                        IconButton(
                          key: const ValueKey('restaurant-preview-close'),
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonLabel,
                          onPressed: onClose,
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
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

  static double? _fivePointRating(double? value, int count) =>
      value == null || count <= 0 ? null : value.clamp(0, 5).toDouble();
}
